"""Offline checks for the portable guide. The Ace job runs the actual examples."""
from pathlib import Path
import re
import unittest
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills/ltt-addon-quickstart"
MAP = SKILL / "references/player-tasks.md"
GITHUB = "/NullStatBonus/wow-libthatthat/blob/"


class QuickstartTests(unittest.TestCase):
    def test_installation(self):
        instructions = (SKILL / "SKILL.md").read_text()
        self.assertTrue(instructions.startswith(f"---\nname: {SKILL.name}\ndescription: "))
        self.assertIn("references/player-tasks.md", instructions)
        metadata = (SKILL / "agents/openai.yaml").read_text()
        self.assertIn("$" + SKILL.name, metadata)
        for entry in ("README.md", "docs/TOOLING.md"):
            self.assertIn(str(MAP.relative_to(ROOT)), (ROOT / entry).read_text())

    def test_portable_links(self):
        pin = re.search(r"`(v\d+\.\d+\.\d+|[a-f0-9]{40})`", MAP.read_text())[1]
        for doc in SKILL.rglob("*.md"):
            for href in re.findall(r"\]\(([^)]+)\)", doc.read_text()):
                link = urlsplit(href)
                if link.scheme:
                    self.assertEqual(link.scheme, "https", href)
                    if not link.path.startswith(GITHUB):
                        continue
                    revision, path = link.path[len(GITHUB):].split("/", 1)
                    self.assertEqual(revision, pin, href)
                    target = ROOT / path
                else:
                    target = (doc.parent / link.path).resolve() if link.path else doc
                    self.assertIn(SKILL, target.parents, href)
                self.assertTrue(target.is_file(), href)
                if link.fragment:
                    content = target.read_text()
                    if target.suffix == ".html":
                        self.assertIn(f'id="{link.fragment}"', content, href)
                    else:
                        headings = re.findall(r"^#+ (.+)$", content, re.M)
                        self.assertIn(link.fragment, [h.lower().replace(" ", "-") for h in headings], href)

    def test_public_methods_and_fallbacks(self):
        guide = MAP.read_text()
        source = (ROOT / "LibThatThat-1.0.lua").read_text()
        methods = set(re.findall(r"\b(?:New[A-Z]\w+|ProfileOptions|FormatChatLine)\b", guide))
        self.assertTrue(methods)
        for method in methods:
            self.assertIn(f"function lib.{method}(", source)
        old = (ROOT / "tests/fixtures/minor14.lua").read_text()
        self.assertIn("function lib.NewStatus(", old)
        for method in ("NewProgress", "NewMultiline"):
            self.assertNotIn(f"function lib.{method}(", old)
            self.assertIn(f'ns.LTTProvider(15, "{method}")', guide)
