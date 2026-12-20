"""Run against the same pinned cache as the three-host CheckThat exercise."""
import json
from pathlib import Path
import os
import shutil
from subprocess import run
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase, main

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))
from starter import ACE_COMMIT, FOUNDRY_ZIP


class Starter(TestCase):
    def setUp(self):
        staging = TemporaryDirectory()
        self.addCleanup(staging.cleanup)
        self.root = Path(staging.name)
        self.cache = Path(os.environ["LTT_CACHE"])

    def build(self, dest, *args, succeeds=True):
        result = run([sys.executable, "tools/starter.py", "TrailKit", dest,
                      "--cache", self.cache, "--offline", *args], capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, succeeds, result.stderr)
        if not succeeds:
            self.assertFalse(dest.exists())
            return result.stderr
        return json.loads((dest / "starter.json").read_text())

    def test_native_default_and_repeat_build(self):
        src = self.root / "first"
        metadata = self.build(src)
        self.assertEqual(metadata["preset"], "native")
        self.assertTrue(metadata["reason"])
        self.assertEqual(self.build(self.root / "second", "--project", src / "starter.json"), metadata)
        libs = src / "TrailKit/Libs"
        self.assertFalse((libs / "AceAddon-3.0").exists())
        self.assertTrue((libs / "AceDB-3.0").is_dir())
        self.assertFalse((libs / "AceGUI-3.0").exists())

    def test_fail_closed_before_replacement(self):
        dest = self.root / "output"
        prior = self.build(dest)
        self.assertNotEqual(run([sys.executable, "tools/starter.py", "TrailKit", dest],
                                capture_output=True).returncode, 0)
        self.assertEqual(json.loads((dest / "starter.json").read_text()), prior)
        for key, value in (("preset", "unknown"), ("writer", "Foundry.DB"), ("revision", "0" * 40),
                           ("reason", ""), ("modules", [])):
            record = self.root / "bad.json"
            record.write_text(json.dumps(dict(prior, **{key: value})))
            self.build(self.root / "bad", "--project", record, succeeds=False)
        record.write_text('{"writer":"other",' + json.dumps(prior)[1:])
        self.build(self.root / "bad", "--project", record, succeeds=False)

    def test_conditionally_staged_modules(self):
        for events in (True,False):
            dest = self.root / str(events)
            self.build(dest, "--preset", "ace3", *(["--events"] if events else []))
            self.assertEqual((dest / "TrailKit/Libs/AceEvent-3.0").is_dir(), events)
        dest = self.root / "temporary"
        self.build(dest, "--tracker")
        self.assertFalse((dest / "TrailKit/Libs/AceDB-3.0").exists())
        self.assertNotIn("SavedVariables", (dest / "TrailKit/TrailKit_Vanilla.toc").read_text())

    def test_offline_and_tamper(self):
        self.cache = self.root / "cache"
        self.assertIn("cache", self.build(self.root / "missing", succeeds=False))
        self.cache.mkdir()
        for name in (f"Ace3-{ACE_COMMIT}.tar.gz", FOUNDRY_ZIP):
            shutil.copyfile(Path(os.environ["LTT_CACHE"]) / name, self.cache / name)
        for path in self.cache.iterdir():
            payload = path.read_bytes()
            path.write_bytes(payload+b"!")
            self.assertIn("hash", self.build(self.root / "bad", "--preset", "foundry", succeeds=False))
            path.write_bytes(payload)


if __name__ == "__main__":
    main()
