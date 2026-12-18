"""Load the real CheckThat player addon as a host, separately from the CLI."""
from pathlib import Path
import os
from shutil import copytree
from subprocess import run
import sys
from tempfile import TemporaryDirectory

from packages import bundle, clients, SCRIPTS

with TemporaryDirectory(dir=".") as temporary:
    host = Path(temporary) / "CheckThat"
    copytree(Path(sys.argv[1]) / "CheckThat", host)
    for name, data in bundle().items():
        if name != SCRIPTS[0]:
            path = host / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
    for client in clients:
        toc = host / f"CheckThat_{client}.toc"
        toc.write_text(toc.read_text().replace("embeds.xml", "embeds.xml\n"+"\n".join(SCRIPTS[1:])))
    run([os.environ.get("CT", "ct"), "test", host, "--tests", "tests/trackers", "--client", "both"], check=True)
