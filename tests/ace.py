"""Run isolated settings tests against unmodified Ace3 in a local Libs tree."""
import os
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import run
import sys
from tempfile import TemporaryDirectory

from packages import VERSIONS, bundle
from test_minor import minor

libs = Path(sys.argv[1])
modules = ("CallbackHandler-1.0", "AceDB-3.0", "AceConsole-3.0", "AceGUI-3.0",
           "AceConfig-3.0", "AceDBOptions-3.0")
with TemporaryDirectory(dir=".") as tmp:
    addon = Path(tmp) / "SettingsFixture"
    addon.mkdir()
    copyfile("vendor/LibStub.lua", addon / "LibStub.lua")
    copyfile("LibThatThat-1.0.lua", addon / "LibThatThat-1.0.lua")
    copyfile("samples/SharedCheck.lua", addon / "SharedCheck.lua")
    files = ["LibStub.lua", "LibThatThat-1.0.lua", "SharedCheck.lua"]
    for module in modules:
        copytree(libs / module, addon / module)
        files.append(f"{module}\\{module}.xml")
    for flavor, interface in (("Vanilla", 11509), ("Camelot", 16001)):
        (addon / f"SettingsFixture_{flavor}.toc").write_text(
            f"## Interface: {interface}\n## Title: SettingsFixture\n## SavedVariables: FixtureDB\n"
            + "\n".join(files) + "\n")

    def test(directory):
        run([os.environ.get("CT", "ct"), "test", str(addon), "--tests", directory,
             "--client", "both", "--strict", "--ui-source"], check=True)

    test("tests/ace")
    # Each reload starts on the frozen embed. Only the first login loads the
    # later provider, so LibStub never has to downgrade a table in place.
    runtime = addon / "LibThatThat-1.0.lua"
    bootstrap = b"""
ns.beforeLoad,ns.reason=ns.LTTProvider(8,"NewSettingsWindow")
function ns.loadNewer(...)
"""
    current = runtime.read_bytes()
    for old in (8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19):
        runtime.write_bytes(bundle()[VERSIONS] + f"\nns.frozen={old}\n".encode()
                            + bootstrap + current + b"\nend\n"
                            + Path(f"tests/fixtures/minor{old}.lua").read_bytes())
        test("tests/rollback")
    # Two copies that share state. A changed pane gets a new Ace type and layout, so both panes are live.
    number = minor(current)
    newer = current
    for old, new in ((b'NewLibrary("LibThatThat-1.0", %d)' % number, b'NewLibrary("LibThatThat-1.0", %d)' % (number + 1)),
                     (b'"LibThatThatSettingsPaneV6"', b'"LibThatThatSettingsPaneV6Next"'),
                     (b'"LibThatThatRowsV6"', b'"LibThatThatRowsV6Next"')):
        assert newer.count(old) == 1, old
        newer = newer.replace(old, new)
    runtime.write_bytes(current)
    (addon / "Newer.lua").write_bytes(b"local _,ns=...\nns.minor=%d\nfunction ns.loadNewer()\nlocal function load(...)\n" % number
                                      + newer + b"\nend\nload()\nend\n")
    for toc in addon.glob("*.toc"):
        toc.write_text(toc.read_text() + "Newer.lua\n")
    test("tests/ace_mixed")
