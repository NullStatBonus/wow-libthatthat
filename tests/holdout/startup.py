"""Probe effective load order, including XML, on disposable generated addons."""
from json import loads
import os
from pathlib import Path
from subprocess import run, check_output
import sys
from tempfile import TemporaryDirectory

cache = os.environ.get("LTT_CACHE", "build/starter-cache")


def check(addon, valid):
    evidence = check_output([sys.executable, "-B", "tools/inventory.py", addon, "--startup"])
    proc = run(["conftest", "test", "--policy", "policy", "--namespace", "startup",
                "--parser", "json", "--output", "json", "-"], input=evidence, capture_output=True)
    if proc.returncode not in (0, 1) or proc.stderr:
        raise SystemExit(proc.stderr or proc.stdout)
    result, = loads(proc.stdout)
    if (not result.get("failures")) != valid or (valid and not result["successes"]):
        raise SystemExit(f"Expected valid={valid} for {addon}: {proc.stdout}")


with TemporaryDirectory() as tmp:
    for mode in ("native", "tracker", "ace3", "foundry"):
        for events in ([False] if mode == "tracker" else [False, True]):
            project = Path(tmp) / (mode + str(events))
            options = ["--tracker"] if mode == "tracker" else ["--preset", mode]
            if events:
                options.append("--events")
            run([sys.executable, "-B", "tools/starter.py", "Probe", project,
                 "--offline", "--cache", cache, *options], check=True)
            addon = project / "Probe"
            check(addon, True)
            toc = addon / "Probe_Camelot.toc"
            source = toc.read_text()
            toc.write_text(source.replace("Main.lua\nLoader.lua", "Loader.lua\nMain.lua"))
            check(addon, False)
            for toc in addon.glob("*.toc"):
                toc.write_text(toc.read_text().replace("Loader.lua\nMain.lua", "Main.lua\nLoader.lua")
                               .replace("Locales.lua", "Libs/AceGUI-3.0/AceGUI-3.0.lua\nLocales.lua"))
            gui = addon / "Libs/AceGUI-3.0/AceGUI-3.0.lua"
            gui.parent.mkdir()
            gui.touch()
            check(addon, False)
print("Rego accepted seven generated setups and rejected fourteen altered manifests")
