"""M1 provider matrix. Only synthetic projects, frozen fixtures and pinned test dependencies."""
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile
from subprocess import run
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT))
from tools import embed, inventory

HOST = "TrailKit"
RUNTIME = embed.PREFIX + embed.LUA
FROZEN = ROOT / "tests/fixtures/minor16.lua"
ORDERS = {
    "candidate": [HOST], "older-first": ["Earlier", HOST],
    "newer-first": [HOST, "Earlier"], "equal": ["Equal", HOST],
    "older-only": ["Earlier", HOST],
}
WITNESS = """
local name,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
LTTProviderTrace=rawget(_G,"LTTProviderTrace") or {}
table.insert(LTTProviderTrace,{name=name,ns=ns,minor=minor,factory=lib.NewSettingsWindow})
"""


def manifests(folder, entries):
    folder.mkdir(exist_ok=True)
    for client, interface in inventory.CLIENTS.items():
        (folder / f"{folder.name}_{client}.toc").write_text(
            "\n".join([f"## Interface: {interface}", *entries, ""]))


def prepare(root, kind):
    project = root / kind
    addon = project / HOST
    preset = {"N": "native", "A": "ace3", "F": "foundry"}.get(kind)
    if preset:
        run([sys.executable, "-B", "tools/starter.py", HOST, project, "--preset", preset,
             "--events", "--offline", "--cache", os.environ["LTT_CACHE"]], check=True)
    else:
        embed.stage(addon, embed.bundle())
        entries = list(embed.SCRIPTS)
        if kind in ("C", "D"):
            libs = addon / "Libs"
            modules = ["CallbackHandler-1.0", "AceConfig-3.0"]
            if kind == "D":
                # Unmodified starter feature and locale files at 617f688 (minor 16).
                modules[1:1] = ["AceAddon-3.0", "AceDB-3.0", "AceConsole-3.0", "AceGUI-3.0"]
            embed.stage_ace(Path(os.environ["ACE_LIBS"]), libs, modules)
            entries += [f"Libs/{m}/{m}.xml" for m in modules]
            if kind == "C":
                entries[-1] = "Libs/AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.xml"
            else:
                entries.append(f"## SavedVariables: {HOST}DB")
                for name in ("Locales.lua", "Main.lua"):
                    copyfile(HERE / "frozen" / name, addon / name)
                    entries.append(name)
        manifests(addon, entries)
        if kind in ("C", "D"):
            (addon / embed.VERSIONS).write_bytes(embed.bundle(libs)[embed.VERSIONS])
        inventory.package(addon, project / f"{HOST}.zip")
    archive = project / f"{HOST}.zip"
    inventory.verify(addon, archive)
    return archive


def observe(folder, omit=False):
    # Observe only disposable installations after package verification. In the
    # old-only negative test the host requests 17 while only 16 is available.
    (folder / "Witness.lua").write_text(WITNESS)
    for toc in folder.glob("*.toc"):
        lines = toc.read_text().splitlines()
        if omit:
            lines.remove(RUNTIME)
        toc.write_text("\n".join([*lines, "Witness.lua", ""]))


def run_pair(base, archive, kind, scenario, order):
    with TemporaryDirectory(dir=base) as tmp:
        root = Path(tmp)
        with ZipFile(archive) as bundle:
            bundle.extractall(root)
        observe(root / HOST, scenario == "older-only")
        for owner in order:
            if owner == HOST:
                continue
            peer = root / owner
            peer.mkdir()
            copyfile(ROOT / "vendor/LibStub.lua", peer / "LibStub.lua")
            copyfile(FROZEN if owner == "Earlier" else root / HOST / RUNTIME, peer / "Library.lua")
            manifests(peer, ["LibStub.lua", "Library.lua"])
            observe(peer)
        driver = root / "Probe"
        manifests(driver, ["## Dependencies: " + ", ".join(order), "Probe.lua", "ImportCheck.lua"])
        copyfile(ROOT / "samples/ImportCheck.lua", driver / "ImportCheck.lua")
        names = ",".join(f'"{owner}"' for owner in order)
        old = str(scenario == "older-only").lower()
        (driver / "Probe.lua").write_text(
            f'local _,ns=...\nns.kind="{kind}"\nns.order={{{names}}}\nns.old={old}\n')
        report = root / "report.json"
        result = run([os.environ.get("CT", "ct"), "test", driver, "--tests", HERE,
                      "--client", "both", "--strict", "--ui-source",
                      "--format", "json", "-o", report])
        if not report.exists():
            raise SystemExit(f"{kind} {scenario}: no CheckThat report")
        data = json.loads(report.read_text())
        if result.returncode or not data["ok"] or not data["strict"] or data["strictFailures"] or data["skipped"]:
            raise SystemExit(f"{kind} {scenario} failed: {report.read_text()}")
        for client in ("era", "forever"):
            stats = data["confidence"][client]
            if stats["passed"] != 1 or stats["failed"]:
                raise SystemExit(f"{kind} {scenario} {client}: {stats}")
            print(f"{kind} {scenario} {client} {data['builds'][client]} passed", flush=True)


if __name__ == "__main__":
    os.chdir(ROOT)
    if sha256(FROZEN.read_bytes()).hexdigest() != "d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43":
        raise SystemExit("Frozen minor 16 has changed")
    (ROOT / "build").mkdir(exist_ok=True)
    with TemporaryDirectory(dir=ROOT / "build") as tmp:
        base = Path(tmp)
        for kind in "NAFHCD":
            archive = prepare(base, kind)
            for scenario, order in ORDERS.items():
                run_pair(base, archive, kind, scenario, order)
