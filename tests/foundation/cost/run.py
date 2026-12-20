"""Record per-client timings outside CI. Run from LTT root with pinned dependencies cached."""
from datetime import datetime
import json
import os
from pathlib import Path
from statistics import median
from subprocess import check_output, run, STDOUT
import sys
from time import monotonic
from zipfile import ZipFile, ZIP_DEFLATED
import zlib


def compressed(data):
    stream = zlib.compressobj(wbits=-15)
    return len(stream.compress(data) + stream.flush())


baseline = Path("tests/fixtures/minor16.lua").read_bytes()
runtime = Path("LibThatThat-1.0.lua").read_bytes()

pin = check_output(["git", "rev-parse", "HEAD"], text=True).strip()
out = Path("build/foundation/cost").resolve() / (pin[:7] + datetime.now().strftime("-%Y%m%d-%H%M%S"))
out.mkdir(parents=True)
probe = Path(__file__).with_name("probe.lua").read_text()
print(out, flush=True)
growth = len(runtime) / len(baseline) - 1
print(f"LTT {len(runtime)} bytes, {growth:+.1%} vs 16", "review" if growth >= .10 else "")
for kind, options in {"N": [], "A": ["--preset", "ace3"], "F": ["--preset", "foundry"],
                      "tracker": ["--tracker"]}.items():
    project = out / kind
    addon = project / "TrailKit"
    zipfile = project / "TrailKit.zip"
    start = monotonic()
    run([sys.executable, "-B", "tools/starter.py", "TrailKit", project, "--revision", pin,
         "--offline", *options], check=True)
    inventory = [sys.executable, "-B", "tools/inventory.py", addon]
    check_output([*inventory, "--verify", zipfile])
    elapsed = monotonic() - start
    scripts = json.loads(check_output([*inventory, "--startup"]))["scripts"]["Vanilla"]
    print(kind, sum(s.startswith("Libs/") for s in scripts), "library scripts,",
          sum(p.stat().st_size for p in addon.rglob("*") if p.is_file()), "installed bytes,",
          zipfile.stat().st_size, f"ZIP bytes, {elapsed:.3f}s to generate and verify", flush=True)
    # Isolate runtime growth. Do not create an installable ZIP with mismatched versions.
    with ZipFile(zipfile) as archive:
        entry, = (e for e in archive.infolist() if e.filename.endswith("/LibThatThat-1.0.lua"))
        if (entry.compress_type != ZIP_DEFLATED or archive.read(entry) != runtime
                or entry.compress_size != compressed(runtime)):
            raise SystemExit("Runtime or compression changed during the comparison")
        fixed = zipfile.stat().st_size - entry.compress_size + compressed(baseline)
        delta = zipfile.stat().st_size / fixed - 1
        print(f"{kind} same dependencies, {fixed} ZIP bytes with 16, {delta:+.1%}",
              "review" if delta >= .05 else "")
    tests = project / "bench"
    tests.mkdir()
    (tests / "test_latency.lua").write_text(probe.replace("__DIR__", str(project).replace("'", "\\'"))
                                           .replace("__KIND__", kind))
    log = project / "simulation.log"
    with log.open("w") as stream:
        run([os.environ.get("CT", "ct"), "test", addon, "--tests", tests, "--client", "both",
             "--strict", "--ui-source"], stdout=stream, stderr=STDOUT, check=True)
    if log.read_text().count(": HIGH") != 2:
        raise SystemExit(f"Check confidence in {log}")
    for client in ("era", "forever"):
        samples = [list(map(int, s.split(",")[1:])) for s in
                   (project / f"bench-{client}.txt").read_text().splitlines()]
        assert len(samples) == 5
        _, start_us, cold, idle, before, *_ = samples[0]
        after = samples[-1][5]
        refresh, reopen = [median(s[i] for s in samples) for i in (7, 9)]
        print(f"| {client} · {kind} | {start_us/1000:,.0f} | {cold/1000:.3f} | {idle/1000:.1f} "
              f"| {refresh:,} | {reopen:,} | {before:,} → {after:,} |", flush=True)
