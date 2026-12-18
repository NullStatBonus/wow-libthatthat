"""Exercise immutable host code in temporary installs. No consumer checkout is edited."""
import argparse
import json
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import check_output, run
from tempfile import TemporaryDirectory

from packages import bundle, clients, VERSIONS
from hashlib import sha256

KT, ST = "KeepThat", "SellThat"
pins = {
    KT: ("keepthat", "08dec92c63b548aa8a171cf386e6b25487073117"),
    ST: ("sellthat", "8920ee9ab150303db804c6cd95b1e2a01d2bf633"),
    "ClosestVendor": ("closest-vendor", "3fa86da2d094a376d17133f22113602a29c1a199"),
    "DontDoThat": ("dontdothat", "a14f4452e103aa8e3850e0a33bdb3b87104b8d35"),
}
fixtures = Path("tests/consumers")


def scenario(base, case, notices=False, normal=False):
    root = base / "install"
    runner = root / "Matrix"
    runner.mkdir(parents=True, exist_ok=True)
    expected = []
    for name, minor in case:
        folder = root / name
        if not folder.exists():
            copytree(base / name, folder)
            copyfile(fixtures / "load.lua", folder / "Trace.lua")
            for toc in folder.glob("*.toc"):
                with toc.open("a") as out:
                    out.write("\nTrace.lua\n")
        if minor == 9:
            files = bundle(base / name / "Libs")
            for path,data in files.items():
                (folder / path).write_bytes(data)
        else:
            runtime = "Libs/LibThatThat-1.0/LibThatThat-1.0.lua"
            data = (base / name / runtime).read_bytes()
            pins = (base / name / VERSIONS).read_bytes()
            if minor == 8:
                data = Path("tests/fixtures/minor8.lua").read_bytes()
                lines = pins.splitlines(keepends=True)
                lines[2] = ('    {major="LibThatThat-1.0", minor=8, sha256="%s"},\n'
                            % sha256(data).hexdigest()).encode()
                pins = b"".join(lines)
            (folder / runtime).write_bytes(data)
            (folder / VERSIONS).write_bytes(pins)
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
            deps.append(name)
    for client, interface in clients.items():
        (runner / f"Matrix_{client}.toc").write_text(
            f"## Interface: {interface}\n## Dependencies: {', '.join(deps)}\nExpect.lua\n")
    (runner / "Expect.lua").write_text("local _,ns=...\nns.expected={" + ",".join(expected)
                                      + "}\nns.notices=" + str(notices).lower() + "\n")
    report = base / "result.json"
    cmd = [os.environ.get("CT", "ct"), "test", str(runner), "--tests", str(fixtures),
           "--client", "both", "--confidence", "--format", "json", "-o", str(report)]
    if not normal:
        cmd.append("--no-optional-deps")
    print(case, "notices" if notices else "normal" if normal else "forced", flush=True)
    report.unlink(missing_ok=True)
    proc = run(cmd)
    result = json.loads(report.read_text())
    if (proc.returncode or not result["ok"] or result["skipped"]
            or any(result["confidence"][c]["passed"] != 1 for c in ("era", "forever"))):
        raise SystemExit(report.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("projects", type=Path, nargs="?", default=Path(".."))
    parser.add_argument("--keepthat-only", action="store_true")
    args = parser.parse_args()
    with TemporaryDirectory(dir=".") as temp:
        base = Path(temp)
        for name, (repo, sha) in pins.items():
            if args.keepthat_only and name != KT:
                continue
            source = args.projects / ("wow-" + repo)
            archive = check_output(["git", "-C", source, "archive", sha, name])
            run(["tar", "-xf", "-", "-C", base], input=archive, check=True)
        for name, minor in ((KT, 6), (ST, 7)):
            if args.keepthat_only and name != KT:
                continue
            for version in (minor, 8, 9):
                scenario(base, [(name, version)])
        if args.keepthat_only:
            return
        for kt in (6, 8, 9):
            for st in (7, 8, 9):
                pair = [(KT, kt), (ST, st)]
                scenario(base, pair)
                scenario(base, pair[::-1])
        for order in (pair, pair[::-1]):
            scenario(base, order, notices=True)
        scenario(base, pair, normal=True)


if __name__ == "__main__":
    main()
