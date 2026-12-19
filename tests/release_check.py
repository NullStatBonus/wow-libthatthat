"""Build and smoke-test a disposable in-game review addon on both clients."""
import os
from pathlib import Path
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile

from packages import SCRIPTS, bundle, clients, stage

dest = Path("build/LTTReleaseCheck.zip")
dest.parent.mkdir(exist_ok=True)
with TemporaryDirectory(dir=dest.parent) as tmp:
    folder = Path(tmp) / "LTTReleaseCheck"
    stage(folder, bundle())
    samples = ["ReleaseCheck.lua", "SharedCheck.lua", "UXCheck.lua", "Decisions.lua", "ItemAdvice.lua",
               "Notices.lua", "Scopes.lua", "Placement.lua", "Practice.lua"]
    for sample in samples:
        copyfile(Path("samples") / sample, folder / sample)
    for client, interface in clients.items():
        (folder / f"{folder.name}_{client}.toc").write_text("\n".join([
            f"## Interface: {interface}", "## Title: LibThatThat release check",
            "## Version: 1.0.13", *SCRIPTS, *samples, ""]))
    run([os.environ.get("CT", "ct"), "test", folder, "--tests", "tests/release",
         "--client", "both", "--strict"], check=True)
    with ZipFile(dest, "w", ZIP_DEFLATED) as archive:
        for path in sorted(folder.rglob("*")):
            if path.is_file():
                archive.write(path, path.relative_to(tmp))
print(dest)
