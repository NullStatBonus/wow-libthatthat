"""Stage verified embeds in a new directory. Never edit an existing addon."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
from shutil import copyfile, copytree
from subprocess import check_output
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
MAJOR = "LibThatThat-1.0"
LUA = MAJOR + ".lua"
PREFIX = "Libs/" + MAJOR + "/"
SOURCES = {"Libs/LibStub/LibStub.lua": "vendor/LibStub.lua", PREFIX + LUA: LUA,
           PREFIX + "LICENSE": "LICENSE"}
VERSIONS = PREFIX + "Versions.lua"
SCRIPTS = ["Libs/LibStub/LibStub.lua", PREFIX + LUA, VERSIONS]
# Read the Ace3 major/minor declarations without executing third-party code.
ACE = re.compile(rb'(?m)^\s*local\s+\w*MAJOR\s*,\s*\w*MINOR\s*=\s*["\x27](Ace\w+-3\.0|CallbackHandler-1\.0)["\x27]\s*,\s*(\d+)\s*(?:--[^\n]*)?$')


def metadata(files, revision, ace):
    pins = {MAJOR: (22, files[PREFIX + LUA], revision)}
    if ace:
        if not ace.is_dir():
            raise ValueError("Expected a directory of embedded Ace3 modules")
        if ace.name == "Libs" and any(ace.parent.glob("*.toc")):
            if __package__:
                from .inventory import modules
            else:
                from inventory import modules
            # An addon that grew from the starter has its own files and an older LTT.
            for name, info in modules(ace.parent, starter=False).items():
                if name != MAJOR:
                    pins[name] = info
        else:
            candidates = [*ace.rglob("Ace*-3.0.lua"), *ace.rglob("CallbackHandler-1.0.lua")]
            for path in sorted(candidates):
                raw = path.read_bytes()
                match = ACE.search(raw)
                if not match or match[1].decode() != path.stem or path.stem in pins:
                    raise ValueError(f"Unknown or duplicate Ace declaration in {path}")
                pins[path.stem] = (int(match[2]), raw, None)
        if len(pins) == 1:
            raise ValueError("No Ace3 modules found")
    lines = ["local _, ns = ...", "ns.LibThatThatPins = {"]
    for name, (minor, data, sha) in pins.items():
        source = f', revision="{sha}"' if sha else ""
        lines.append(f'    {{major="{name}", minor={minor}, sha256="{sha256(data).hexdigest()}"{source}}},')
    lines.append("""}
-- Look up the current provider at use time, including after a LibStub upgrade.
function ns.LTTProvider(minimum, ...)
    local stub = _G.LibStub
    if type(stub) ~= "table" then return nil, "missing" end
    local ok, lib, minor = pcall(stub.GetLibrary, stub, "LibThatThat-1.0", true)
    if not ok or type(lib) ~= "table" or type(minor) ~= "number" then return nil, "missing" end
    if minor < minimum then return nil, "older" end
    for i = 1, select("#", ...) do
        local method = select(i, ...)
        if type(lib[method]) ~= "function" then return nil, method end
    end
    return lib, minor
end
""")
    return "\n".join(lines).encode()


def bundle(ace=None, revision=None):
    if revision is not None:
        head = check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
        if revision != head:
            raise ValueError("Checkout differs from requested full revision")
    pins = dict(line.split()[::-1] for line in (ROOT / "SHA256SUMS").read_text().splitlines())
    files = {}
    for name, source in SOURCES.items():
        path = ROOT / source
        data = path.read_bytes()
        if path.is_symlink() or sha256(data).hexdigest() != pins[source]:
            raise ValueError(f"Pin mismatch: {source}")
        if revision and check_output(["git", "show", "HEAD:" + source], cwd=ROOT) != data:
            raise ValueError(f"Uncommitted changes: {source}")
        files[name] = data
    if b'NewLibrary("LibThatThat-1.0", 22)' not in files[PREFIX + LUA]:
        raise ValueError("Check embedded minor")
    files[VERSIONS] = metadata(files, revision, ace)
    return files


def stage_ace(ace, libs, modules):
    """Copy only the requested modules and their upstream provenance."""
    commit = re.search(r"Commit:\s+([0-9a-f]{40})\b", (ace / "VERSIONS.txt").read_text())
    if not commit:
        raise ValueError("Expected pinned Ace3 provenance in VERSIONS.txt")
    for module in modules:
        copytree(ace / module, libs / module, symlinks=True)
    copyfile(ace / "LICENSE-Ace3.txt", libs / "LICENSE-Ace3.txt")
    (libs / "VERSIONS.txt").write_text("Ace3\nCommit: " + commit[1] + "\n")


def stage(dest, files):
    if dest.exists() or dest.is_symlink():
        raise FileExistsError(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as tmp:
        folder = Path(tmp) / "stage"
        for name, data in files.items():
            path = folder / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        folder.rename(dest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--ace", type=Path, help="directory of the Ace modules the host loads")
    parser.add_argument("--revision", required=True, help="expected full Git commit of the checkout")
    args = parser.parse_args()
    try:
        stage(args.output, bundle(args.ace, args.revision))
    except (ValueError, OSError) as exc:
        parser.error(str(exc))
