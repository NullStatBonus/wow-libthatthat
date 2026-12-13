"""Stage verified embeds in a new directory. Never edit an existing addon."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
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
ACE = re.compile(rb'(?m)^\s*local\s+\w*MAJOR\s*,\s*\w*MINOR\s*=\s*["\x27](Ace\w+-3\.0)["\x27]\s*,\s*(\d+)\s*(?:--[^\n]*)?$')


def metadata(files, revision, ace):
    pins = {MAJOR: (4, files[PREFIX + LUA], revision)}
    if ace:
        if not ace.is_dir():
            raise ValueError("Expected a directory of embedded Ace3 modules")
        for path in sorted(ace.rglob("Ace*-3.0.lua")):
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
    return ("\n".join(lines) + "\n}\n").encode()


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
    if b'NewLibrary("LibThatThat-1.0", 4)' not in files[PREFIX + LUA]:
        raise ValueError("Check embedded minor")
    files[VERSIONS] = metadata(files, revision, ace)
    return files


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
