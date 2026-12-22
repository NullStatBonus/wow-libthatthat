"""Generate one installable addon and its offline tests. Never overwrite an existing project."""
from argparse import ArgumentParser
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
from subprocess import check_output
from tarfile import open as open_tar
from tempfile import TemporaryDirectory
from urllib.request import urlopen
from zipfile import ZipFile

from embed import ROOT, SCRIPTS, VERSIONS, bundle, stage
from inventory import CLIENTS, FOUNDRY_COMMIT, FOUNDRY_PIN, FOUNDRY_VERSION, inventory, package
from starter_pins import ACE_COMMIT, ACE_PIN

SOURCE = ROOT / "samples/starter"
PRESETS = ("native", "ace3", "foundry")
ACE_URL = f"https://codeload.github.com/WoWUIDev/Ace3/tar.gz/{ACE_COMMIT}"
ACE_HASH = "b7e14bfe7c73c6b3f38af285d7916905c8298f3779012c8430180e770c2968d1"
FOUNDRY_ZIP = f"Foundry-1.0-{FOUNDRY_VERSION}.zip"
FOUNDRY_URL = f"https://github.com/Royaleint/Foundry/releases/download/{FOUNDRY_VERSION}/{FOUNDRY_ZIP}"
FOUNDRY_HASH = "5a10fef7dc4705b2861501bb15d3be2291b8189fd6962f4fc23f8fd8f29f90b0"
DEFAULT_REASON = "native startup by default"
PROJECT_REASON = "project preset"


def unique_keys(pairs):
    result = dict(pairs)
    if len(pairs) != len(result):
        raise ValueError("Duplicate key in starter.json")
    return result


def artifact(args, path, url, expected):
    if not path.exists():
        if args.offline or path == args.foundry:
            raise ValueError(f"Missing cached package {path}")
        args.cache.mkdir(parents=True, exist_ok=True)
        with urlopen(url, timeout=30) as response:
            data = response.read(2_000_000)
        if sha256(data).hexdigest() != expected:
            raise ValueError(f"Download hash mismatch for {url}")
        with path.open("xb") as out:
            out.write(data)
    if path.is_symlink() or sha256(path.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Package hash mismatch for {path}")
    return path


def install(root, pins, files, read):
    # Only ship exact, reviewed file bytes. No extraction of arbitrary archive paths.
    for filename in files:
        data = read(filename)
        if sha256(data).hexdigest() != pins[filename]:
            raise ValueError(f"File hash mismatch for {filename}")
        dest = root / filename
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)


def dependencies(args, libs, preset, events):
    modules = ["CallbackHandler-1.0", "AceDB-3.0"]
    if preset == "ace3":
        modules.append("AceAddon-3.0")
        if events:
            modules.append("AceEvent-3.0")
    files = [f"{m}/{m}.{ext}" for m in modules for ext in ("lua", "xml")]
    files.append("LICENSE-Ace3.txt")
    if args.ace:
        if not re.search(rf"^Commit: {ACE_COMMIT}$", (args.ace / "VERSIONS.txt").read_text(), re.M):
            raise ValueError(f"Expected Ace3 commit {ACE_COMMIT}")
        install(libs, ACE_PIN, files, lambda f: (args.ace / f).read_bytes())
    else:
        archive = artifact(args, args.cache / f"Ace3-{ACE_COMMIT}.tar.gz", ACE_URL, ACE_HASH)
        with open_tar(archive, "r:gz") as tar:
            def read(f):
                name = "LICENSE.txt" if f == "LICENSE-Ace3.txt" else f
                return tar.extractfile(f"Ace3-{ACE_COMMIT}/{name}").read()
            install(libs, ACE_PIN, files, read)
    (libs / "VERSIONS.txt").write_text(f"Ace3\nCommit: {ACE_COMMIT}\n")
    entries = [f"Libs/{m}/{m}.xml" for m in modules]
    if preset == "foundry":
        archive = artifact(args, args.foundry or args.cache / FOUNDRY_ZIP, FOUNDRY_URL, FOUNDRY_HASH)
        root = libs / "Foundry-1.0"
        with ZipFile(archive) as z:
            install(root, FOUNDRY_PIN, FOUNDRY_PIN, lambda f: z.read("Foundry-1.0/" + f))
        (root / "VERSIONS.txt").write_text(f"Foundry {FOUNDRY_VERSION}\nCommit: {FOUNDRY_COMMIT}\n")
        entries.extend("Libs/Foundry-1.0/" + f for f in FOUNDRY_PIN if f.endswith(".lua"))
    return entries


def create(args):
    name, output = args.name, args.output
    if not re.fullmatch("[A-Za-z][A-Za-z0-9]{1,31}", name):
        raise ValueError("Use 2–32 ASCII letters or digits, starting with a letter")
    if output.exists() or output.is_symlink():
        raise FileExistsError(output)
    preset = "tracker" if args.tracker else args.preset or "native"
    events = args.events
    reason = PROJECT_REASON if args.preset or args.tracker else DEFAULT_REASON
    if args.project:
        if events:
            raise ValueError("Use the event selection recorded in the project")
        previous = json.loads(args.project.read_text(), object_pairs_hook=unique_keys)
        if not isinstance(previous, dict):
            raise ValueError("Expected generated starter.json")
        preset, events, reason = (previous.get(k) for k in ("preset", "events", "reason"))
        if preset not in (*PRESETS, "tracker") or type(events) is not bool:
            raise ValueError("Unknown starter selection")
        if reason != PROJECT_REASON and not (reason == DEFAULT_REASON and preset == "native"):
            raise ValueError("Unknown startup selection reason")
    tracker = preset == "tracker"
    if (tracker and (events or args.ace)) or (args.foundry and preset != "foundry"):
        raise ValueError("Conflicting service selection")
    revision = args.revision or check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=output.parent) as tmp:
        project = Path(tmp) / "project"
        addon = project / name
        stage(addon, bundle(revision=revision))
        libs = addon / "Libs"
        entries = [*SCRIPTS]
        if not tracker:
            entries.extend(dependencies(args, libs, preset, events))
        for file in (["Locales.lua"] if tracker else ["Locales.lua", "ProfileActions.lua"]):
            copyfile(SOURCE / file, addon / file)
            entries.append(file)
        feature = (SOURCE / ("Tracker.lua" if tracker else "Main.lua")).read_text()
        if events:
            feature += (SOURCE / "Merchant.lua").read_text()
        (addon / "Main.lua").write_text(feature)
        copyfile(SOURCE / "loaders" / (("native" if tracker else preset) + ".lua"), addon / "Loader.lua")
        entries.extend(("Main.lua", "Loader.lua"))
        for client, interface in CLIENTS.items():
            (addon / f"{name}_{client}.toc").write_text("\n".join([
                f"## Interface: {interface}", f"## Title: {name}", "## Version: 0.1.0",
                f"## X-LTT-Starter: {preset}", f"## X-LTT-Events: {str(events).lower()}",
                *([] if tracker else [f"## SavedVariables: {name}DB"]), *entries, ""]))
        if not tracker:
            (addon / VERSIONS).write_bytes(bundle(libs, revision)[VERSIONS])
        record = dict(name=name, preset=preset, reason=reason, events=events, revision=revision,
                      writer=None if tracker else "AceDB-3.0", modules=inventory(addon))
        if args.project and record != previous:
            raise ValueError("Project identity, ownership or dependency pins changed")
        (project / "starter.json").write_text(json.dumps(record, indent=2) + "\n")
        (project / "tests").mkdir()
        copyfile(SOURCE / "ltt_options.lua", project / "tests/ltt_options.lua")
        # Editors read these annotations from the project. The addon never loads them.
        copyfile(SOURCE / "LibThatThat.types.lua", project / "LibThatThat.types.lua")
        for test in (["tracker", "tracker_options"] if tracker else
                     ["settings", "options"] + (["events"] if events else [])):
            source = (SOURCE / f"test_{test}.lua").read_text().replace("__ADDON__", name)
            (project / f"tests/test_{test}.lua").write_text(source)
        package(addon, project / f"{name}.zip")
        project.rename(output)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("name")
    parser.add_argument("output", type=Path)
    choice = parser.add_mutually_exclusive_group()
    choice.add_argument("--preset", choices=PRESETS, help="optional project startup, defaults to native")
    choice.add_argument("--tracker", action="store_true", help="transient tracker with no database")
    choice.add_argument("--project", type=Path, help="repeat the selection from generated starter.json")
    parser.add_argument("--events", action="store_true", help="include the merchant close example")
    parser.add_argument("--ace", type=Path, help="local pinned Ace3 source instead of cached download")
    parser.add_argument("--foundry", type=Path, help="local pinned Foundry release ZIP")
    parser.add_argument("--revision", help="verify full LTT commit, defaults to HEAD")
    parser.add_argument("--cache", type=Path, default=Path(os.environ.get("LTT_CACHE", ROOT / "build/starter-cache")))
    parser.add_argument("--offline", action="store_true", help="require local dependencies")
    try:
        create(parser.parse_args())
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
