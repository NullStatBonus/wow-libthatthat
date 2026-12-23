"""Build and test the upgrade pair: two addons that check a library upgrade in a live game.

!LTTLatest carries this tree and loads before every other addon. Install it alone to test
other addons against this tree. LTTPrior adds the last released build and the upgrade cases.
It loads just before !LTTLatest, so each login upgrades the library under live UI. The cases
also load this tree again at a higher minor, which stands for the next release.

  python3 tests/pair.py            test every released build, then each planted bug
  python3 tests/pair.py --install  also write build/LTTPair.zip and build/ltt-pair.ct
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
from shutil import make_archive, rmtree
from subprocess import PIPE, STDOUT, check_output, run
from tempfile import TemporaryDirectory

from packages import clients
from test_minor import LUA, minor, published

FLOOR = 18
HERE = Path("tests/pair")
PLAN = Path("plans/ltt-pair.yaml")
CT = os.environ.get("CT", "ct")


def deferred(name, source, number=None):
    """Wrap a build in a function, so the cases choose when it loads and at which minor."""
    if number:
        call = b'NewLibrary("LibThatThat-1.0", %d)' % minor(source)
        source = source.replace(call, b'NewLibrary("LibThatThat-1.0", ' + number + b")")
    return (b"function LTTPrior." + name + b"(" + (number or b"") + b")\nlocal function chunk(...)\n"
            + source + b"\nend\nchunk()\nend\n")


def write(folder, files, version, *fields):
    folder.mkdir(parents=True)
    for name, data in files.items():
        (folder / name).write_bytes(data)
    for flavor, interface in clients.items():
        (folder / f"{folder.name}_{flavor}.toc").write_text("\n".join([
            f"## Interface: {interface}", f"## Title: {folder.name}", f"## Version: 0.0.{version[0]}",
            f"## Notes: LibThatThat development test, build {version[1]}.", *fields, *files, ""]))


def stage(root, old, new, build, fault="", symptom=""):
    """Write both addon folders."""
    version = minor(new), build
    stub = Path("vendor/LibStub.lua").read_bytes()
    script = {path.name: path.read_bytes() for path in HERE.glob("*.lua")}
    facts = (f'local _,ns=...\nns.build,ns.minor,ns.expected="{build}",{minor(new)},{minor(old)}\n'
             f'ns.fault,ns.symptom="{fault}","{symptom}"\n').encode()
    before = b'local _,ns=...\nlocal lib=LibStub("LibThatThat-1.0",true)\nns.before=lib and lib.NewWindow\n'
    write(root / "LTTPrior", {
        "LibStub.lua": stub, LUA: old, "Build.lua": facts, "Copy.lua": script["Copy.lua"],
        "Cases.lua": script["Cases.lua"], "Prior.lua": script["Prior.lua"],
        "Later.lua": deferred(b"load", new, b"minor"), "Older.lua": deferred(b"loadOlder", old)},
        version, "## OptionalDeps: LibStub")
    write(root / "!LTTLatest", {
        "LibStub.lua": stub, "Before.lua": before, LUA: new, "Build.lua": facts, "Copy.lua": script["Copy.lua"],
        "Latest.lua": script["Latest.lua"]}, version, "## OptionalDeps: LibStub, LTTPrior")


def test(old, new, build, *fault):
    with TemporaryDirectory(dir="build") as tmp:
        stage(Path(tmp), old, new, build, *fault)
        return check(tmp, "pair/fault" if fault else "pair/plan")


def check(root, name):
    return run([CT, "test", str(Path(root) / "!LTTLatest"), "--tests", str(HERE), "--client", "both",
                "--strict", "--name", name], stdout=PIPE, stderr=STDOUT, text=True)


def alone(old, new, build):
    with TemporaryDirectory(dir="build") as tmp:
        stage(Path(tmp), old, new, build)
        rmtree(Path(tmp) / "LTTPrior")
        return check(tmp, "pair/alone")


def planted(source):
    """Read each planted bug: the check it must fail, the broken library, what the check says."""
    for name, bug in json.loads((HERE / "faults.json").read_text()).items():
        if source.count(bug["find"].encode()) != 1:
            raise SystemExit(f"faults.json: {name} must match one place in {LUA}")
        yield name, source.replace(bug["find"].encode(), bug["change"].encode()), bug["symptom"]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--install", action="store_true")
    args = parser.parse_args()
    Path("build").mkdir(exist_ok=True)
    new = Path(LUA).read_bytes()
    older = {commit: data for commit, data in published().items() if FLOOR <= minor(data) < minor(new)}
    if not older:
        raise SystemExit("No older build on main. Raise the minor of this tree first")
    latest = max(older.values(), key=minor)
    build = check_output(["git", "describe", "--always", "--dirty"], text=True).strip()
    jobs = {f"{commit[:12]} minor {minor(data)} -> this tree": (data, new, build) for commit, data in older.items()}
    # This tree under itself stands for the first upgrade where every promise already holds.
    raised = new.replace(b'NewLibrary("LibThatThat-1.0", %d)' % minor(new),
                         b'NewLibrary("LibThatThat-1.0", %d)' % (minor(new) + 1))
    jobs["this tree -> the next minor"] = (new, raised, build)
    for name, broken, symptom in planted(new):
        # A bug in upgrading.* needs a prior build that promises the behavior.
        raise_it = broken.replace(b'NewLibrary("LibThatThat-1.0", %d)' % minor(new),
                                  b'NewLibrary("LibThatThat-1.0", %d)' % (minor(new) + 1))
        pair = (new, raise_it) if name.startswith("upgrading.") else (latest, broken)
        if name.startswith("front."):
            # The first copy to open two windows owns the shared click handler, so both carry the bug.
            pair = (broken, raise_it)
        jobs[f"planted bug: {name}"] = (*pair, build, name.split("/")[0], symptom)
    with ThreadPoolExecutor(4) as pool:
        results = dict(zip(jobs, pool.map(lambda job: test(*job), jobs.values())))
    results["!LTTLatest without LTTPrior"] = alone(latest, new, build)
    for name, result in results.items():
        print("FAIL" if result.returncode else "ok  ", name)
        if result.returncode:
            print(result.stdout)
    if any(result.returncode for result in results.values()):
        raise SystemExit(1)
    if args.install:
        run([CT, "validate", str(PLAN), "--strict"], check=True)
        with TemporaryDirectory(dir="build") as tmp:
            stage(Path(tmp) / "pair", latest, new, build)
            make_archive("build/LTTPair", "zip", Path(tmp) / "pair")
        run([CT, "compile", str(PLAN), "-o", "build/ltt-pair.ct"], check=True)
        print("build/LTTPair.zip\nbuild/ltt-pair.ct")


if __name__ == "__main__":
    main()
