"""Run the exact guide snippets inside a disposable Ace3 starter on both clients."""
import os
from pathlib import Path
import re
from shutil import copyfile, copytree
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory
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
    old = 'profiles=LibStub("AceDBOptions-3.0"):GetOptionsTable(db),'
    assert source.count(old) == source.count("local options=") == 1
    source = source.replace("local options=", profiles + "\nlocal options=").replace(old, "profiles=profiles,")
    main.write_text("\n".join((source, supplies, days, report, scan, "")))
    copyfile(HERE / "test_tasks.lua", tests / "test_tasks.lua")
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
