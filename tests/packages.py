"""Build and inspect two independent fixture installs. Run from project root."""
from hashlib import sha256
from pathlib import Path
from shutil import copyfile
from subprocess import run
from tempfile import TemporaryDirectory
from xml.etree import ElementTree as ET
import sys

clients = {"Vanilla": 11509, "Camelot": 16001}
hosts = ("Vendor", "Warning")
sources = {
    "Libs/LibStub/LibStub.lua": Path("vendor/LibStub.lua"),
    "Libs/LibThatThat-1.0/LibThatThat-1.0.lua": Path("LibThatThat-1.0.lua"),
}
pins = {Path(path): digest for digest, path in
        (line.split() for line in Path("SHA256SUMS").read_text().splitlines())}
ui = "http://www.blizzard.com/wow/ui/"


def build(root):
    for host in hosts:
        folder = root / host
        folder.mkdir()
        for name, src in sources.items():
            dest = folder / name
            dest.parent.mkdir(parents=True)
            copyfile(src, dest)
        copyfile(f"samples/{host}.lua", folder / "Host.lua")
        entries = list(sources)
        if host == "Warning":
            scripts = "".join(f'  <Script file="{path}"/>\n' for path in entries)
            (folder / "embeds.xml").write_text(f'<Ui xmlns="{ui}">\n{scripts}</Ui>\n')
            entries = ["embeds.xml"]
        for client, interface in clients.items():
            lines = [f"## Interface: {interface}", *entries, "Host.lua"]
            (folder / f"{host}_{client}.toc").write_text("\n".join(lines) + "\n")


def verify(folder, client):
    host = folder.name
    expected = {*sources, "Host.lua", *(f"{host}_{c}.toc" for c in clients)}
    if host == "Warning":
        expected.add("embeds.xml")
    files = {str(p.relative_to(folder)) for p in folder.rglob("*") if not p.is_dir() or p.is_symlink()}
    if files != expected or any((folder / f).is_symlink() for f in files):
        raise ValueError(files ^ expected)
    toc = (folder / f"{host}_{client}.toc").read_text().splitlines()
    if toc[0] != f"## Interface: {clients[client]}":
        raise ValueError("interface")
    paths = toc[1:]
    if host == "Warning":
        if paths != ["embeds.xml", "Host.lua"]:
            raise ValueError("XML order")
        root = ET.parse(folder / "embeds.xml").getroot()
        if root.tag != f"{{{ui}}}Ui" or any(s.tag != f"{{{ui}}}Script" for s in root):
            raise ValueError("XML elements")
        paths = [s.get("file") for s in root] + paths[1:]
    if paths != [*sources, "Host.lua"]:
        raise ValueError("load order")
    for name, src in sources.items():
        if sha256((folder / name).read_bytes()).hexdigest() != pins[src]:
            raise ValueError(name)
    if (folder / "Host.lua").read_bytes() != Path(f"samples/{host}.lua").read_bytes():
        raise ValueError("host")
    return [host, *(folder / p for p in paths)]


def reject_damage(folder):
    def reject():
        try:
            verify(folder, "Vanilla")
        except ValueError:
            return
        raise AssertionError("accepted damaged package")

    lib = folder / list(sources)[1]
    data = lib.read_bytes()
    lib.unlink()
    reject()
    lib.write_bytes(Path("tests/fixtures/minor1.lua").read_bytes())
    reject()
    lib.unlink()
    wrong = lib.with_name("libthatthat-1.0.lua")
    wrong.write_bytes(data)
    reject()
    wrong.rename(lib)
    extra = folder / "test.lua"
    extra.touch()
    reject()
    extra.unlink()
    manifest = folder / ("embeds.xml" if folder.name == "Warning" else "Vendor_Vanilla.toc")
    lines = manifest.read_text().splitlines(True)
    lines[1], lines[2] = lines[2], lines[1]
    manifest.write_text("".join(lines))
    reject()
    lines[1], lines[2] = lines[2], lines[1]
    manifest.write_text("".join(lines))
    verify(folder, "Vanilla")


def test(root):
    build(root)
    for client, interface in clients.items():
        a, b = [verify(root / h, client) for h in hosts]
        for args in (a, b, a+b, b+a):
            run(["luajit", "tests/install.lua", *args], check=True)
        print(client, interface, "direct, XML, direct + XML, XML + direct passed")
    for host in hosts:
        reject_damage(root / host)
    print("missing, outdated, case, extra files and order rejected for both hosts")


if __name__ == "__main__":
    if len(sys.argv) == 2:
        dest = Path(sys.argv[1])
        dest.mkdir()
        build(dest)
        for name in hosts:
            for flavor in clients:
                verify(dest / name, flavor)
    else:
        with TemporaryDirectory(dir=".") as tmp:
            test(Path(tmp))
