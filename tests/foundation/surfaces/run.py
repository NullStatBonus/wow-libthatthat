"""Run the six frozen B2 surface observations outside the live candidate suites."""
import json
import os
from hashlib import sha256
from pathlib import Path
from shutil import copytree
from subprocess import check_output, run
from tempfile import TemporaryDirectory

PIN = "617f688f80f56a14695883863dc699a361852948"
ACE = "ac3d1225037e0dc74e025a72342c0f7824aae147"
OUTPUT = Path("build/foundation/surfaces")
OUTPUT.mkdir(parents=True, exist_ok=True)
libs = Path(os.environ["ACE_LIBS"])
if (libs / "VERSIONS.txt").read_text().strip() != "Commit: " + ACE:
    raise SystemExit(f"Use Ace3 {ACE} for the frozen baseline")
modules = ("CallbackHandler-1.0", "AceDB-3.0", "AceConsole-3.0", "AceGUI-3.0",
           "AceConfig-3.0", "AceDBOptions-3.0")
with TemporaryDirectory(dir=OUTPUT) as tmp:
    folder = Path(tmp) / "SurfaceCheck"
    folder.mkdir()
    files = []
    for source in ("vendor/LibStub.lua", "LibThatThat-1.0.lua"):
        data = check_output(["git", "show", f"{PIN}:{source}"])
        target = folder / Path(source).name
        target.write_bytes(data)
        files.append(target.name)
        print(target.name, sha256(data).hexdigest())
    for module in modules:
        copytree(libs / module, folder / module)
        files.append(f"{module}\\{module}.xml")
    for flavor, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (folder / f"SurfaceCheck_{flavor}.toc").write_text(
            f"## Interface: {interface}\n## Title: SurfaceCheck\n" + "\n".join(files) + "\n")
    report = OUTPUT / "report.json"
    run([os.environ.get("CT", "ct"), "test", folder, "--tests", Path(__file__).parent,
         "--client", "both", "--strict", "--ui-source", "--confidence",
         "--format", "json", "-o", report], check=True)
    results = json.loads(report.read_text())
    if not results["ok"] or results["strictFailures"] or results["skipped"]:
        raise SystemExit(f"Review failures in {report}")
    for client in ("era", "forever"):
        outcome = results["confidence"][client]
        print(client, results["builds"][client], outcome)
        if outcome["passed"] != 6 or outcome["failed"]:
            raise SystemExit("Missing baseline probe")
