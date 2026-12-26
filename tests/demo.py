"""Build LTTNoticesDemo, a temporary addon that shows the shared notices (#110) in game.

It carries this tree's library, so it works alone or beside other addons.
Delete this file and tests/demo when the feature ships.
"""
import os
from pathlib import Path
from shutil import make_archive
from subprocess import check_output, run
from tempfile import TemporaryDirectory

from pair import write
from test_minor import LUA, minor

NAME = "LTTNoticesDemo"
BEFORE = b'local _,ns=...\nlocal lib=LibStub("LibThatThat-1.0",true)\nns.before=lib and lib.NewWindow\n'
library = Path(LUA).read_bytes()
build = check_output(["git", "describe", "--always", "--dirty"], text=True).strip()
Path("build").mkdir(exist_ok=True)
with TemporaryDirectory(dir="build") as tmp:
    write(Path(tmp) / NAME, {"LibStub.lua": Path("vendor/LibStub.lua").read_bytes(), "Before.lua": BEFORE, LUA: library,
                             "Build.lua": b"local _,ns=...\nns.minor=%d\n" % minor(library),
                             "Demo.lua": Path("tests/demo/Demo.lua").read_bytes()},
          (minor(library), build), "## OptionalDeps: LibStub", "## SavedVariables: LTTNoticesDemoDB")
    run([os.environ.get("CT", "ct"), "test", str(Path(tmp) / NAME), "--tests", "tests/demo", "--client", "both",
         "--strict"], check=True)
    make_archive(f"build/{NAME}", "zip", tmp)
print(f"build/{NAME}.zip")
