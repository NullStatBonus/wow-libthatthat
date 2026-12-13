"""Use fresh verified installs. CheckThat is a developer tool only."""
import json
import os
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

from packages import build, clients, hosts, verify


def check(folder):
    for client in clients:
        verify(folder, client)
    report = folder.parent / (folder.name + ".json")
    proc = run([os.environ.get("CT", "ct"), "test", str(folder), "--tests", "tests/ct",
         "--client", "both", "--strict", "--confidence-min", "HIGH", "--confidence",
         "--format", "json", "-o", str(report)], check=False)
    if not report.exists():
        raise SystemExit(f"{folder.name}: CheckThat did not produce a report")
    result = json.loads(report.read_text())
    if proc.returncode or not result["ok"] or not result["strict"] or result["strictFailures"] or result["skipped"]:
        raise SystemExit(f"{folder.name}: {report.read_text()}")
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
