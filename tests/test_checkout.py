"""Test the actual downstream command with a clean, independent Git checkout."""
from pathlib import Path
from shutil import copyfile
from subprocess import check_output, run
import sys
import tempfile
import unittest

from tools.embed import ROOT, SCRIPTS, SOURCES, VERSIONS


class CheckoutTests(unittest.TestCase):
    def test_reviewed_baseline(self):
        from hashlib import sha256
        guide = (ROOT / "docs/ADOPTION.md").read_text()
        previous = (ROOT / "tests/fixtures/minor7.lua").read_bytes()
        self.assertIn("06e198c875420d309f4d92053410b2b1fa3543a3", guide)
        self.assertIn(sha256(previous).hexdigest(), guide)
        self.assertIn("minor 7 still active", guide)
        self.assertNotIn("Pin a reviewed minor 6", guide)

    def test_install(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            repo = base / "upstream"
            for name in [*SOURCES.values(), "SHA256SUMS", "tools/embed.py"]:
                (repo / name).parent.mkdir(parents=True, exist_ok=True)
                copyfile(ROOT / name, repo / name)
            run(["git", "init", "-q"], cwd=repo, check=True)
            run(["git", "add", "."], cwd=repo, check=True)
            run(["git", "-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid",
                 "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null",
                 "commit", "-qm", "Fixture"], cwd=repo, check=True)
            pin = check_output(["git", "rev-parse", "HEAD"], cwd=repo, text=True).strip()
            checkout = base / "clean"
            run(["git", "clone", "-q", "--no-local", repo, checkout], check=True)
            dest = base / "addon"
            cmd = [sys.executable, checkout / "tools/embed.py", dest, "--revision", pin]
            run(cmd, cwd=base, check=True)
            self.assertIn(pin, (dest / VERSIONS).read_text())
            self.assertEqual({str(p.relative_to(dest)) for p in dest.rglob("*") if p.is_file()},
                             {*SOURCES, VERSIONS})
            run(["luajit", "-e", """
                local ns = {}
                for i = 1, 3 do assert(loadfile(arg[i]))("Consumer", ns) end
                local lib = LibStub("LibThatThat-1.0")
                local row = lib.LibraryVersions(ns.LibThatThatPins)[1]
                assert(row.status == "matching" and row.revision == arg[4])
                """, "-", *SCRIPTS, pin], cwd=dest, input=b"", check=True)
            # A valid manifest from a different commit cannot bless changed bytes.
            (checkout / "LICENSE").write_text("changed")
            result = run([*cmd[:2], base / "invalid", *cmd[3:]], cwd=base, capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b"Pin mismatch", result.stderr)
            self.assertFalse((base / "invalid").exists())
