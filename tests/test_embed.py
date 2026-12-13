import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from tools import embed


class EmbedTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.ace = self.root / "AceGUI-3.0.lua"
        self.ace.write_text('local ACEGUI_MAJOR, ACEGUI_MINOR = "AceGUI-3.0", 41\n')

    def test_nested_modules(self):
        config = self.root / "Config"
        config.mkdir()
        (config / "AceConfigDialog-3.0.lua").write_text('local MAJOR,MINOR="AceConfigDialog-3.0",93\n')
        pins = embed.bundle(self.root)[embed.VERSIONS]
        self.assertIn(b'"AceGUI-3.0", minor=41', pins)
        self.assertIn(b'"AceConfigDialog-3.0", minor=93', pins)
        self.assertEqual(pins, embed.bundle(self.root)[embed.VERSIONS])
        self.assertNotIn(b"revision=", pins)
        (config / self.ace.name).write_bytes(self.ace.read_bytes())
        with self.assertRaises(ValueError):
            embed.bundle(self.root)

    def test_bad_declaration(self):
        self.ace.write_text('local MAJOR,MINOR="Other",1')
        with self.assertRaises(ValueError):
            embed.bundle(self.root)

    def test_no_overwrite(self):
        with self.assertRaises(FileExistsError):
            embed.stage(self.root, embed.bundle())
        self.assertTrue(self.ace.exists())

    def test_mismatch(self):
        with patch.object(embed, "check_output", return_value="1"*40):
            with self.assertRaises(ValueError):
                embed.bundle(revision="2"*40)

    def test_bad_pin(self):
        (self.root / "SHA256SUMS").write_bytes((embed.ROOT / "SHA256SUMS").read_bytes())
        (self.root / "vendor").mkdir()
        (self.root / "vendor/LibStub.lua").write_bytes(b"tampered")
        with patch.object(embed, "ROOT", self.root):
            with self.assertRaisesRegex(ValueError, "Pin mismatch"):
                embed.bundle()
