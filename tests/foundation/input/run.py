"""Run the frozen pre-fix keyboard safety probes. A red result is expected for 16."""
import json
import os
from pathlib import Path
from shutil import copytree
from subprocess import check_output, run
from tempfile import TemporaryDirectory

base = Path(__file__).resolve().parents[3]
pin = "617f688f80f56a14695883863dc699a361852948"
ace = Path(os.environ["ACE_LIBS"])
if (ace / "VERSIONS.txt").read_text().strip() != "Commit: ac3d1225037e0dc74e025a72342c0f7824aae147":
    raise SystemExit("Use the pinned Ace3 source from LTT's verification workflow")
out = base / "build/foundation/input"
out.mkdir(parents=True, exist_ok=True)
with TemporaryDirectory(dir=out) as temp:
    addon = Path(temp) / "InputBaseline"
    addon.mkdir()
    scripts = {"Libs/LibStub/LibStub.lua": "vendor/LibStub.lua",
               "LibThatThat-1.0.lua": "LibThatThat-1.0.lua"}
    for dest, script in scripts.items():
        (addon / dest).parent.mkdir(parents=True, exist_ok=True)
        (addon / dest).write_bytes(check_output(
            ["git", "show", f"{pin}:{script}"], cwd=base))
    entries = list(scripts)
    for module in ("CallbackHandler-1.0", "AceConsole-3.0", "AceGUI-3.0", "AceConfig-3.0"):
        copytree(ace / module, addon / "Libs" / module)
        entries.append(f"Libs/{module}/{module}.xml")
    for client, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (addon / f"InputBaseline_{client}.toc").write_text(
            f"## Interface: {interface}\n## Title: InputBaseline\n" + "\n".join(entries) + "\n")
    report = Path(temp) / "report.json"
    result = run([os.environ.get("CT", "ct"), "test", str(addon), "--tests",
                  str(Path(__file__).parent), "--client", "both", "--strict",
                  "--ui-source", "--confidence", "--format", "json", "-o", str(report)], cwd=base)
    if report.is_file():
        results = json.loads(report.read_text())
        report.replace(out / "report.json")
        print(f"Input probes at {pin}. See {out / 'report.json'}")
        for test in results['tests']:
            print(test['client'], test['name'], "PASS" if test['ok'] else test['detail'])
    else:
        raise SystemExit("Missing CT report")
    raise SystemExit(result.returncode)
