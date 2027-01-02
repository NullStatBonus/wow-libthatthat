"""Every color, font and texture the library paints has a named role in the design contract.

A theme can only restyle what has a name. New paint without a role fails here.
"""
import json
from pathlib import Path
import re
from tempfile import TemporaryDirectory
import unittest

from test_contract import ROOT, SOURCE
from test_minor import LUA, git, minor, published
from test_roles import inventory

CONTRACT = "docs/design-contract.json"
NUMBER = r"(?:[01]?\.\d+|[01](?![.\d]))"
TRIPLE = r"(?<![\w.])" + r",\s*".join([f"({NUMBER})"] * 3)
RGB = re.compile(TRIPLE)
RGBA = re.compile(TRIPLE + rf"(?:,\s*({NUMBER})(?=\s*[,)]))?")
HEX = re.compile(r"(?:\|cff|\")([0-9a-f]{6})(?=%|\"|\|)")
FONT = re.compile(r'"((?:Game|Chat|Number|System)Font\w*)"')
MEDIA = re.compile(r'"(Interface[^"]+|UI\w+|\w+Template)"|\b(134400)\b')
PAINT = re.compile(r"Color|skin\.(?:tone|hex|mark)\(|color\(|SetText\(|Add(?:Double)?Line\(|rgb|\{\s*[01.]")
LABEL = re.compile(r"\blabel\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)")


def paint(source):
    """List each (family, kind, value) the library draws with."""
    found = set()
    with TemporaryDirectory() as tmp:
        path = Path(tmp) / LUA
        path.write_text(source)
        sites = list(inventory(path, False))
    for site in sites:
        family, _, line = site.split(" · ", 2)
        for value in FONT.findall(line):
            found.add((family, "font", value))
        for name, icon in MEDIA.findall(line):
            found.add((family, "media", re.sub(r"[\\/]+", "/", name or icon)))
        for value in HEX.findall(line):
            found.add((family, "color", value))
        text = LABEL.sub("", line)
        if PAINT.search(text):
            # A double tooltip line carries two colors and no opacity.
            for color in (RGB if "AddDoubleLine" in text else RGBA).findall(text):
                found.add((family, "color", " ".join(f"{float(n):g}" for n in color if n)))
    return found


def load(text):
    return json.loads(text)


def keys(contract):
    return {(r["site"], r["kind"], r["value"]) for r in contract["roles"]} | {
        (r["site"], r["kind"], r["value"]) for r in contract["data"]}


def lost(old, new):
    """List frozen roles and sizes that were removed or given another default."""
    gaps = []
    for part, fields in (("roles", ("kind", "group", "value")), ("sizes", ("value",))):
        now = {r["role"]: r for r in new[part]}
        for row in old[part]:
            if any(now.get(row["role"], {}).get(f) != row[f] for f in fields):
                gaps.append(row["role"])
    return gaps


class DesignTests(unittest.TestCase):
    def setUp(self):
        self.contract = load((ROOT / CONTRACT).read_text())

    def test_every_paint_has_a_role(self):
        drawn, named = paint(SOURCE), keys(self.contract)
        self.assertEqual(sorted(drawn - named), [], "Give this paint a role in " + CONTRACT)
        self.assertEqual(sorted(named - drawn), [], "The library no longer draws this")

    def test_roles_are_well_formed(self):
        roles = self.contract["roles"] + self.contract["sizes"]
        names = [r["role"] for r in roles]
        self.assertEqual(sorted({n for n in names if names.count(n) > 1}), [])
        for row in roles:
            self.assertRegex(row["role"], r"^[a-z]+(-[a-z]+)*(\.[a-z]+(-[a-z]+)*)+$")
        for row in self.contract["roles"]:
            self.assertIn(row["group"], self.contract["groups"][row["kind"]], row["role"])
        used = {(r["kind"], r["group"]) for r in self.contract["roles"]}
        declared = {(k, g) for k, groups in self.contract["groups"].items() for g in groups}
        self.assertEqual(declared - used, set(), "Unused groups")

    def test_role_colors_match_the_contract(self):
        table = re.search(r"skin\.roles=\[\[\n\n(.*?)\n\]\]", SOURCE, re.S)[1].splitlines()
        self.assertEqual(table, [f"{r['group']} {r['role']} {r['value']}"
                                 for r in self.contract["roles"] if r["kind"] == "color"])

    def test_sizes_match_the_library(self):
        for row in self.contract["sizes"]:
            with self.subTest(row["role"]):
                self.assertIn(row["source"], SOURCE)
                self.assertIn(f"{row['value']:g}", re.findall(r"[\d.]+", row["source"]))

    def test_defaults_stay(self):
        now = {(kind, value) for _, kind, value in paint(SOURCE)}
        for commit, data in published().items():
            if minor(data) >= 18:
                was = {(kind, value) for _, kind, value in paint(data.decode())}
                self.assertEqual(sorted(was - now), [], f"{commit[:12]} drew these by default")

    def test_frozen_from_the_floor(self):
        status = self.contract["status"]
        self.assertIn(status, ("draft", "frozen"))
        if minor(SOURCE.encode()) >= 19:
            self.assertEqual(status, "frozen", "Role names are permanent from minor 19")
        if git("ls-tree", "--name-only", "origin/main", CONTRACT):
            old = load(git("show", f"origin/main:{CONTRACT}").decode())
            if old["status"] == "frozen":
                self.assertEqual(status, "frozen")
                self.assertEqual(lost(old, self.contract), [], "Frozen roles only grow")

    def test_the_gates_catch_breaks(self):
        named = keys(self.contract)
        anchor = "function lib.FormatChatLine("
        for line in ("f:SetTextColor(.123,.456,.789)", 'f:SetFontObject("GameFontRedHuge")',
                     'f:SetTexture("Interface\\\\Buttons\\\\New")'):
            added = SOURCE.replace(anchor, line + "\n" + anchor)
            self.assertEqual(len(paint(added) - named), 1, line)
        changed = json.loads(json.dumps(self.contract))
        changed["roles"][0]["value"] = "other"
        removed = changed["roles"].pop()
        self.assertEqual(lost(self.contract, changed), [changed["roles"][0]["role"], removed["role"]])
        self.assertEqual(lost(self.contract, self.contract), [])


if __name__ == "__main__":
    unittest.main()
