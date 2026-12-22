"""Use fresh verified installs. CheckThat is a developer tool only."""
import argparse
import json
import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

from packages import build, clients, hosts, verify


parser = argparse.ArgumentParser()
parser.add_argument("--focus", action="store_true")
args = parser.parse_args()


def check(folder):
    for client in clients:
        verify(folder, client)
    if args.focus:
        selector = os.environ["FOCUS"].strip()
        if not selector:
            raise SystemExit("Missing test name")
        run([os.environ.get("CT", "ct"), "test", str(folder), "--tests", "tests/ct",
             "--client", "both", "--confidence", "--name", selector], check=True)
        return
    report = folder.parent / (folder.name + ".json")
    proc = run([os.environ.get("CT", "ct"), "test", str(folder), "--tests", "tests/ct",
         "--client", "both", "--strict", "--confidence-min", "HIGH", "--confidence",
         "--format", "json", "-o", str(report)], check=False)
    if not report.exists():
        raise SystemExit(f"{folder.name}: CheckThat did not produce a report")
    result = json.loads(report.read_text())
    if proc.returncode or not result["ok"] or not result["strict"] or result["strictFailures"] or result["skipped"]:
        raise SystemExit(f"{folder.name}: {report.read_text()}")
    # Only the strict run supplies evidence. A skipped suite must not disappear
    # behind successful, unrelated widgets in the overall pass count.
    layout = {client: [] for client in ("era", "forever")}
    for case in result["tests"]:
        if case["name"].startswith("layout/") and case["ok"] is True:
            layout[case["client"]].append(case["name"].split()[0][7:])
    gate = run(["conftest", "test", "--policy", "policy", "--namespace", "layout",
                "--parser", "json", "--output", "json", "-"],
               input=json.dumps(layout), text=True, capture_output=True)
    if gate.returncode or gate.stderr or not json.loads(gate.stdout)[0]["successes"]:
        raise SystemExit(f"{folder.name} layout coverage: {layout} {gate.stderr or gate.stdout}")
    for name, flavor in (("era", "Vanilla"), ("forever", "Camelot")):
        stats = result["confidence"][name]
        if (stats["level"] != "HIGH" or stats["passed"] < 4 or stats["failed"]
                or stats["interactions"] < 4 or result["nilReads"][name]["interface"] != clients[flavor]):
            raise SystemExit(f"Incomplete {folder.name} {name} verification: {stats}")
        print(f"{folder.name} {name} {result['builds'][name]}: {stats['passed']} passed, "
              f"{stats['interactions']} interactions, HIGH")


with TemporaryDirectory(dir=".") as tmp:
    root = Path(tmp)
    build(root)
    for host in hosts:
        check(root / host)
