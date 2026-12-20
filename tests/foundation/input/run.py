"""Probe keyboard safety in a candidate or reproduce the frozen v16 failures."""
from argparse import ArgumentParser
import json
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import check_output, run
from tempfile import TemporaryDirectory

parser = ArgumentParser(description=__doc__)
parser.add_argument("--candidate", action="store_true", help="test the working tree")
candidate = parser.parse_args().candidate
tests = Path(__file__).resolve().parent
base = tests.parents[2]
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
        if candidate:
            copyfile(base / script, addon / dest)
        else:
            (addon / dest).write_bytes(check_output(
                ["git", "show", f"{pin}:{script}"], cwd=base))
    entries = list(scripts)
    for module in ("CallbackHandler-1.0", "AceConsole-3.0", "AceGUI-3.0", "AceConfig-3.0"):
        copytree(ace / module, addon / "Libs" / module)
        entries.append(f"Libs/{module}/{module}.xml")
    for client, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (addon / f"InputBaseline_{client}.toc").write_text(
            f"## Interface: {interface}\n## Title: InputBaseline\n" + "\n".join(entries) + "\n")
    if not candidate:
        frozen = Path(temp) / "baseline"
        frozen.mkdir()
        copyfile(tests / "test_input.lua", frozen / "test_input.lua")
        tests = frozen
    report = Path(temp) / ("candidate.json" if candidate else "report.json")
    result = run([os.environ.get("CT", "ct"), "test", str(addon), "--tests",
                  str(tests), "--client", "both", "--strict",
                  "--ui-source", "--confidence", "--format", "json", "-o", str(report)], cwd=base)
    if report.is_file():
        results = json.loads(report.read_text())
        report.replace(out / report.name)
        print(f"Input probes at {'working tree' if candidate else pin}. See {out / report.name}")
        for test in results['tests']:
            print(test['client'], test['name'], "PASS" if test['ok'] else test['detail'])
    else:
        raise SystemExit("Missing CT report")
    if result.returncode:
        raise SystemExit(result.returncode)
    if results["skipped"] or results["strictFailures"] or not results["ok"]:
        raise SystemExit("Incomplete input probe")
    for client in ("era", "forever"):
        stats = results["confidence"][client]
        if stats["level"] != "HIGH" or not stats["passed"]:
            raise SystemExit(f"Incomplete {client} evidence: {stats}")
