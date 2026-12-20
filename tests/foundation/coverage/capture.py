#!/usr/bin/env python3
"""Optional CT wrapper. Keep qualification reports outside the source tree."""
from datetime import date
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import which
from subprocess import check_output, run
import sys

args = sys.argv[1:]
ct = Path(which(os.environ["CT_REAL"])).resolve()
suite = args[args.index("--tests") + 1] if "--tests" in args else ""
if suite not in {"tests/ace", "tests/ct", "tests/release"}:
    os.execv(ct, [str(ct), *args])

host = Path(args[1])
runtime, = host.rglob("LibThatThat-1.0.lua")
source = Path(runtime.name)
pin = check_output(["git", "rev-parse", "HEAD"], text=True).strip()
folder = Path("build/foundation/q0") / pin
folder.mkdir(parents=True, exist_ok=True)
name = host.name
if suite == "tests/release" and "--ui-source" in args:
    name += "-Ace"
archive = folder / (name + ".json")
archive.unlink(missing_ok=True)
if runtime.read_bytes() != source.read_bytes():
    raise SystemExit(f"{name} runtime differs from the candidate")

if "-o" in args:
    report = Path(args[args.index("-o") + 1])
else:
    report = host.parent / (name + ".report.json")
    args += ["--confidence", "--format", "json", "-o", str(report)]
proc = run([ct, *args], capture_output=True)
sys.stdout.buffer.write(proc.stdout)
sys.stderr.buffer.write(proc.stderr)
if proc.returncode or not report.is_file():
    failed = folder / (name + ".failed.log")
    failed.write_bytes(proc.stdout + proc.stderr)
    if report.is_file():
        failed = failed.with_suffix(".json")
        failed.write_bytes(report.read_bytes())
        try:
            result = json.loads(failed.read_text())
            for case in result.get("tests", []):
                if not case.get("ok"):
                    print(case, file=sys.stderr)
            for key in ("strictFailures", "skipped", "warnings"):
                if result.get(key):
                    print(key, result[key], file=sys.stderr)
        except ValueError:
            print("Invalid CT JSON", file=sys.stderr)
    print(f"{name} failed, see {failed}", file=sys.stderr)
    sys.exit(proc.returncode or 1)
result = json.loads(report.read_text())
archive.write_text(json.dumps({
    "candidate": pin, "runtime": sha256(runtime.read_bytes()).hexdigest(),
    "harness": "CheckThat " + (ct.parents[1] / "VERSION").read_text().strip(),
    "locale": {key: json.loads((ct.parent / "clients" / (key + ".json")).read_text())["locale"]
               for key in result["clients"]},
    "date": date.today().isoformat(), "suite": suite, "report": result,
}, ensure_ascii=False))
print(f"{archive} · {result['passed']} passed")
