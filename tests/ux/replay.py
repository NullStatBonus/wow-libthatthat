"""Replay the same compiled plans, bridge and old saved runs in two CheckThat checkouts."""
from pathlib import Path
from subprocess import check_output, run
from sys import argv, executable
from tempfile import TemporaryDirectory

prior, current, ddt = (Path(p).resolve(strict=True) for p in argv[1:])
root = Path(__file__).resolve().parent
# The manual workflow installs PyYAML and jsonschema in the current checkout.
python = current / ".venv/bin/python"
if not python.is_file():
    python = executable


def verify_source(toolkit, source, frozen):
    command = [python, toolkit / "tools/ct.py"]
    # Compare decoded content so a different zlib build cannot cause a false
    # failure. The Lua replays below still import the original bytes unchanged.
    with TemporaryDirectory() as tmp:
        rebuilt = Path(tmp) / "source.ct"
        run([*command, "compile", source, "-o", rebuilt], check=True)
        if check_output([*command, "decode", rebuilt]) != check_output([*command, "decode", root / frozen]):
            raise SystemExit(f"Source differs from {frozen}: {source}")


for folder, version in ((prior, "1.4.0"), (current, "1.5.0")):
    if "## Version: " + version not in (folder / "CheckThat/CheckThat_Vanilla.toc").read_text().splitlines():
        raise SystemExit(f"Expected CheckThat {version} in {folder}")
    verify_source(folder, root / "wayfarer.yaml", "wayfarer-1.4.ct")
    verify_source(folder, ddt / "plans/dontdothat.purchases.yaml", "purchases-1.4.ct")
verify_source(current, root / "wayfarer-facts.yaml", "wayfarer-facts-1.5.ct")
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
