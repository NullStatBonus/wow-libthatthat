"""Build and test the upgrade pair: two addons that carry an older library and this one.

LTTPairOld opens UI with a released build. LTTPairNew then loads this tree on demand, and
this tree again at a higher minor, which stands for the next release. The same cases run
here on both simulated clients and in game through plans/ltt-pair.yaml.

  python3 tests/pair.py            test every released build, then each planted bug
  python3 tests/pair.py --install  also write build/LTTPair.zip and build/ltt-pair.ct
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
from shutil import copyfile, make_archive
from subprocess import PIPE, STDOUT, check_output, run
from tempfile import TemporaryDirectory

from packages import clients
from test_minor import LUA, minor, published

FLOOR = 18
HERE = Path("tests/pair")
PLAN = Path("plans/ltt-pair.yaml")
CT = os.environ.get("CT", "ct")


def later(source):
    """Load this tree again on request, under the minor the caller names."""
    number = b'NewLibrary("LibThatThat-1.0", %d)' % minor(source)
    if source.count(number) != 1:
        raise ValueError("Expected one library registration")
    return (b"function LTTPair.load(minor)\nLTTPair.loading=minor\nlocal function load(...)\n"
            + source.replace(number, b'NewLibrary("LibThatThat-1.0", LTTPair.loading)')
            + b"\nend\nload()\nend\n")


def toc(folder, files, version, *fields):
    number, build = version
    for flavor, interface in clients.items():
        (folder / f"{folder.name}_{flavor}.toc").write_text("\n".join([
            f"## Interface: {interface}", f"## Title: {folder.name}", f"## Version: 0.0.{number}",
            f"## Notes: Development test for LibThatThat {build}. Remove it after testing.", *fields, *files, ""]))


def stage(root, old, new, version, fault="", symptom=""):
    """Write both addon folders."""
    older, newer = root / "LTTPairOld", root / "LTTPairNew"
    for folder, source in ((older, old), (newer, new)):
        folder.mkdir(parents=True)
        copyfile("vendor/LibStub.lua", folder / "LibStub.lua")
        (folder / LUA).write_bytes(source)
    for name in ("Cases.lua", "Pair.lua"):
        copyfile(HERE / name, older / name)
    (older / "Build.lua").write_text(
        f'local _,ns=...\nns.expected={{{minor(old)},{minor(new)},{minor(new) + 1}}}\n'
        f'ns.fault,ns.symptom="{fault}","{symptom}"\n')
    (newer / "Keep.lua").write_text("LTTPair.keep()\n")
    (newer / "Later.lua").write_bytes(later(new))
    toc(older, ["LibStub.lua", LUA, "Build.lua", "Cases.lua", "Pair.lua"], version, "## OptionalDeps: LibStub, CheckThat")
    toc(newer, ["LibStub.lua", LUA, "Keep.lua", "Later.lua"], version,
        "## Dependencies: LTTPairOld", "## LoadOnDemand: 1")


def test(old, new, version, *fault):
    with TemporaryDirectory(dir="build") as tmp:
        stage(Path(tmp), old, new, version, *fault)
        return run([CT, "test", str(Path(tmp) / "LTTPairOld"), "--tests", str(HERE), "--client", "both",
                    "--strict", "--name", "pair/fault" if fault else "pair/plan"],
                   stdout=PIPE, stderr=STDOUT, text=True)


def planted(source):
    """Read each planted bug: the check it must fail, the broken library, what the check says."""
    for check, bug in json.loads((HERE / "faults.json").read_text()).items():
        if source.count(bug["find"].encode()) != 1:
            raise SystemExit(f"faults.json: {check} must match one place in {LUA}")
        yield check, source.replace(bug["find"].encode(), bug["change"].encode()), bug["symptom"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--install", action="store_true")
    args = parser.parse_args()
    Path("build").mkdir(exist_ok=True)
    new = Path(LUA).read_bytes()
    older = {commit: data for commit, data in published().items() if FLOOR <= minor(data) < minor(new)}
    if not older:
        raise SystemExit("No older build on main. Raise the minor of this tree first")
    version = minor(new), check_output(["git", "describe", "--always", "--dirty"], text=True).strip()
    latest = max(older.values(), key=minor)
    jobs = {f"{commit[:12]} minor {minor(data)} -> this tree": (data, new, version) for commit, data in older.items()}
    jobs.update({f"planted bug: {check}": (latest, broken, version, check, symptom)
                 for check, broken, symptom in planted(new)})
    with ThreadPoolExecutor(4) as pool:
        results = dict(zip(jobs, pool.map(lambda job: test(*job), jobs.values())))
    for name, result in results.items():
        print("FAIL" if result.returncode else "ok  ", name)
        if result.returncode:
            print(result.stdout)
    if any(result.returncode for result in results.values()):
        raise SystemExit(1)
    if args.install:
        run([CT, "validate", str(PLAN), "--strict"], check=True)
        with TemporaryDirectory(dir="build") as tmp:
            stage(Path(tmp) / "pair", latest, new, version)
            make_archive("build/LTTPair", "zip", Path(tmp) / "pair")
        run([CT, "compile", str(PLAN), "-o", "build/ltt-pair.ct"], check=True)
        print("build/LTTPair.zip\nbuild/ltt-pair.ct")


if __name__ == "__main__":
    main()
