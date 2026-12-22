"""Run the exact guide snippets inside a generated native starter on both clients."""
import os
from pathlib import Path
import re
from shutil import copyfile, copytree
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory
from textwrap import indent
from time import monotonic
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
skill = ROOT / "skills/ltt-addon-quickstart"
pin = check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
ct = os.environ.get("CT", "ct")


def check(*args):
    run(args, check=True, cwd=ROOT)


with TemporaryDirectory() as temp:
    start = monotonic()
    project = Path(temp) / "TrailKitProject"
    addon, tests = project / "TrailKit", project / "tests"
    archive = project / "TrailKit.zip"
    check(sys.executable, ROOT / "tools/starter.py", "TrailKit", project,
          "--revision", pin, "--ace", Path(sys.argv[1]).resolve())
    verify = (sys.executable, ROOT / "tools/inventory.py", addon)
    check(*verify, "--verify", archive)
    for client in ("Vanilla", "Camelot"):
        assert (addon / f"TrailKit_{client}.toc").is_file()
    command = (ct, "test", addon, "--tests", tests, "--client", "both", "--strict", "--ui-source")
    check(*command)
    print(f"Starter verified on both clients in {monotonic()-start:.1f}s, {archive.stat().st_size} bytes", flush=True)

    installed = copytree(skill, project / ".agents/skills" / skill.name)
    guide = (installed / "references/player-tasks.md").read_text()
    supplies, days, report, profiles, scan = re.findall(r"```lua\n(.*?)\n```", guide, re.S)
    main = addon / "Main.lua"
    source = main.read_text()
    assert indent(profiles, " " * 12) in source
    recipes = re.findall(r"```lua\n(.*?)\n```", (installed / "references/recipes.md").read_text(), re.S)
    assert len(recipes) == 5
    main.write_text("\n".join((source, supplies, days, report, scan, *recipes, "")))
    for test in ("test_tasks.lua", "test_recipes.lua"):
        copyfile(HERE / test, tests / test)
    check(*command)
    review = project / "review.zip"
    check(*verify, "--package", review)
    check(*verify, "--verify", review)
    with ZipFile(review) as bundle:
        for member in bundle.namelist():
            assert member.startswith("TrailKit/")
            assert not any(p in member.split("/") for p in ("skills", "tests", "tools", ".agents"))
            assert not member.endswith(("review.html", "SKILL.md", ".py"))
    print(f"Examples verified in {monotonic()-start:.1f}s total, {review.stat().st_size} bytes")

# Exercise the existing-addon walkthrough independently, with no Ace modules.
with TemporaryDirectory() as temp:
    host = Path(temp) / "SettingsExample"
    tests = Path(temp) / "tests"
    tests.mkdir()
    check(sys.executable, ROOT / "tools/embed.py", host, "--revision", pin)
    guide = (ROOT / "docs/INTEGRATION.md").read_text()
    manifest = re.search(r"```text\n(.*?)\n```", guide, re.S)[1]
    settings = re.search(r"```lua\n(.*?)\n```", (ROOT / "README.md").read_text(), re.S)[1]
    for client, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (host / f"SettingsExample_{client}.toc").write_text(
            f"## Interface: {interface}\n## Title: SettingsExample\n{manifest}\nSettings.lua\n")
    (host / "Settings.lua").write_text(
        'local addonName, ns = ...\n'
        'local L = {Home="Home", Title="Settings Example", ShowGreeting="Greeting", MinProfit="Profit"}\n'
        'local store = {current={greet=true, minCopper=125}}\n'
        + settings + "\nns.example = {window=win, store=store}\n")
    copyfile(HERE / "test_settings.lua", tests / "test_settings.lua")
    check(ct, "test", host, "--tests", tests, "--client", "both", "--strict", "--ui-source")
    check(sys.executable, ROOT / "tools/inventory.py", host, "--package", Path(temp) / "SettingsExample.zip")
