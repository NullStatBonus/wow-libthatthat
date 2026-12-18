"""Generate one independently installable Ace3/LTT addon and its offline test."""
from argparse import ArgumentParser
from pathlib import Path
import re
from shutil import copyfile, copytree
from tempfile import TemporaryDirectory

from embed import ROOT, SCRIPTS, VERSIONS, bundle, stage
from inventory import CLIENTS, package

MODULES = ("CallbackHandler-1.0", "AceAddon-3.0", "AceDB-3.0", "AceDBOptions-3.0",
           "AceConsole-3.0", "AceGUI-3.0", "AceConfig-3.0")


def create(name, output, ace, revision):
    if not re.fullmatch("[A-Za-z][A-Za-z0-9]{1,31}", name):
        raise ValueError("Use 2–32 ASCII letters or digits, starting with a letter")
    if output.exists() or output.is_symlink():
        raise FileExistsError(output)
    commit = re.search(r"Commit:\s+([0-9a-f]{40})\b", (ace / "VERSIONS.txt").read_text())
    if not commit:
        raise ValueError("Expected pinned Ace3 provenance in VERSIONS.txt")
    source = ROOT / "samples/starter"
    output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=output.parent) as tmp:
        project = Path(tmp) / "project"
        addon = project / name
        stage(addon, bundle(revision=revision))
        libs = addon / "Libs"
        for module in MODULES:
            copytree(ace / module, libs / module, symlinks=True)
        copyfile(ace / "LICENSE-Ace3.txt", libs / "LICENSE-Ace3.txt")
        (libs / "VERSIONS.txt").write_text("Ace3\nCommit: " + commit[1] + "\n")
        for file in ("Main.lua", "Locales.lua"):
            copyfile(source / file, addon / file)
        entries = [*SCRIPTS, *(f"Libs/{m}/{m}.xml" for m in MODULES), "Locales.lua", "Main.lua"]
        for client, interface in CLIENTS.items():
            (addon / f"{name}_{client}.toc").write_text("\n".join([
                f"## Interface: {interface}", f"## Title: {name}", "## Version: 0.1.0",
                f"## SavedVariables: {name}DB", *entries, ""]))
        (addon / VERSIONS).write_bytes(bundle(libs, revision)[VERSIONS])
        (project / "tests").mkdir()
        test = (source / "test_settings.lua").read_text().replace("__ADDON__",name)
        (project / "tests/test_settings.lua").write_text(test)
        package(addon, project / f"{name}.zip")
        project.rename(output)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("name")
    parser.add_argument("output", type=Path)
    parser.add_argument("--ace", type=Path, required=True)
    parser.add_argument("--revision", required=True)
    args = parser.parse_args()
    create(args.name, args.output, args.ace, args.revision)
