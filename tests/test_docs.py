"""Verify author documentation covers every public API export and has no broken internal links."""
from pathlib import Path
import re
import unittest
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "LibThatThat-1.0.lua"
REF_DIR = ROOT / "skills/ltt-addon-quickstart/references/api"
DOC_FILES = (
    [ROOT / "README.md", ROOT / "CONTRIBUTING.md", ROOT / "docs" / "index.md"]
    + sorted((ROOT / "docs" / "guide").glob("*.md"))
    + sorted((ROOT / "docs" / "recipes").glob("*.md"))
    + sorted(REF_DIR.glob("*.md"))
)


def slugify(heading: str) -> str:
    slug = heading.strip().lower()
    slug = re.sub(r"[^\w\s-]", "", slug)
    slug = re.sub(r"\s+", "-", slug)
    return slug


# Each page names the current release. Pages can also name the minor that added a feature.
CURRENT = ("README.md", "ROADMAP.md", "SECURITY.md", "docs/README.md", "docs/ADOPTION.md", "docs/AGENT-GUIDE.md",
           "docs/TOOLING.md", "skills/ltt-addon-quickstart/SKILL.md",
           *(f"skills/ltt-addon-quickstart/references/{name}.md" for name in ("first-addon", "player-tasks", "recipes")))
# These statements always mean the current minor.
CURRENT_MINOR = {
    "SECURITY.md": r"LibStub minor `(\d+)`",
    "docs/README.md": r"LibStub minor \*\*(\d+)\*\*",
    "docs/index.md": r"\*\*LibThatThat-1\.0\*\* \(`minor (\d+)`\)",
    "docs/INTEGRATION.md": r"^# Integrate LibThatThat-1\.0 minor (\d+)",
    "docs/guide/getting-started.md": r"against LTT minor (\d+)",
    "skills/ltt-addon-quickstart/SKILL.md": r"LibThatThat-1\.0 minor (\d+)",
    "skills/ltt-addon-quickstart/references/recipes.md": r"LibThatThat-1\.0 minor (\d+)",
    "skills/ltt-addon-quickstart/references/styling.md": r"baseline on minor (\d+)",
}


def release():
    """The newest changelog heading: its version and its LibStub minor."""
    return re.search(r"^## (\d+\.\d+\.\d+) \(minor (\d+)\)", (ROOT / "CHANGELOG.md").read_text(), re.M).groups()


class DocumentationTests(unittest.TestCase):
    def test_pages_name_the_current_release(self):
        version, minor = release()
        library = re.search(r'NewLibrary\("LibThatThat-1\.0", (\d+)\)', SOURCE.read_text()).group(1)
        self.assertEqual(minor, library, "The newest CHANGELOG.md entry is for another minor")
        stale = [page for page in CURRENT if not re.search(rf"(?<![\d.]){re.escape(version)}(?!\d)", (ROOT / page).read_text())]
        for page, pattern in CURRENT_MINOR.items():
            found = re.findall(pattern, (ROOT / page).read_text(), re.M)
            if set(found) != {minor}:
                stale.append(f"{page}: minor {found}")
        self.assertEqual(stale, [], f"Update these pages to {version} (minor {minor})")

    def test_author_pages_link_and_check_out_the_current_tag(self):
        version, _ = release()
        pages = [ROOT / "README.md", *sorted((ROOT / "docs/guide").glob("*.md")),
                 *sorted((ROOT / "skills/ltt-addon-quickstart").rglob("*.md"))]
        old = [f"{page.relative_to(ROOT)}: v{tag}" for page in pages
               for tag in re.findall(r"(?:wow-libthatthat/(?:blob|tree)/|checkout |rev-parse )v(\d+\.\d+\.\d+)", page.read_text())
               if tag != version]
        self.assertEqual(old, [], f"Use v{version}")

    def test_all_public_exports_documented(self):
        source = SOURCE.read_text()
        exports = set(re.findall(r"function lib\.([A-Z][A-Za-z0-9_]*)\(", source))
        exports.update(re.findall(r"\blib\.([A-Z][A-Za-z0-9_]*)\s*=", source))
        self.assertTrue(exports, "Expected public lib.* exports in LibThatThat-1.0.lua")

        ref_text = "\n".join(p.read_text() for p in sorted(REF_DIR.glob("*.md")))
        missing = sorted(name for name in exports if f"`{name}" not in ref_text)
        self.assertEqual(missing, [], f"Undocumented public exports: {missing}")

    def test_author_doc_links_resolve(self):
        for doc in DOC_FILES:
            text = doc.read_text()
            for href in re.findall(r"\]\(([^)]+)\)", text):
                parsed = urlsplit(href)
                if parsed.scheme:
                    continue
                target = (doc.parent / parsed.path).resolve() if parsed.path else doc
                self.assertTrue(
                    target.exists(),
                    f"Broken link in {doc.relative_to(ROOT)}: {href}",
                )
                if parsed.fragment and target.suffix == ".md":
                    headings = re.findall(r"^#+ (.+)$", target.read_text(), re.M)
                    slugs = {slugify(h) for h in headings}
                    self.assertIn(
                        parsed.fragment,
                        slugs,
                        f"Broken anchor in {doc.relative_to(ROOT)}: {href} (available: {sorted(slugs)})",
                    )


if __name__ == "__main__":
    unittest.main()
