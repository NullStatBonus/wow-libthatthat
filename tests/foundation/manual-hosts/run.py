"""Explicit local QP replay only. No checkout, fetch, real saves or installed addons."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from difflib import unified_diff
from hashlib import sha256
from io import BytesIO
import json
import os
from pathlib import Path
import re
import shutil
from subprocess import check_output, run
from tempfile import mkdtemp
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / "build/foundation/qp"
LIB = "LibThatThat-1.0.lua"
FROZEN = "d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43"
TOOLKIT = "953a8581f3def0ffb407f3357ffd5c9ca5b2a9648b46a2bc53f170298bdb0e35"
CLIENTS = {
    "era": ("1.15.9.71313", "7ad9be457306c17e91c6a4dac64a4c118342c41d"),
    "forever": ("1.60.1.71427", "28a0b3411eda620d36866662e04400b8d27cdd2f"),
}


def require(value, message):
    if not value:
        raise RuntimeError(message)


def digest(data):
    return sha256(data).hexdigest()


def inventory(folder):
    return {str(p.relative_to(folder)): digest(p.read_bytes())
            for p in sorted(folder.rglob("*")) if p.is_file()}


def write(path, data):
    path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")


def runners(session, toolkit):
    blob = toolkit.read_bytes()
    require(digest(blob) == TOOLKIT, "Use pinned CheckThat 1.5.0 zip from verify.yml")
    with ZipFile(BytesIO(blob)) as z:
        for member in z.namelist():
            if member.startswith("ct-test-plan/ct/"):
                z.extract(member, session)
    stock = session / "ct-test-plan/ct"
    observer = session / "observer"
    shutil.copytree(stock, observer)
    # Stock CT suppresses even a required CheckThat dependency. Allow a real
    # sibling only when the test explicitly disables the injected API.
    runner = "tools/entry_runner.lua"
    original = (stock / runner).read_text()
    guard = 'and lower ~= "checkthat" and not lower:match'
    require(original.count(guard) == 1, "unexpected loader")
    patched = original.replace(guard, 'and (lower ~= "checkthat" or opts.checkThat == "missing") and not lower:match')
    (observer / runner).write_text(patched)
    (session / "observer.diff").write_text("".join(unified_diff(
        original.splitlines(True), patched.splitlines(True), "ct/"+runner, "observer/"+runner)))
    files = inventory(stock)
    require(inventory(observer) == {**files, runner: digest(patched.encode())}, "unexpected observer changes")
    write(session / "runner.json", {"toolkit": TOOLKIT, "stock": files[runner], "observer": digest(patched.encode())})
    return stock, observer


def archives(session, projects, audit):
    refs = re.findall(r'/wow-([\w-]+)/tree/([0-9a-f]{40})/(\w+)\)', audit)
    require([name for _, _, name in refs] == ["KeepThat", "SellThat", "DontDoThat", "CheckThat", "ClosestVendor"],
            "review explicit five-host audit pins")
    pins = {}
    for repo, sha, name in refs:
        checkout = projects / ("wow-closest-vendor" if name == "ClosestVendor" else "wow-"+repo)
        blob = check_output(["git", "-C", checkout, "archive", "--format=zip", sha, name])
        with ZipFile(BytesIO(blob)) as z:
            z.extractall(session / "archives")
        files = inventory(session / "archives" / name)
        require([sha for path, sha in files.items() if Path(path).name == LIB] == [FROZEN], name+" embed")
        pins[name] = {"commit": sha, "files": files}
    return pins


def addon(folder, lines):
    folder.mkdir()
    for suffix, version in (("Vanilla", "11509"), ("Camelot", "16001")):
        toc = folder / (folder.name+"_"+suffix+".toc")
        toc.write_text("## Interface: "+version+"\n"+lines+"\n")


def process(session, stock, observer, pins, client, hosts, case, rollback=None):
    label = hosts[0] if len(hosts) == 1 else "group"
    path = session / client / label / case
    addons = path / "AddOns"
    addons.mkdir(parents=True)
    plan = {"order": list(hosts), "hosts": hosts, "minor": 16}
    installed = {}
    for host in hosts:
        shutil.copytree(session / "archives" / host, addons / host)
        require(inventory(addons / host) == pins[host]["files"], "changed "+host)
        source = addons / host / "Libs/LibThatThat-1.0" / LIB
        installed[str(source)] = [pins[host]["commit"], digest(source.read_bytes())]
    if case in ("first", "last", "stale", "missing"):
        plan["minor"] = 19
        plan["order"].insert(len(hosts) if case == "last" else 0, "QP17")
        shutil.copytree(session / "archives/QP17", addons / "QP17")
        source = addons / "QP17" / LIB
        require(inventory(addons / "QP17") == pins["QP17"]["files"], "changed candidate")
        installed[str(source)] = [pins["QP17"]["commit"], digest(source.read_bytes())]
        if case == "stale":
            plan["order"].insert(0, "Stale")
            addon(addons / "Stale", "LibStub.lua\n"+LIB)
            shutil.copyfile(source.with_name("LibStub.lua"), addons / "Stale/LibStub.lua")
            stale = addons / "Stale" / LIB
            stale.write_bytes(source.read_bytes()+b"\n-- divergent same-minor fixture\n")
            installed[str(stale)] = ["mutation", digest(stale.read_bytes())]
    if rollback:
        plan["rollback"] = json.loads(rollback.read_text())
    plan["source"] = next(iter(installed)) if plan["minor"] == 16 else str(source)
    primary = addons / hosts[0]
    runner = stock
    if len(plan["order"]) > 1:
        primary = addons / "QP"
        addon(primary, "## Dependencies: "+", ".join(plan["order"])+"\nQP.lua")
        (primary / "QP.lua").touch()
        if "CheckThat" in hosts and case != "missing":
            runner = observer
    write(path / "installed.json", installed)
    write(path / "input.json", plan)
    shutil.copyfile(stock / "CheckThat/Model/Json.lua", path / "Json.lua")
    tests = path / "tests"
    tests.mkdir()
    shutil.copyfile(session / "probe.lua", tests / "test_qp.lua")
    report = path / "report.json"
    cmd = ["sh", runner / "tools/ct", "test", primary, "--tests", tests, "--client", client,
           "--strict", "--ui-source", "--confidence", "--format", "json", "-o", report]
    with (path / "console.log").open("w") as log:
        result = run(cmd, cwd=path, stdout=log, stderr=log, timeout=100)
    data = json.loads(report.read_text())
    stats = data["confidence"][client]
    require((data["builds"][client], stats["uiSourcePin"]) == CLIENTS[client], "unexpected UI source")
    warnings = data["warnings"][client]
    require(not (data["skipped"] or data["handledErrors"][client]) and
            all(w.startswith("strict: skipped nil-read check (no census manifest for interface ") for w in warnings),
            f"{path}: skips, unexpected warnings or handled errors")
    loaded = json.loads((path / "loaded1.json").read_text())
    expected = {"minor": plan["minor"], "source": "@"+plan["source"], "order": plan["order"]}
    if case == "stale":
        expected["source"] = "@"+str(stale)
        require(result.returncode and data["failed"] == 1 and
                "wrong provider source" in data["tests"][0]["detail"], "stale copy was not rejected")
    elif case == "missing":
        expected["order"] = ["QP17"]
        require(result.returncode and data["failed"] == 1 and
                "unexpected host order" in data["tests"][0]["detail"], "stock CT behavior changed")
    else:
        require(result.returncode == 0 and data["ok"] and data["passed"] == 1 and stats["level"] in ("HIGH", "PARTIAL"),
                f"{path}: failed or low-confidence test")
        require(json.loads((path / "loaded2.json").read_text()) == expected, "reload winner changed")
        require((path / "saved.json").stat().st_size > 2, "no saved state")
        if case != "baseline":
            baseline = json.loads((path.parent / "baseline/result.json").read_text())
            require(set(stats["nilReads"]).issubset(baseline["nilReads"]), f"{path}: new nil reads")
    require(loaded == expected, "unexpected winner or order")
    winner = installed[loaded["source"][1:]]
    row = dict(client=client, host=label, case=case, runner="stock" if runner == stock else "observer",
               winner=winner, loaded=loaded, confidence=stats["level"], warnings=warnings,
               nilReads=stats["nilReads"], interactions=stats["interactions"])
    write(path / "result.json", row)
    print(client, label, case, row["runner"], row["confidence"],
          "rejected" if case in ("stale", "missing") else "passed", flush=True)
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--projects", type=Path, required=True)
    parser.add_argument("--toolkit", type=Path, required=True)
    parser.add_argument("--include-private-sellthat", action="store_true", required=True)
    parser.add_argument("--with-observer", action="store_true", required=True)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--revision", help="full LTT commit SHA")
    source.add_argument("--working-tree", action="store_true", help="provisional evidence only")
    args = parser.parse_args()
    require(not os.getenv("CI"), "manual runs only")
    for client in CLIENTS:
        require(Path(os.environ["CT_UI_SOURCE_"+client.upper()]).is_dir(), client+" UI sources missing")
    OUT.mkdir(parents=True, exist_ok=True)
    session = Path(mkdtemp(prefix="run-", dir=OUT))
    print(session, flush=True)
    revision = args.revision
    if revision:
        require(re.fullmatch("[0-9a-f]{40}", revision) and
                check_output(["git", "-C", ROOT, "cat-file", "-t", revision]).strip() == b"commit", "need a commit SHA")

    def read(file):
        if revision:
            return check_output(["git", "-C", ROOT, "show", revision+":"+file])
        return (ROOT / file).read_bytes()

    candidate = session / "archives/QP17"
    candidate.parent.mkdir()
    addon(candidate, "LibStub.lua\n"+LIB)
    for file in ("vendor/LibStub.lua", LIB):
        data = read(file)
        if revision:
            require(digest(data)+"  "+file in read("SHA256SUMS").decode().splitlines(), "stale checksums")
        (candidate / Path(file).name).write_bytes(data)
    write(session / "candidate.json", {"commit": revision or "working-tree", "files": inventory(candidate)})
    shutil.copyfile(HERE / "probe.lua", session / "probe.lua")
    shutil.copyfile(__file__, session / "run.py")
    stock, observer = runners(session, args.toolkit)
    pins = archives(session, args.projects, read("tests/foundation/evidence/audit.md").decode())
    hosts = list(pins)
    pins["QP17"] = json.loads((session / "candidate.json").read_text())
    write(session / "pins.json", pins)

    def client_pass(client):
        common = session, stock, observer, pins, client
        rows = [process(*common, ["KeepThat"], "stale"), process(*common, ["CheckThat"], "missing")]
        for group in [[host] for host in hosts] + [hosts]:
            inputs = *common, group
            for case in ("baseline", "first", "last"):
                rows.append(process(*inputs, case))
                if case in ("first", "last"):
                    prev = session / client / rows[-1]["host"] / case / "saved.json"
                    rows.append(process(*inputs, "rollback-"+case, prev))
        return rows

    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = sum(pool.map(client_pass, CLIENTS), [])
    require(len(rows) == 64, "incomplete matrix")
    write(session / "results.json", rows)


if __name__ == "__main__":
    main()
