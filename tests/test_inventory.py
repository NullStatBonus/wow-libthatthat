import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from tools import embed, inventory


class InventoryTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = root = Path(tmp.name) / "Pilot"
        embed.stage(root, embed.bundle())
        self.handler = root / "Libs/CallbackHandler-1.0.lua"
        self.handler.write_text('local MAJOR, MINOR = "CallbackHandler-1.0", 8\n')
        (root / "Libs/LICENSE-Ace3.txt").write_text("License")
        (root / "Libs/VERSIONS.txt").write_text("Commit: " + "a"*40)
        (root / "Libs/inner.xml").write_text('<Ui><Script file="CallbackHandler-1.0.lua"/></Ui>')
        (root / "embeds.xml").write_text('<Ui><Include file="Libs\\inner.xml"/></Ui>')
        for client, interface in inventory.CLIENTS.items():
            toc = root / f"Pilot_{client}.toc"
            toc.write_text("\n".join([f"## Interface: {interface}", *embed.SCRIPTS,
                                      "embeds.xml" if client == "Vanilla" else "Libs/CallbackHandler-1.0.lua"]))
        self.toc = toc
        self.zip = root.parent / "addon.zip"

    def test_inventory(self):
        files = embed.bundle(self.root / "Libs")
        self.assertIn(b'CallbackHandler-1.0', files[embed.VERSIONS])
        self.assertIn(b'revision="aaaa', files[embed.VERSIONS])
        self.assertEqual(files, embed.bundle(self.root / "Libs"))
        (self.root / embed.VERSIONS).write_bytes(files[embed.VERSIONS])
        inventory.package(self.root, self.zip)
        inventory.verify(self.root, self.zip)
        self.handler.write_text(self.handler.read_text() + "-- changed")
        with self.assertRaises(ValueError):
            inventory.verify(self.root, self.zip)

    def test_reject(self):
        original = self.toc.read_text()
        for text in (original.replace("CallbackHandler","callbackHandler"), original+"\nLibs/CallbackHandler-1.0.lua",
                     original.rsplit("\n",1)[0],original+"\n../outside.lua",original+"\nLibs/LibStub/LibStub.lua"):
            self.toc.write_text(text)
            with self.assertRaises(ValueError):
                inventory.modules(self.root)
        self.toc.write_text(original)
        (self.root / "embeds.xml").write_text('<Ui><Include file="embeds.xml"/></Ui>')
        with self.assertRaises(ValueError):
            inventory.modules(self.root)

    def test_archive_mutations(self):
        (self.root / embed.VERSIONS).write_bytes(embed.bundle(self.root / "Libs")[embed.VERSIONS])
        files = dict(inventory.shipping(self.root))
        for target, replacement in (("Libs/LibStub/LibStub.lua", b"tampered"),
                                    ("Libs/CallbackHandler-1.0.lua", None),
                                    ("Libs/LICENSE-Ace3.txt", None),
                                    ("Pilot_Camelot.toc", b"## Interface: 11509")):
            with self.subTest(target=target), ZipFile(self.zip, "w") as archive:
                for name,path in files.items():
                    if name != "Pilot/"+target:
                        archive.write(path,name)
                    elif replacement:
                        archive.writestr(name,replacement)
            with self.assertRaises(ValueError):
                inventory.verify(self.root,self.zip)

    def test_unexpected_member(self):
        (self.root / embed.VERSIONS).write_bytes(embed.bundle(self.root / "Libs")[embed.VERSIONS])
        with ZipFile(self.zip, "w") as archive:
            archive.writestr("Pilot/tests/dev.lua", b"test")
        with self.assertRaises(ValueError):
            inventory.verify(self.root,self.zip)
