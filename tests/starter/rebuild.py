"""Cold replacement. Each launch sees one complete ZIP and only the last launch's data."""
from hashlib import sha256
from itertools import permutations
import os
from pathlib import Path
from shutil import which
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

ct = Path(which(os.environ.get("CT", "ct"))).resolve()
codec = ct.parents[1] / "CheckThat/Model/Json.lua"
pin = check_output(["git", "rev-parse", "HEAD"], text=True).strip()
presets = ("native", "ace3", "foundry")
probe = Path(__file__).with_name("rebuild.lua").read_text()


def setup(root):
    features = set()
    for preset in presets:
        project = root / preset / "project"
        project.parent.mkdir()
        run([sys.executable, "-B", "tools/starter.py", "TrailKit", project, "--revision", pin,
             "--preset", preset, "--offline"], check=True)
        with ZipFile(project / "TrailKit.zip") as archive:
            archive.extractall(project.parent / "install")
            features.add(tuple(sha256(archive.read("TrailKit/" + f)).hexdigest()
                               for f in ("Main.lua", "Locales.lua", "ProfileActions.lua")))
    if len(features) != 1:
        raise ValueError("Feature changes across presets")
    print("Main, locale and profile SHA-256", *features.pop(), flush=True)


with TemporaryDirectory() as tmp:
    root = Path(tmp)
    setup(root)
    for phase in range(3):
        for preset in presets:
            cases = root / preset / str(phase)
            cases.mkdir()
            routes = {(a, b, a)[:phase+1] for a, b in permutations(presets, 2)
                      if (a, b, a)[phase] == preset}
            for route in sorted(routes):
                name = "_".join(route)
                case = probe.replace("__CODEC__", str(codec)).replace("__ROOT__", tmp)
                (cases / ("test_" + name + ".lua")).write_text(case.replace("__ROUTE__", name))
            run([ct, "test", cases.parent / "install/TrailKit", "--tests", cases, "--client", "both",
                 "--ui-source", "--strict"], check=True)
            for route in routes:
                for client in ("era", "forever"):
                    if not (root / ("_".join(route) + "-" + client + ".json")).is_file():
                        raise ValueError(f"No evidence for {route}, {client}")
