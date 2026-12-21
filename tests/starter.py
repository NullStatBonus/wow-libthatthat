"""Verify generated projects, their shared features and real provider boundaries."""
from itertools import permutations
from hashlib import sha256
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory
from time import monotonic
from zipfile import ZipFile

from packages import clients
from tools.embed import SCRIPTS
from tools.inventory import verify
from tools.inventory import FOUNDRY_VERSION
FOUNDRY_ZIP = f"Foundry-1.0-{FOUNDRY_VERSION}.zip"

ace = Path(sys.argv[1]).resolve()
sha = check_output(["git", "rev-parse", "HEAD"], text=True).strip()
ct = os.environ.get("CT", "ct")
cache = Path(os.environ.get("LTT_CACHE", "build/starter-cache")).resolve()
fixtures = Path("tests/starter")
names = {"native": "NativeKit", "ace3": "AceKit", "foundry": "FoundryKit"}


def simulate(folder, tests):
    run([ct, "test", folder, "--tests", tests, "--client", "both", "--strict", "--ui-source"], check=True)


def probe(folder, test, *entries):
    folder.mkdir(exist_ok=True)
    for client, interface in clients.items():
        (folder / f"{folder.name}_{client}.toc").write_text(
            f"## Interface: {interface}\n## Title: {folder.name}\n## Version: 0.1.0\n"
            + "\n".join(entries) + "\n")
    tests = folder.parent / test
    tests.mkdir(exist_ok=True)
    copyfile(fixtures / (test+".lua"), tests / ("test_"+test+".lua"))
    simulate(folder, tests)


def generate(root, name, *options):
    project = root / "projects" / name
    start = monotonic()
    run([sys.executable, "tools/starter.py", name, project, "--revision", sha,
         "--cache", cache, *options], check=True)
    archive = project / (name + ".zip")
    verify(project / name, archive)
    install = root / name
    with ZipFile(archive) as z:
        z.extractall(install)
    elapsed = monotonic() - start
    addon = install / name
    simulate(addon, project / "tests")
    installed = sum(p.stat().st_size for p in addon.rglob("*") if p.is_file())
    print(f"{name} verified in {elapsed:.2f}s before simulation, {archive.stat().st_size} ZIP, "
          f"{installed} installed bytes", flush=True)
    return addon


def transitions(root, projects):
    addon = root / "TravelKit"
    addon.mkdir()
    entries = [*SCRIPTS]
    common = ("Locales.lua", "ProfileActions.lua", "Main.lua")
    loaders = ["local _,ns=..."]
    for preset, source in projects.items():
        for file in common:
            if (source / file).read_bytes() != (projects["native"] / file).read_bytes():
                raise ValueError(f"Feature changed for {preset}: {file}")
        copytree(source / "Libs", addon / "Libs", dirs_exist_ok=True)
        toc = (source / (source.name + "_Vanilla.toc")).read_text()
        entries.extend(s for s in toc.splitlines() if s.startswith("Libs/") and s not in entries)
        loaders.append(f"function ns.{preset}(...)\n" + (source / "Loader.lua").read_text() + "\nend")
    for file in common:
        copyfile(projects["native"] / file, addon / file)
    (addon / "Loaders.lua").write_text("\n".join(loaders))
    probe(addon,"transition","## SavedVariables: TravelKitDB",*entries,*common,"Loaders.lua")


def owners(root, projects, second):
    staging = root / "owners"
    driver = staging / "Driver"
    driver.mkdir(parents=True)
    for folder in [*projects.values(),second]:
        staged = copytree(folder, staging / folder.name)
        (staged / "Observe.lua").write_text("local n,ns=...\nStarterEvidence=StarterEvidence or {}\nStarterEvidence[n]=ns\n")
        for toc in staged.glob("*.toc"):
            with toc.open("a") as h:
                h.write("Observe.lua\n")
    for presets in permutations(names):
        order = [names[p] for p in presets]
        order.insert(0 if presets[-1]=="foundry" else 3,"SecondKit")
        (driver / "Order.lua").write_text('local _,ns=...\nns.order="' +
                                         "".join(n[0] for n in order) + '"\n')
        probe(driver,"owners_test","## Dependencies: " + ", ".join(order),"Order.lua")


def old_host(root, source):
    addon = root / "Historical"
    for file in SCRIPTS:
        (addon / file).parent.mkdir(parents=True, exist_ok=True)
        copyfile(source / file, addon / file)
    foundry = "Libs/Foundry-1.0"
    copytree(source / foundry, addon / foundry)
    with ZipFile(cache / FOUNDRY_ZIP) as z:
        db = z.read("Foundry-1.0/Modules/DB.lua")
        if sha256(db).hexdigest() != "fc86a4e4d8674423282e08e6eb17b7c94de18282d51248fd5df7e0c1efc5c986":
            raise ValueError("Unexpected Foundry.DB test fixture")
        (addon / foundry / "Modules/DB.lua").write_bytes(db)
    probe(addon,"host_store","## SavedVariables: HistoricalDB",*SCRIPTS,
          *(foundry + "/" + f for f in ("Foundry.lua","Modules/Events.lua","Modules/Lifecycle.lua","Modules/DB.lua")))


with TemporaryDirectory(dir=".") as tmp:
    root = Path(tmp)
    projects = {p: generate(root, n, "--preset",p,"--events") for p,n in names.items()}
    generate(root,"DefaultKit","--ace",ace)
    generate(root,"TrackerKit","--tracker")
    second = generate(root,"SecondKit","--preset","foundry","--events")
    run([sys.executable, fixtures / "test_build.py"], env=dict(os.environ,LTT_CACHE=str(cache)), check=True)
    transitions(root,projects)
    old_host(root,projects["foundry"])
    owners(root,projects,second)
