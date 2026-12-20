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

    def test_release_walkthroughs(self):
        pin = re.search(r"`([a-f0-9]{40})`", MAP.read_text())[1]
        first = (SKILL / "references/first-addon.md").read_text()
        for guide in (first, (ROOT / "docs/INTEGRATION.md").read_text()):
            self.assertIn(f"PIN={pin}\n", guide)
        # The published runtime can differ from the next library version under development.
        reference = (SKILL / "references/integration.md").read_text()
        self.assertIn(f"`{pin}`", reference)
        runtime = re.search(r"`([a-f0-9]{64})`", reference)[1]
        self.assertIn(runtime, (ROOT / "docs/TOOLING.md").read_text())
        workflow = (ROOT / ".github/workflows/verify.yml").read_text()
        hashes = re.findall(r"echo '([a-f0-9]{64})  ", first)
        self.assertEqual(len(hashes), 2)
        for digest in hashes:
            self.assertIn(digest, workflow)
        self.assertIn("--client both --strict --ui-source", first)

    def test_author_links(self):
        for doc in (ROOT / "README.md", *(ROOT / "docs").glob("*.md")):
            prose = re.sub(r"```.*?```", "", doc.read_text(), flags=re.S)
            self.assertNotIn("![](", prose, doc)
            for href in re.findall(r"\]\(([^)]+)\)", prose):
                link = urlsplit(href)
                if link.scheme:
                    continue
                target = doc.parent / link.path if link.path else doc
                self.assertTrue(target.exists(), f"{doc.name} -> {href}")
                if link.fragment and target.suffix == ".md":
                    headings = re.findall(r"^#+ (.+)$", target.read_text(), re.M)
                    anchors = [re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-") for h in headings]
                    self.assertIn(link.fragment, anchors, f"{doc.name} -> {href}")

    def test_portable_links(self):
        pin = re.search(r"`([a-f0-9]{40})`", MAP.read_text())[1]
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
