"""The settings check covers every addon of the owner and proves each of its rules."""
import json
from pathlib import Path
import re
import unittest

import acceptance

ADDONS = {"AttuneEndgame", "CheckThat", "ClosestVendor", "DontDoThat", "KeepThat", "MissedThat", "SellThat"}
STANDARD = Path("tests/acceptance/standard")
PLANTED = "\n".join(path.read_text() for path in sorted((STANDARD / "tests").glob("test_*.lua")))
WINDOWS = (STANDARD / "tests/test_windows.lua").read_text()
KEYS = {"pages", "era", "overview", "sound", "minimap", "topicHelp", "notices", "noticesOnly", "noReport",
        "custom", "enable", "looks", "plain", "command", "commands", "logWindow"}
# Rules that a sample addon cannot break, because the library itself would have to fail.
UNPLANTED = {"does not open"}


def planted(rule, faults):
    """Does the expected text of a planted fault quote this part of a rule?"""
    return any(rule in fault or fault in rule for fault in faults)


class Acceptance(unittest.TestCase):
    def test_every_addon_names_its_pages(self):
        addons = json.loads(Path("tests/acceptance/addons.json").read_text())
        self.assertLessEqual(ADDONS, set(addons))
        tests = [Path(f"tests/acceptance/together/test_{name}.lua").read_text() for name in ("standard", "commands", "shared_theme")]
        for name, addon in addons.items():
            self.assertTrue(addon["standard"]["pages"], name)
            for text in tests:
                self.assertIn(f'"{name}"', text)

    def test_every_accepted_difference_has_a_reason(self):
        for name, addon in json.loads(Path("tests/acceptance/addons.json").read_text()).items():
            standard = addon["standard"]
            for kind in ("custom", "enable", "looks", "plain"):
                for where, why in standard.get(kind, {}).items():
                    self.assertGreater(len(why), 10, f"{name} {kind} {where}")
            for part in (standard, standard.get("era", {})):
                self.assertLessEqual(set(part), KEYS, name)
                for kind in ("noticesOnly", "noReport", "overview"):
                    if kind in part:
                        self.assertGreater(len(part[kind]), 10, f"{name} {kind}")
            titles = {page["title"] for part in (standard, standard.get("era", {})) for page in part.get("pages", [])}
            for kind in ("custom", "enable", "looks", "plain"):
                for where in standard.get(kind, {}):
                    self.assertIn(where.split(" > ")[0], titles, f"{name} {kind}")

    def test_every_rule_has_a_planted_fault(self):
        found = re.findall(r'^    \{"[^"]+",(.+)\}', PLANTED, re.M)
        found = [text.strip()[1:-1].replace('\\"', '"') for text in found] + re.findall(r'^    \{"[^"]+","([^"]+)"', WINDOWS, re.M)
        missing = []
        for rules in ("Standard.lua", "Commands.lua", "Windows.lua"):
            for line in (STANDARD / rules).read_text().splitlines():
                for call in re.findall(r'\bbad\([^,]+,(.*)', line):
                    parts = [part.strip() for text in re.findall(r'"((?:[^"\\]|\\.)*)"', call)
                             for part in re.split(r'%[sd]', text.replace('\\"', '"')) if len(part.strip()) > 5]
                    if parts and not any(planted(part, found) for part in parts):
                        missing.append(parts[0])
        self.assertEqual(sorted(set(missing) - UNPLANTED), [])

    def test_every_planted_fault_has_a_test(self):
        listed = re.findall(r'^    \{"([^"]+)",', PLANTED.replace(WINDOWS, ""), re.M)
        self.assertEqual(sorted(listed), acceptance.faults())
        self.assertGreaterEqual(len(acceptance.window_faults()), 7)
        self.assertGreaterEqual(len(listed), 192)


if __name__ == "__main__":
    unittest.main()
