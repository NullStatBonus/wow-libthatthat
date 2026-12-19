"""Replay the same compiled plans, bridge and old saved runs in two CheckThat checkouts."""
from pathlib import Path
from subprocess import run
from sys import argv
from tempfile import TemporaryDirectory

prior, current, ddt = (Path(p).resolve(strict=True) for p in argv[1:])
root = Path(__file__).resolve().parent
for folder, version in ((prior, "1.4.0"), (current, "1.5.0")):
    if "## Version: " + version not in (folder / "CheckThat/CheckThat_Vanilla.toc").read_text().splitlines():
        raise SystemExit(f"Expected CheckThat {version} in {folder}")
with TemporaryDirectory() as folder:
    for toc in ("11509", "16001"):
        for toolkit in (prior, current):
            cases = ["resume", "fresh", "missing"]
            if toolkit == prior:
                cases.insert(0, "save")
            for mode in cases:
                run(["luajit", root / "replay.lua", root, mode, toc, Path(folder) / "wayfarer.json"],
                    cwd=toolkit, check=True)
            if toolkit == current:
                run(["luajit", root / "replay.lua", root, "revised", toc], cwd=toolkit, check=True)
            if toc == "16001":
                for mode in cases + ["contradicted"]:
                    run(["luajit", root / "replay.lua", root, "ddt-" + mode, toc, Path(folder) / "ddt.json",
                         ddt / "DontDoThat/CheckThat.lua", ddt / "DontDoThat/UI/Demo.lua"], cwd=toolkit, check=True)
