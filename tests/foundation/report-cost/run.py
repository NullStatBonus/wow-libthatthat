"""Benchmark the report sample and unpaged list on both pinned clients, outside CI."""
from datetime import datetime
from hashlib import sha256
import os
from pathlib import Path
from shutil import copyfile
from subprocess import run, STDOUT
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT))
from tools.inventory import CLIENTS


def main():
    out = ROOT / "build/foundation/report-cost" / datetime.now().strftime("%Y%m%d-%H%M%S")
    addon, tests = out / "ReportCost", out / "tests"
    addon.mkdir(parents=True)
    tests.mkdir()
    print(out, flush=True)
    files = ["vendor/LibStub.lua", "LibThatThat-1.0.lua", "samples/FinanceCheck.lua", "samples/ReportCheck.lua"]
    names = []
    for source in files:
        name = Path(source).name
        copyfile(ROOT / source, addon / name)
        print(name, sha256((addon / name).read_bytes()).hexdigest(), flush=True)
        names.append(name)
    for suffix, version in CLIENTS.items():
        (addon / f"ReportCost_{suffix}.toc").write_text("\n".join([f"## Interface: {version}", *names, ""]))
    probe = (HERE / "probe.lua").read_text()
    (tests / "test_report_cost.lua").write_text(probe.replace("__DIR__", str(out).replace("'", "\\'")))
    log = out / "simulation.log"
    with log.open("w") as stream:
        result = run([os.environ.get("CT", "ct"), "test", addon, "--tests", tests,
                      "--client", "both", "-j", "1", "--strict", "--ui-source"], stdout=stream, stderr=STDOUT)
    if result.returncode:
        raise SystemExit(log.read_text()[:2000])
    for line in log.read_text().splitlines():
        if " passed, " in line and ("era:" in line or "forever:" in line):
            print(line.strip())
    print("| Client | Operation | Median µs | p95 µs | Pooled buttons |")
    for client in ("era", "forever"):
        print((out / f"{client}.txt").read_text(), end="")


if __name__ == "__main__":
    main()
