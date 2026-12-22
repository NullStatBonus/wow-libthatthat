"""Build live UI on each older build, then load this tree under it, on both simulated clients.

Older builds come from main, so a release joins this matrix as soon as it ships.
"""
import os
from pathlib import Path
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory

from packages import clients
from test_minor import LUA, minor, published

# The baseline and every later build. Earlier minors keep their own upgrade tests.
FLOOR = 18
# Older copies hold on to the functions they shipped with, as live controllers do.
KEEP = """local _,ns=...
local lib,minor=LibStub("LibThatThat-1.0")
local copy={}
for k,v in pairs(lib) do copy[k]=v end
ns.%s,ns.%sMinor=copy,minor
"""


def raised(source):
    """Give this tree a higher minor, so it also upgrades an equal build."""
    number = minor(source)
    return source.replace(b'NewLibrary("LibThatThat-1.0", %d)' % number,
                          b'NewLibrary("LibThatThat-1.0", %d)' % (number + 1))


def deferred(source):
    """Load this tree when a test asks for it, so older UI is already live."""
    return (b"local _,ns=...\nfunction ns.loadNewer()\nlocal function load(...)\n" + raised(source)
            + b"\nend\nload()\n" + (KEEP % ("newer", "new")).split("\n", 1)[1].encode() + b"end\n")


current = Path(LUA).read_bytes()
older = {f"{commit[:12]} minor {minor(data)}": data
         for commit, data in published().items() if minor(data) >= FLOOR}
if not older:
    raise SystemExit(f"No build on main at minor {FLOOR} or later")
if current not in older.values():
    older["this tree"] = current
for name, data in older.items():
    with TemporaryDirectory(dir=".") as tmp:
        addon = Path(tmp) / "MixedFixture"
        addon.mkdir()
        copyfile("vendor/LibStub.lua", addon / "LibStub.lua")
        (addon / "Old.lua").write_bytes(data)
        (addon / "New.lua").write_bytes(deferred(current))
        (addon / "KeepOld.lua").write_text(KEEP % ("old", "old"))
        for flavor, interface in clients.items():
            (addon / f"MixedFixture_{flavor}.toc").write_text("\n".join([
                f"## Interface: {interface}", "## Title: MixedFixture",
                "LibStub.lua", "Old.lua", "KeepOld.lua", "New.lua", ""]))
        print(f"{name} -> this tree", flush=True)
        run([os.environ.get("CT", "ct"), "test", str(addon), "--tests", "tests/mixed",
             "--client", "both", "--strict"], check=True)
