"""Local #85 benchmark. Use the pinned offline deps from the provider matrix."""
from argparse import ArgumentParser
from datetime import datetime
from hashlib import sha256
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import run, STDOUT
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT))
from tools import embed, inventory


def prepare(out, kind, starters):
    project = out / kind
    addon = project / "TrailKit"
    preset = {"N": "native", "A": "ace3", "F": "foundry"}.get(kind)
    if preset:
        if starters:
            base = starters / kind
            inventory.verify(base / addon.name, base / "TrailKit.zip")
            copytree(base / addon.name, addon)
            # Test an uncommitted candidate only in disposable copies.
            copyfile(ROOT / embed.LUA, addon / embed.PREFIX / embed.LUA)
        else:
            run([sys.executable, "-B", "tools/starter.py", addon.name, project,
                 "--preset", preset, "--offline"], check=True)
            inventory.verify(addon, project / "TrailKit.zip")
        return addon
    addon.mkdir(parents=True)
    copyfile(ROOT / "vendor/LibStub.lua", addon / "LibStub.lua")
    source = ROOT / ("tests/fixtures/minor14.lua" if kind == "14" else embed.LUA)
    copyfile(source, addon / embed.LUA)
    copyfile(ROOT / "samples/starter/ProfileActions.lua", addon / "ProfileActions.lua")
    entries = ["LibStub.lua", embed.LUA, "ProfileActions.lua"]
    modules = ["CallbackHandler-1.0", "AceDB-3.0", "AceConfig-3.0"]
    if kind != "C":
        modules[2:2] = ["AceConsole-3.0", "AceGUI-3.0", "AceDBOptions-3.0"]
    embed.stage_ace(Path(os.environ["ACE_LIBS"]), addon / "Libs", modules)
    entries.extend(f"Libs/{m}/{m}.xml" for m in modules)
    if kind == "C":
        entries[-1] = "Libs/AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.xml"
    for suffix, version in inventory.CLIENTS.items():
        (addon / f"TrailKit_{suffix}.toc").write_text("\n".join(
            [f"## Interface: {version}", "## SavedVariables: TrailKitDB", *entries, ""]))
    return addon


def measure(kind, addon):
    project = addon.parent
    tests = project / "bench"
    tests.mkdir()
    probe = (HERE / "probe.lua").read_text().replace("__KIND__", kind)
    (tests / "test_latency.lua").write_text(probe.replace("__DIR__", str(project).replace("'", "\\'")))
    log = project / "simulation.log"
    with log.open("w") as stream:
        result = run([os.environ.get("CT", "ct"), "test", addon, "--tests", tests,
                      "--client", "both", "--strict", "--ui-source"], stdout=stream, stderr=STDOUT)
    if result.returncode:
        raise SystemExit(log.read_text()[:2000])
    for line in log.read_text().splitlines():
        if " passed, " in line and ("era:" in line or "forever:" in line):
            print(line.strip())
    for client in ("era", "forever"):
        print((project / f"{client}.txt").read_text(), end="", flush=True)


if __name__ == "__main__":
    os.chdir(ROOT)
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--starters", type=Path, help="output directory of the cached starter benchmark")
    kinds = ["N", "A", "F", "C", "stock", "14", "legacy"]
    parser.add_argument("--only", nargs="+", choices=kinds, default=kinds)
    args = parser.parse_args()
    digest = sha256(Path(embed.LUA).read_bytes()).hexdigest()
    out = ROOT / "build/foundation/settings-cost" / (digest[:8] + datetime.now().strftime("-%Y%m%d-%H%M%S"))
    out.mkdir(parents=True)
    print(out, digest, flush=True)
    cases = [(kind, prepare(out, kind, args.starters)) for kind in args.only]
    if sha256(Path(embed.LUA).read_bytes()).hexdigest() != digest:
        raise SystemExit("Runtime changed during setup. Repeat on one stable candidate.")
    for kind, addon in cases:
        measure(kind, addon)
