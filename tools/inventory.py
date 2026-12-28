"""Inspect a trusted staged addon and verify its final ZIP without extracting it."""
import argparse
from hashlib import sha256
import json
from pathlib import Path, PurePosixPath
import re
from subprocess import CalledProcessError, check_output, DEVNULL
from xml.etree import ElementTree
from zipfile import ZipFile, ZIP_DEFLATED

if __package__:
    from .starter_pins import ACE_COMMIT, ACE_PIN
else:
    from starter_pins import ACE_COMMIT, ACE_PIN

CLIENTS = {"Vanilla": 11509, "Camelot": 16001}
STUB = "Libs/LibStub/LibStub.lua"
LTT = "LibThatThat-1.0"
ITEM_BASE = "AceGUI-3.0-DropDown-ItemBase"
VERSIONS = f"Libs/{LTT}/Versions.lua"
SOURCE = Path(__file__).resolve().parents[1]
LOADERS = SOURCE / "samples/starter/loaders"
PIN = re.compile(r'\{major="([^"]+)", minor=(\d+), sha256="([a-f0-9]{64})"(?:, revision="([a-f0-9]{40})")?\}')
# Hash the packaged files, whose line endings differ from the source tree.
FOUNDRY_VERSION = "v1.0.118"
FOUNDRY_COMMIT = "c3766067807513133b16eabc926a46c128cc954c"
FOUNDRY_PIN = {
    "Foundry.lua": "cde9eeb4e8e9eafeaef80529a4a15a7876d81166502a415ea7abbb39e2ff29b8",
    "Modules/Events.lua": "7e6586aad0897211ad8185f1dd6bde5a8c7e9fb24d62501c8f558adf5154c526",
    "Modules/Lifecycle.lua": "b0ff10c00b8a44f1e650fed4c064195c51af1d1a0057baebf361a7afcd18eb95",
    "LICENSE": "d6592ddb28168a3e6828eb99ed701398bcae02df606a355f6abd61cef60e0a39",
}
FOUNDRY_DIR = "Libs/Foundry-1.0/"
FOUNDRY_MODULES = {
    FOUNDRY_DIR + "Foundry.lua": "Foundry-1.0",
    FOUNDRY_DIR + "Modules/Events.lua": "Foundry-1.0.Events",
    FOUNDRY_DIR + "Modules/Lifecycle.lua": "Foundry-1.0.Lifecycle",
}
DECL = re.compile(rb'local\s+\w*MAJOR\s*,\s*\w*MINOR\s*=\s*["\x27]([^"\x27]+)["\x27]\s*,\s*(\d+)')


def paths(root):
    files = {}
    seen = set()
    for p in root.rglob("*"):
        name = p.relative_to(root).as_posix()
        if p.is_symlink() or name.casefold() in seen or "\\" in name:
            raise ValueError(f"Unsafe or ambiguous path: {name}")
        seen.add(name.casefold())
        if p.is_file():
            files[name] = p
    return files


def _manifest(root, files, client, interface):
    toc = files.get(f"{root.name}_{client}.toc")
    if not toc:
        raise ValueError(f"Missing {client} manifest")
    lines = [line.strip() for line in toc.read_text(encoding="utf-8-sig").splitlines()]

    def field(key):
        match = re.compile(rf"^##\s*{key}\s*:", re.I)
        values = [s.partition(":")[2].strip() for s in lines if match.match(s)]
        if len(values) > 1:
            raise ValueError(f"Repeated {key} in {toc}")
        return values[0] if values else None

    if field("Interface") != str(interface):
        raise ValueError(f"Incorrect interface in {toc}")
    preset, events = field("X-LTT-Starter"), field("X-LTT-Events")
    if preset is not None or events is not None:
        if preset not in ("tracker", "native", "ace3", "foundry") or events not in ("true", "false"):
            raise ValueError(f"Invalid starter settings in {toc}")
        expected = None if preset == "tracker" else root.name + "DB"
        if field("SavedVariables") != expected or field("SavedVariablesPerCharacter") is not None:
            raise ValueError(f"Incorrect starter SavedVariables in {toc}")
        events = events == "true"
    elif "Loader.lua" in files and VERSIONS in files:
        loader = files["Loader.lua"].read_bytes()
        if any(loader == path.read_bytes() for path in LOADERS.glob("*.lua")):
            raise ValueError(f"Missing starter settings in {toc}")
    seen = set()
    order = []

    def visit(name):
        path = files.get(name)
        if not path or name in seen:
            raise ValueError(f"{client} missing, mis-cased or repeated file: {name}")
        seen.add(name)
        if name.lower().endswith(".xml"):
            try:
                tree = ElementTree.parse(path)
            except ElementTree.ParseError as exc:
                raise ValueError(f"{client} invalid XML: {name}") from exc
            for node in tree.iter():
                tag = node.tag.split("}")[-1]
                if preset and tag != "Ui" and (tag not in ("Script", "Include") or
                        "file" not in node.attrib or (node.text or "").strip()):
                    raise ValueError(f"{client} unsupported starter XML in {name}")
                if tag in ("Script", "Include") and "file" in node.attrib:
                    child = node.attrib["file"].replace("\\", "/")
                    visit(str(PurePosixPath(name).parent / child))
        else:
            order.append(name)

    for line in lines:
        if line and not line.startswith("#"):
            visit(line.replace("\\", "/"))
    return (preset, events), order


def _library_order(files, scripts):
    order = [s for s in scripts if s.startswith("Libs/")]
    if not order or order[0] != STUB or not re.search(rb'LIBSTUB_MINOR\s*=\s*"LibStub",\s*2\b', files[STUB].read_bytes()):
        raise ValueError("Load one compatible LibStub first")
    # Earlier generated projects call AceAddon at file scope. Hosts can legitimately
    # load localization or namespace declarations first.
    if "Main.lua" in scripts and scripts.index("Main.lua") < scripts.index(order[-1]):
        if b'LibStub("AceAddon-3.0"):NewAddon(' in files["Main.lua"].read_bytes():
            raise ValueError("Load dependencies before the starter entry point")
    return order


def libraries(root, files, client, interface):
    _, scripts = _manifest(root, files, client, interface)
    return _library_order(files, scripts)


def startup_evidence(root, files=None):
    """Return the declared preset and actual expanded script order before policy checks."""
    files = paths(root) if files is None else files
    scripts = {}
    modes = set()
    for client, interface in CLIENTS.items():
        mode, scripts[client] = _manifest(root, files, client, interface)
        modes.add(mode)
    if len(modes) != 1:
        raise ValueError("Starter settings differ between manifests")
    preset, events = modes.pop()
    return {"preset": preset, "events": events, "scripts": scripts}


def _check_starter(evidence, files):
    preset = evidence["preset"]
    if preset == "tracker" and evidence["events"]:
        raise ValueError("Tracker cannot request managed events")
    order = [STUB, f"Libs/{LTT}/{LTT}.lua", VERSIONS]
    required = {}
    if preset != "tracker":
        ace = ["CallbackHandler-1.0", "AceDB-3.0"]
        if preset == "ace3":
            ace.append("AceAddon-3.0")
            if evidence["events"]:
                ace.append("AceEvent-3.0")
        order.extend(f"Libs/{name}/{name}.lua" for name in ace)
        required.update({"Libs/" + k: v for k, v in ACE_PIN.items()
                         if k == "LICENSE-Ace3.txt" or k.split("/")[0] in ace})
        if "Libs/VERSIONS.txt" not in files or files["Libs/VERSIONS.txt"].read_text().splitlines() != [
                "Ace3", f"Commit: {ACE_COMMIT}"]:
            raise ValueError("Stale Ace3 provenance")
    if preset == "foundry":
        order.extend(FOUNDRY_MODULES)
        required.update({FOUNDRY_DIR + k: v for k, v in FOUNDRY_PIN.items()})
        stamp = files.get(FOUNDRY_DIR + "VERSIONS.txt")
        if not stamp or stamp.read_text().splitlines() != [f"Foundry {FOUNDRY_VERSION}", f"Commit: {FOUNDRY_COMMIT}"]:
            raise ValueError("Stale Foundry provenance")
    order.append("Locales.lua")
    if preset != "tracker":
        order.append("ProfileActions.lua")
    order.extend(["Main.lua", "Loader.lua"])
    for client, scripts in evidence["scripts"].items():
        if scripts != order:
            raise ValueError(f"Incorrect {client} startup order for {preset}")
    # Check actual files against the reviewed release even when someone rebuilt
    # Versions.lua from modified inputs. Inactive service code cannot ship either.
    loader = "native" if preset == "tracker" else preset
    if files["Loader.lua"].read_bytes() != (LOADERS / f"{loader}.lua").read_bytes():
        raise ValueError(f"Incorrect starter loader for {preset}")
    checksums = dict(s.split()[::-1] for s in (SOURCE / "SHA256SUMS").read_text().splitlines())
    required[STUB] = checksums["vendor/LibStub.lua"]
    required[f"Libs/{LTT}/LICENSE"] = checksums["LICENSE"]
    runtime = f"Libs/{LTT}/{LTT}.lua"
    required[runtime] = checksums[f"{LTT}.lua"]
    for name, digest in required.items():
        if name not in files or sha256(files[name].read_bytes()).hexdigest() != digest:
            raise ValueError(f"Missing or changed starter dependency: {name}")
    for name in files:
        if name.startswith("Libs/") and name.endswith(".lua") and name not in order:
            raise ValueError(f"Unexpected starter dependency: {name}")
    # A later documentation commit must not invalidate an earlier, identical release.
    entries = PIN.findall(files[VERSIONS].read_text())
    if not entries or entries[0][0] != LTT or not entries[0][3]:
        raise ValueError("Missing starter LTT commit")
    revision = entries[0][3]
    try:
        if (check_output(["git", "cat-file", "-t", revision], cwd=SOURCE, stderr=DEVNULL) != b"commit\n"
                or check_output(["git", "show", f"{revision}:{LTT}.lua"], cwd=SOURCE, stderr=DEVNULL)
                != files[runtime].read_bytes()):
            raise ValueError("Starter LTT commit does not match runtime")
    except CalledProcessError as exc:
        raise ValueError("Cannot verify starter LTT commit") from exc


def modules(root, starter=True):
    files = paths(root)
    evidence = startup_evidence(root, files)
    if starter and evidence["preset"]:
        _check_starter(evidence, files)
    era, forever = [_library_order(files, order) for order in evidence["scripts"].values()]
    if era != forever:
        raise ValueError("Library order differs between manifests")
    if VERSIONS in era and (f"Libs/{LTT}/{LTT}.lua" not in era or era[1:3] != [f"Libs/{LTT}/{LTT}.lua", VERSIONS]):
        raise ValueError("Load LTT and Versions.lua immediately after LibStub")
    revision = None
    for source in ("Libs/VERSIONS.txt", "Libs/PROVENANCE.md"):
        if source in files:
            match = re.search(r"Commit:\s+([0-9a-f]{40})\b", files[source].read_text())
            if match:
                revision = match[1]
    pins = {}
    for name in era[1:]:
        path = files[name]
        major = path.stem
        if name == VERSIONS:
            continue
        raw = path.read_bytes()
        if name in FOUNDRY_MODULES:
            match = re.search(rb'(?m)^local API_VERSION = (\d+)\s*$', raw)
            if not match or evidence["preset"] != "foundry":
                raise ValueError(f"Unexpected Foundry file: {name}")
            pins[FOUNDRY_MODULES[name]] = (int(match[1]), raw, FOUNDRY_COMMIT)
            continue
        elif "/widgets/" in name:
            if b"LibStub:NewLibrary" not in raw:
                continue
            match = re.search(rb'local ItemBase = \{.*?version = (\d+),', raw, re.S)
            if not match or ITEM_BASE.encode() not in raw:
                raise ValueError(f"Unrecognized widget library: {name}")
            major, minor = ITEM_BASE, int(match[1])
        elif major == LTT:
            match = re.search(rb'NewLibrary\("LibThatThat-1.0",\s*(\d+)\)', raw)
            if not match or VERSIONS not in era or era.index(VERSIONS)<era.index(name) or f"Libs/{LTT}/LICENSE" not in files:
                raise ValueError("Incomplete LTT embed")
            minor = int(match[1])
        elif major == "LibDeflate":
            match = re.search(rb'local _MINOR = (\d+)', raw)
            if not match or "Libs/LibDeflate/LICENSE.txt" not in files:
                raise ValueError("Incomplete LibDeflate embed")
            minor = int(match[1])
        else:
            match = DECL.search(raw)
            if not match or match[1].decode() != major:
                raise ValueError(f"Unknown library declaration: {name}")
            minor = int(match[2])
        if major in pins or major == "LibStub":
            raise ValueError(f"Duplicate module: {major}")
        pins[major] = (minor, raw, None if major in (LTT,"LibDeflate") else revision)
    if any(k.startswith(("Ace","CallbackHandler")) for k in pins):
        if not ({"Libs/LICENSE.txt","Libs/LICENSE-Ace3.txt"} & files.keys()):
            raise ValueError("Missing Ace license")
        if next((k for k in pins if k != LTT), None) != "CallbackHandler-1.0":
            raise ValueError("Load CallbackHandler before Ace modules")
    return pins


def inventory(root):
    pins = modules(root)
    if LTT in pins:
        data = (root / VERSIONS).read_text()
        entries = PIN.findall(data)
        # Historical host manifests omitted AceGUI's internal registration.
        declared = [e[0] for e in entries]
        if declared != list(pins) and not (pins[LTT][0] < 9 and declared == [k for k in pins if k != ITEM_BASE]):
            raise ValueError("Stale dependency list or order")
        for major, version, digest, revision in entries:
            minor, raw, source = pins[major]
            if int(version)!=minor or digest!=sha256(raw).hexdigest() or (source and source!=revision):
                raise ValueError(f"Stale metadata for {major}")
            pins[major] = (minor, raw, revision or None)
    return [dict(major=k, minor=v, sha256=sha256(raw).hexdigest(), revision=rev)
            for k,(v,raw,rev) in pins.items()]


def shipping(root):
    inventory(root)
    for name, path in sorted(paths(root).items()):
        excluded = {"tests", "tools", ".git", ".github", "__pycache__", "build"}
        if (any(p.lower() in excluded for p in path.relative_to(root).parts)
                or path.suffix.lower() in (".py", ".pyc", ".zip")):
            raise ValueError(f"Development file: {name}")
        yield f"{root.name}/{name}", path


def verify(root, archive):
    expected = dict(shipping(root))
    with ZipFile(archive) as z:
        for info in z.infolist():
            name = info.filename
            path = expected.pop(name, None)
            if (not path or (info.external_attr >> 28)==10 or info.file_size!=path.stat().st_size
                    or z.read(info)!=path.read_bytes()):
                raise ValueError(f"Unexpected or changed archive entry: {name}")
    if expected:
        raise ValueError(f"Missing entries: {sorted(expected)}")


def package(root, archive):
    contents = list(shipping(root))
    with ZipFile(archive, "x", ZIP_DEFLATED) as z:
        for name,path in contents:
            z.write(path,name)
    verify(root,archive)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("addon",type=Path)
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--verify",type=Path)
    action.add_argument("--package",type=Path)
    action.add_argument("--startup",action="store_true",help="show actual startup order for policy evaluation")
    args=parser.parse_args()
    if args.package:
        package(args.addon,args.package)
    elif args.verify:
        verify(args.addon,args.verify)
    print(json.dumps(startup_evidence(args.addon) if args.startup else inventory(args.addon),indent=2))
