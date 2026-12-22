"""Derive the public contract from the Lua and reject references or examples that drift from it."""
from pathlib import Path
import re
from subprocess import run
import unittest

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills/ltt-addon-quickstart/references"
SOURCE = (ROOT / "LibThatThat-1.0.lua").read_text()
# These arguments hold author options. Others are frames, data rows or controllers.
OPTIONS = {"o", "options", "host", "source", "strings"}
NAMES = {"o": "options", "goldAmount": "gold", "w": "width", "h": "height"}
REASON = re.compile(r'return\s+(?:nil|false)\s*,\s*"([^"\n]+)"')
DOCS = [ROOT / "README.md", *(p for p in sorted((ROOT / "docs").rglob("*.md"))), *sorted(SKILL.rglob("*.md"))]


def exports(source=SOURCE):
    lines, found = source.split("\n"), {}
    for start, line in enumerate(lines):
        match = re.match(r"(\s*)function lib\.([A-Z][\w.]*)\((.*?)\)(.*)", line)
        if not match:
            continue
        indent, name, args, rest = match.groups()
        stop = start + 1
        if not re.search(r"\bend\s*$", rest):
            while not re.match(indent + r"end\b", lines[stop]):
                stop += 1
        args = [a.strip() for a in args.split(",") if a.strip()]
        body, options = "\n".join(lines[start:stop]), set()
        for arg in OPTIONS.intersection(args):
            options.update(re.findall(r"(?<![\w.])" + arg + r"\.([a-z]\w*)\b(?!\s*=[^=])", body))
        found[name] = ([NAMES.get(a, a) for a in args], options, set(REASON.findall(body)), start + 1)
    return found


def sections(pages=None):
    found = {}
    if pages is None:
        pages = [page.read_text() for page in sorted((SKILL / "api").glob("*.md"))]
    for page in pages:
        for heading, body in re.findall(r"(?ms)^## (.+?)\n(.*?)(?=^## |\Z)", page):
            for name, args in re.findall(r"\x60([A-Z][\w.]*)\(([^\x60]*)\)\x60", heading):
                found[name] = ([a.strip() for a in args.split(",") if a.strip()], body)
    return found


def snippets():
    for page in DOCS:
        text = page.read_text()
        for match in re.finditer(r"(?ms)^[ \t]*\x60\x60\x60lua\n(.*?)^[ \t]*\x60\x60\x60", text):
            yield f"{page.relative_to(ROOT)}:{text.count(chr(10), 0, match.start()) + 1}", match[1]


class ContractTests(unittest.TestCase):
    def test_signatures_and_options(self):
        documented, gaps = sections(), []
        for name, (args, options, _, line) in exports().items():
            if name not in documented:
                gaps.append(f"{name}: no section (source line {line})")
                continue
            shown, body = documented[name]
            if shown != args:
                gaps.append(f"{name}: documented {shown}, source {args}")
            missing = sorted(o for o in options if not re.search(r"\b" + o + r"\b", body))
            if missing:
                gaps.append(f"{name}: undocumented options {missing} (source line {line})")
        self.assertFalse(gaps, "\n" + "\n".join(gaps))

    def test_reasons_are_explained(self):
        explained = set(re.findall(r"(?m)^\| \x60([^\x60]+)\x60 \|", (SKILL / "errors.md").read_text()))
        actual = set(REASON.findall(SOURCE))
        self.assertEqual(sorted(actual - explained), [], "Unexplained reasons")
        self.assertEqual(sorted(explained - actual), [], "Reasons the library never returns")

    def test_examples_use_the_real_api(self):
        public = set(exports()) | set(re.findall(r"\blib\.([A-Z]\w*)\s*=", SOURCE))
        for place, code in snippets():
            with self.subTest(place):
                calls = set(re.findall(r"\b(?:lib|provider)\.([A-Z]\w*)", code))
                for names in re.findall(r"LTTProvider\(\d+,([^)]*)\)", code):
                    calls.update(re.findall(r'"(\w+)"', names))
                self.assertFalse(calls - public, "Unknown LTT names")
                self.assertFalse(set(re.findall(r"\bns\.(\w*Pins)\b", code)) - {"LibThatThatPins"})
                result = run(["luajit", "-e", "assert(loadstring(io.read('*a')))"], input=code,
                             capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
