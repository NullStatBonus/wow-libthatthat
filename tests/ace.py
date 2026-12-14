"""Run isolated settings tests against unmodified Ace3 in a local Libs tree."""
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import run
import sys
from tempfile import TemporaryDirectory

libs = Path(sys.argv[1])
modules = ("CallbackHandler-1.0", "AceDB-3.0", "AceConsole-3.0", "AceGUI-3.0",
           "AceConfig-3.0", "AceDBOptions-3.0")
with TemporaryDirectory(dir=".") as tmp:
    addon = Path(tmp) / "SettingsFixture"
    addon.mkdir()
    copyfile("vendor/LibStub.lua", addon / "LibStub.lua")
    copyfile("LibThatThat-1.0.lua", addon / "LibThatThat-1.0.lua")
    files = ["LibStub.lua", "LibThatThat-1.0.lua"]
    for module in modules:
        copytree(libs / module, addon / module)
        files.append(f"{module}\\{module}.xml")
    for flavor, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (addon / f"SettingsFixture_{flavor}.toc").write_text(
            f"## Interface: {interface}\n## Title: SettingsFixture\n## SavedVariables: FixtureDB\n"
            + "\n".join(files) + "\n")
    run([os.environ.get("CT", "ct"), "test", str(addon), "--tests", "tests/ace",
         "--client", "both", "--strict"], check=True)
