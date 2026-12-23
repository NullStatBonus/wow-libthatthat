"""List LTT Classic source sites by widget family, or compare them with minor 16."""
from difflib import unified_diff
from hashlib import sha256
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
CURRENT = ROOT / "LibThatThat-1.0.lua"
FROZEN = ROOT / "tests/fixtures/minor16.lua"
GUIDE = ROOT / "docs/VISUAL-ROLES.md"
API = re.compile(r"^\s*(?:function lib\.([\w.]+)\(|lib\.(ItemTooltips)\s*=)")

# Shared helpers can precede their public constructor or serve several families.
# Attribute each site once, at its definition.
HELPERS = {
    "paint": "ApplySurface", "anchors": "NewTutorial", "copyContent": "NewCopyWindow",
    "label": "SetButtonStyle", "buttons": "NewChoices", "checkActions": "NewActions",
    "dock": "NewCompanionWindow", "gold": "NewPanel",
    "closeButton": "NewCloseButton", "rule": "NewPanel", "action": "SetButtonStyle",
    "dressCommands": "NewSettingsWindow", "scrollWheel": "NewScrollArea",
    "windowOwner": "NewWindow", "buildWindow": "NewSettingsWindow",
    "collectionText": "NewCollectionBrowser", "inputBox": "NewFieldRow",
    "popLayer": "NewActionMenu", "coinArrow": "NewFieldRow", "escapeFrame": "NewWindow",
    "copyContainer": "NewCopyWindow", "nativeCopy": "NewCopyWindow",
    "form": "NewForm", "hint": "NewControl", "chartRows": "NewChart",
    "rowPool": "NewList", "skin": "SetStyle",
}
HELPER = re.compile(r"^local function (\w+)\(|^(?:local )?(\w+)\s*=\s*(?:function\(|\{)")
SITES = {
    "color": r"\bcolor\(|Color(Texture)?\(|SetGradient|\b[0-9a-f]{6}\b|\{[.\d]+,\s*[.\d]+,\s*[.\d]+|:Add(Double)?Line\(",
    "font": r"Font[A-Z]|\blabel\(|:Set(Justify|WordWrap|MaxLines)",
    "media": r"Interface[/\\]|Template|UIPanelCloseButton|\|T|(?<!Color)Texture\(|:CreateLine\(",
    "style": r"Opacity|ApplySurface|[Ss]tyle|emphasis|indicator|align",
    "layer": r"UIParent|GameTooltip|Set(FrameStrata|FrameLevel|DrawLayer|Scale)|GetEffectiveScale",
    "state": r"Set(Alpha|Shown|Enabled)|[Ff]ocus|[Hh]over|[Ss]elected|[Dd]isabled|[Pp]ressed|[Ww]arning",
    "layout": r":Set(Point|AllPoints|Size|Height|Width|ResizeBounds|Thickness)|\bplace\(",
}
PATTERNS = {k: re.compile(v) for k, v in SITES.items()}


def families():
    table = GUIDE.read_text().split("## Widget families\n", 1)[1].split("\n## ", 1)[0]
    for line in table.splitlines():
        if line.startswith("| "):
            _, family, names, *_ = line.split("|")
            for name in re.findall(r"`([\w.]+)`", names):
                yield name, family.strip()


def inventory(path, numbered):
    owners = dict(families())
    owner = "FormatChatLine"
    for n, raw in enumerate(path.read_text().splitlines(), 1):
        line = raw.strip()
        if line.startswith("--"):
            continue
        if match := API.match(line):
            owner = match[1] or match[2]
        elif raw.startswith("    local anchors="):
            owner = "CapturePosition"
        elif raw.startswith("    local translations="):
            owner = "NewProfilesPage"
        elif match := HELPER.match(raw):
            owner = HELPERS.get(match[1] or match[2], owner)
        tags = [k for k, pattern in PATTERNS.items() if pattern.search(line)]
        # Retain unclassified constants, including offsets in multiline expressions.
        if not tags and re.search(r"(?<![\w.])\.?\d", line):
            tags.append("number")
        if tags:
            prefix = f"{n:4} " if numbered else ""
            yield f"{prefix}{owners[owner]} · {','.join(tags)} · {line}"


class ClassicRoles(unittest.TestCase):
    def test_families(self):
        entries = list(families())
        methods = [m[1] or m[2] for line in CURRENT.read_text().splitlines() if (m := API.match(line))]
        self.assertCountEqual([name for name, _ in entries], methods)
        for path in (FROZEN, CURRENT):
            covered = {site.partition(" · ")[0] for site in inventory(path, False)}
            self.assertEqual(covered, {family for _, family in entries})

    def test_classic_defaults(self):
        self.assertEqual(sha256(FROZEN.read_bytes()).hexdigest(),
                         "d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43")
        old, new = FROZEN.read_text(), CURRENT.read_text()
        for pattern in (r"palettes\s*=\s*\{.*?\n\}", r"local blockedFace=[^\n]+",
                        r"local (?:gold|cream|mint,violet|tones)\s*=\s*\{[^\n]+",
                        r"rgb = rgb or \{[^\n]+", r"local function ring\(b,shown\).*?\nend",
                        r"local function inheritedStyle\(frame\).*?\nend"):
            baseline = re.findall(pattern, old, re.S)
            self.assertTrue(baseline, pattern)
            self.assertEqual(re.findall(pattern, new, re.S), baseline, pattern)


if __name__ == "__main__":
    if sys.argv[1:] == ["--inventory"]:
        print(*inventory(CURRENT, True), sep="\n")
    elif sys.argv[1:] == ["--changes"]:
        print(*unified_diff(list(inventory(FROZEN, False)), list(inventory(CURRENT, False)),
                            "minor 16", "working tree", n=1, lineterm=""), sep="\n")
    else:
        unittest.main()
