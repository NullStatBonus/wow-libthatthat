"""Build a private KeepThat diagnostics trial from a clean, pinned snapshot."""
from hashlib import sha256
from pathlib import Path
from subprocess import check_output, run
from shutil import move
from tempfile import TemporaryDirectory
from xml.etree import ElementTree
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
build = root / "build"
revision = "bac3b3cafc60fdc4a2469801a98ed7823ee4f505"
library = "LibThatThat-1.0.lua"
embed = "KeepThat/Libs/LibThatThat-1.0/" + library
stub = "KeepThat/Libs/LibStub/LibStub.lua"
name = "KeepThat-diagnostics"


def verify(condition, message):
    if not condition:
        raise SystemExit(message)


build.mkdir(exist_ok=True)
with TemporaryDirectory() as tmp:
    stage = Path(tmp)
    snapshot = check_output(["git", "-C", root.parent / "wow-keepthat", "archive", revision])
    run(["tar", "-xf", "-"], input=snapshot, cwd=stage, check=True)
    def files():
        return {path.relative_to(stage): sha256(path.read_bytes()).digest()
                for folder in ("KeepThat", "docs", "tests")
                for path in (stage / folder).rglob("*") if path.is_file()}

    baseline = files()
    patch = stage / (name + ".patch")
    notice = str(Path(embed).with_name("LICENSE"))
    with patch.open("wb") as out:
        out.write((root / "pilots/keepthat.patch").read_bytes())
        for path, source in [(embed, library), (notice, "LICENSE")]:
            lines = (root / source).read_bytes().splitlines(True)
            out.write((f"diff --git a/{path} b/{path}\nnew file mode 100644\n"
                       f"--- /dev/null\n+++ b/{path}\n@@ -0,0 +1,{len(lines)} @@\n").encode())
            out.writelines(b"+" + line for line in lines)
    apply = ["git", "apply", "--no-index", "--whitespace=error"]
    run([*apply, patch], cwd=stage, check=True)
    run(["make", "test-lua", "test-py", "check"], cwd=stage, check=True)
    run(["luajit", "tests/acegui.lua", stage / "KeepThat/Libs/AceGUI-3.0"], cwd=root, check=True)

    slash = stage / "KeepThat/Core/Slash.lua"
    original = slash.read_bytes()
    slash.write_bytes(original.replace(b'deps.report(), "diagnostics"', b'deps.report()'))
    broken = run(["luajit", "tests/test_export.lua"], cwd=stage, capture_output=True)
    slash.write_bytes(original)
    verify(broken.returncode and b"slash uses shared window" in broken.stdout + broken.stderr,
           "Missing diagnostics route escaped the integration test")

    archive = stage / (name + ".zip")
    with ZipFile(archive, "w", ZIP_DEFLATED) as package:
        for path in sorted((stage / "KeepThat").rglob("*")):
            if path.is_file():
                package.write(path, path.relative_to(stage))
    pins = {path: digest for digest, path in
            (line.split() for line in (root / "SHA256SUMS").read_text().splitlines())}
    with ZipFile(archive) as package:
        verify(package.testzip() is None, "Invalid archive")
        for path, pin in [(embed, library), (notice, "LICENSE"), (stub, "vendor/LibStub.lua")]:
            verify(sha256(package.read(path)).hexdigest() == pins[pin], path)
        xml = ElementTree.fromstring(package.read("KeepThat/embeds.xml"))
        scripts = ["KeepThat/" + node.get("file", "").replace(chr(92), "/")
                   for node in xml if node.tag.endswith("}Script")]
        verify(scripts[:2] == [stub, embed] and scripts.count(embed) == 1, "Embed order")
        for client in ("Vanilla", "Camelot"):
            toc = package.read(f"KeepThat/KeepThat_{client}.toc").decode().splitlines()
            verify(toc.count("embeds.xml") == 1 and "## Version: 0.8.0" in toc, client)
    run([*apply, "--reverse", patch], cwd=stage, check=True)
    verify(files() == baseline, "Reverse patch did not restore the original files")
    for artifact in (archive, patch):
        move(str(artifact), str(build / artifact.name))
        print(build / artifact.name)
