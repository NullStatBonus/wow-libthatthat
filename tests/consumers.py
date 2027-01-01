"""Exercise immutable host code in temporary installs. No consumer checkout is edited."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import run
from tempfile import TemporaryDirectory

from packages import bundle, clients, SCRIPTS, VERSIONS
import communications

KT, ST, CV = "KeepThat", "SellThat", "ClosestVendor"
pins = {
    KT: ("keepthat", "08dec92c63b548aa8a171cf386e6b25487073117"),
    ST: ("sellthat", "8920ee9ab150303db804c6cd95b1e2a01d2bf633"),
    "ClosestVendor": ("closest-vendor", "64f26c60fc1ddc7b4f9a605eee80a6d9e964d24b"),
    "DontDoThat": ("dontdothat", "a14f4452e103aa8e3850e0a33bdb3b87104b8d35"),
}
fixtures = Path("tests/consumers")


def scenario(base, case, **options):
    # Never reuse a staged addon after a different embed has overwritten it.
    with TemporaryDirectory(dir=base) as temp:
        run_case(base, Path(temp), case, **options)


def run_case(base, root, case, notices=False, normal=False, mutation=False, level="9"):
    # Level 9: level 11 builds Blizzard's whole interface for each of 480 runs, which takes hours.
    # The matrix checks which library copy wins. The current pair and the chat cases run at level 11.
    runner = root / "Matrix"
    runner.mkdir(parents=True, exist_ok=True)
    expected = []
    for name, minor in case:
        folder = root / name
        copytree(base / name, folder)
        copyfile(fixtures / "load.lua", folder / "Trace.lua")
        # Closest Vendor has LibStub but no LTT. Add the two test scripts
        # after the real host files without replacing any production Lua.
        scripts = SCRIPTS[1:] if name == CV else []
        for toc in folder.glob("*.toc"):
            with toc.open("a") as out:
                out.write("\n" + "\n".join([*scripts, "Trace.lua"]) + "\n")
        runtime = folder / SCRIPTS[1]
        if name == CV:
            runtime.parent.mkdir(parents=True)
            data = (bundle()[SCRIPTS[1]] if minor == 22 else
                    Path(f"tests/fixtures/minor{minor}.lua").read_bytes())
            runtime.write_bytes(data)
            (folder / VERSIONS).write_text(
                'local _,ns=...\nns.LibThatThatPins={{major="LibThatThat-1.0",minor=%d}}\n' % minor)
        elif minor == 22:
            for path, data in bundle(base / name / "Libs").items():
                (folder / path).write_bytes(data)
        elif minor > 7:
            data = Path(f"tests/fixtures/minor{minor}.lua").read_bytes()
            lines = (folder / VERSIONS).read_bytes().splitlines(keepends=True)
            lines[2] = ('    {major="LibThatThat-1.0", minor=%d, sha256="%s"},\n'
                        % (minor, sha256(data).hexdigest())).encode()
            runtime.write_bytes(data)
            (folder / VERSIONS).write_bytes(b"".join(lines))
        print(name, minor, sha256(runtime.read_bytes()).hexdigest(), flush=True)
        expected.append('{"%s",%d}' % (name, minor))
    deps = [name for name, _ in case]
    if notices:
        for name in ("ClosestVendor", "DontDoThat"):
            if not (root / name).exists():
                folder = root / name
                copytree(base / name, folder)
                if name == "ClosestVendor":
                    (folder / "Trace.lua").write_text("local _,ns=...; LTTVendorCommands=ns.Commands; LTTVendorStatus=ns.Status\n")
                    for toc in folder.glob("*.toc"):
                        with toc.open("a") as out:
                            out.write("\nTrace.lua\n")
            if name not in deps:
                deps.append(name)
    for client, interface in clients.items():
        (runner / f"Matrix_{client}.toc").write_text(
            f"## Interface: {interface}\n## Dependencies: {', '.join(deps)}\nExpect.lua\n")
    (runner / "Expect.lua").write_text("local _,ns=...\nns.expected={" + ",".join(expected)
                                      + "}\nns.notices=" + str(notices).lower()
                                      + "\nns.winner=" + str(0 if mutation else max(m for _,m in case)) + "\n")
    report = base / "result.json"
    cmd = [os.environ.get("CT", "ct"), "test", str(runner), "--tests", str(fixtures),
           "--client", "both", "--confidence", "--format", "json", "-o", str(report)]
    if not normal:
        cmd.append("--no-optional-deps")
    print(case, "mutation" if mutation else "notices" if notices else "normal" if normal else "forced", flush=True)
    report.unlink(missing_ok=True)
    proc = run(cmd, env={**os.environ, "CT_TEST_LEVEL": level})
    result = json.loads(report.read_text())
    if mutation:
        failures = [r for r in result["tests"] if not r["ok"]]
        if (not proc.returncode or result["skipped"] or len(failures) != 2
                or {r["client"] for r in failures} != {"era", "forever"}
                or not all("active winner" in r["detail"] for r in failures)):
            raise SystemExit("Expected both clients to reject a wrong winner")
        print("Both clients rejected a deliberately wrong active winner")
        return
    if (proc.returncode or not result["ok"] or result["skipped"]
            or any(result["confidence"][c]["passed"] != 1 for c in ("era", "forever"))):
        raise SystemExit(report.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("projects", type=Path, nargs="?", default=Path(".."))
    parser.add_argument("--keepthat-only", action="store_true")
    parser.add_argument("--communications-only", action="store_true")
    parser.add_argument("--require-parity", action="store_true",
                        help="Fail if any pinned merchant or auction defect reproduces")
    parser.add_argument("--public", action="store_true",
                        help="Stage LTT in Closest Vendor instead of using private SellThat")
    args = parser.parse_args()
    if args.keepthat_only and (args.communications_only or args.require_parity):
        parser.error("Communication tests need the public host set")
    if not args.keepthat_only:
        communications.verify(args.projects, pins, args.public, args.require_parity)
        if args.communications_only:
            return
    peer = CV if args.public else ST
    with TemporaryDirectory(dir=".") as temp:
        base = Path(temp)
        for name, pin in pins.items():
            if (args.keepthat_only and name != KT) or (args.public and name == ST):
                continue
            communications.extract(args.projects, pin, base, name)
        for name, minor in ((KT, 6), (peer, 7)):
            if args.keepthat_only and name != KT:
                continue
            for version in (minor, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22):
                scenario(base, [(name, version)])
        if args.keepthat_only:
            return
        for kt in (6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22):
            for version in (7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22):
                pair = [(KT, kt), (peer, version)]
                scenario(base, pair)
                scenario(base, pair[::-1])
        pair = [(KT, 22), (peer, 22)]
        for order in (pair, pair[::-1]):
            scenario(base, order, notices=True, level="11")
        scenario(base, pair, normal=True, level="11")
        print(f"{KT} + {peer} passed 1088 standalone and mixed, 4 notice and 2 normal cells")
        scenario(base, [(KT, 6), (peer, 22)], mutation=True)


if __name__ == "__main__":
    main()
