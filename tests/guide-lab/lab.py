"""Pack or test LTT Guide Lab, the temporary addon that shows every state of the guide in the game.

It is never part of a release, !LTTLatest or LTTPrior.

  python3 tests/guide-lab/lab.py          write build/LTTGuideLab.zip
  CT=ct python3 tests/guide-lab/lab.py --test   run its tests on both clients
"""
import argparse
import os
from pathlib import Path
from shutil import copyfile, copytree, make_archive
from subprocess import run
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]
NAME = "LTTGuideLab"


def stage(root):
    """Write the addon with the library of this tree."""
    folder = copytree(ROOT / "tests/guide-lab" / NAME, Path(root) / NAME)
    (folder / "Libs").mkdir()
    for source in ("vendor/LibStub.lua", "LibThatThat-1.0.lua", "LICENSE"):
        copyfile(ROOT / source, folder / "Libs" / Path(source).name)
    return folder


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--test", action="store_true")
    parser.add_argument("--name", help="with --test: only the tests whose name contains this, such as 'guide changes/'")
    parser.add_argument("--render", metavar="DIR", help="with --test: also write a browser preview")
    args = parser.parse_args()
    (ROOT / "build").mkdir(exist_ok=True)
    with TemporaryDirectory(dir=ROOT / "build") as tmp:
        folder = stage(tmp)
        if args.test:
            tests = Path(tmp) / "tests"
            tests.mkdir()
            for name in ("test_lab.lua", "test_changes.lua"):
                copyfile(ROOT / "tests/guide-lab" / name, tests / name)
            copyfile(ROOT / "tests/ct/guide_helpers.lua", tests / "guide_helpers.lua")
            extra = ["--name", args.name or "guide lab/shows"] if args.name or args.render else []
            extra += ["--render", args.render] if args.render else []
            raise SystemExit(run([os.environ.get("CT", "ct"), "test", str(folder), "--tests", str(tests),
                                  "--client", "both", "--strict", "--confidence", *extra]).returncode)
        archive = make_archive(ROOT / "build" / NAME, "zip", tmp, NAME)
    print(Path(archive).relative_to(ROOT))


if __name__ == "__main__":
    main()
