"""Build and smoke-test a disposable in-game review addon on both clients."""
import argparse
import os
from pathlib import Path
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory

from packages import SCRIPTS, VERSIONS, bundle, clients, stage
from tools.embed import stage_ace
from tools.inventory import package

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ace", type=Path, help="Embed Ace3 for the settings link exercise")
ace = parser.parse_args().ace

dest = Path("build/LTTReleaseCheck.zip")
dest.parent.mkdir(exist_ok=True)
with TemporaryDirectory(dir=dest.parent) as tmp:
    folder = Path(tmp) / "LTTReleaseCheck"
    stage(folder, bundle())
    entries = list(SCRIPTS)
    if ace:
        libs = folder / "Libs"
        modules = ("CallbackHandler-1.0", "AceConsole-3.0", "AceGUI-3.0", "AceConfig-3.0")
        stage_ace(ace, libs, modules)
        entries.extend(f"Libs/{module}/{module}.xml" for module in modules)
    samples = ["Gallery.lua", "GalleryActions.lua", "GalleryLists.lua", "GalleryText.lua",
               "ReleaseCheck.lua", "SharedCheck.lua", "UXCheck.lua", "Decisions.lua", "ItemAdvice.lua",
               "Notices.lua", "Scopes.lua", "Placement.lua", "Practice.lua", "ImportCheck.lua", "StyleCheck.lua",
               "SettingsCheck.lua", "TrackerCheck.lua", "CardCheck.lua",
               "FinanceCheck.lua", "ReportCheck.lua", "BoundaryCheck.lua",
               "BagCheck.lua", "NoticeCheck.lua", "RecoveryCheck.lua", "DecisionCheck.lua"]
    for sample in samples:
        copyfile(Path("samples") / sample, folder / sample)
    for client, interface in clients.items():
        (folder / f"{folder.name}_{client}.toc").write_text("\n".join([
            f"## Interface: {interface}", "## Title: LibThatThat release check",
            "## Version: 1.0.17", *entries, *samples, ""]))
    if ace:
        (folder / VERSIONS).write_bytes(bundle(libs)[VERSIONS])
    run([os.environ.get("CT", "ct"), "test", folder, "--tests", "tests/release",
         "--client", "both", "--strict", *(["--ui-source"] if ace else [])], check=True)
    archive = Path(tmp) / dest.name
    package(folder, archive)
    archive.replace(dest)
print(dest)
