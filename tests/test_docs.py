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


class DocumentationTests(unittest.TestCase):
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
