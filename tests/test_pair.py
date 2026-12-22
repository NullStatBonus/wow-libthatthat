"""Keep the upgrade cases, their planted bugs and the in-game plan together."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
PLAN = (ROOT / "plans/ltt-pair.yaml").read_text()
CASES = dict(re.findall(r'(?m)^case\("(\w+)",(\d+)', (ROOT / "tests/pair/Cases.lua").read_text()))
FAULTS = {name.split("/")[0] for name in json.loads((ROOT / "tests/pair/faults.json").read_text())}
# The cards of the plan, in order. Change this list only with the plan and the offline walk.
CARDS = ["build", "login", "older", "following", "front", "escape", "shift", "look", "reload", "errors"]


class PairTests(unittest.TestCase):
    def test_every_case_can_fail(self):
        self.assertEqual({key.split(".")[1] for key in FAULTS if re.match("(upgrading|following)[.]", key)} - {"window"},
                         set(CASES), "Plant a bug in tests/pair/faults.json for each case")

    def test_every_player_check_can_fail(self):
        self.assertLessEqual({"upgrading.window", "older.click", "front.click", "escape.order", "shift.draws"}, FAULTS)

    def test_the_plan_keeps_every_card(self):
        self.assertEqual(re.findall(r"(?m)^  - id: pair\.(\w+)$", PLAN), CARDS)

    def test_the_plan_names_this_minor(self):
        minor = re.search(r'NewLibrary\("LibThatThat-1\.0", (\d+)\)', (ROOT / "LibThatThat-1.0.lua").read_text())[1]
        self.assertIn(f"key: version, op: ge, value: {minor},", PLAN)

    def test_the_plan_runs_every_case(self):
        for entry, stage, extra in (("login", "upgrading", {"window": "18"}), ("following", "following", {})):
            wanted = {**CASES, **extra}
            self.assertEqual(sorted(re.findall(rf"entry: {entry}, args: \[(\w+)\]", PLAN)), sorted(wanted))
            judged = dict(re.findall(rf"key: {stage}\.(\w+), op: (.+?), label", PLAN))
            for name, first in wanted.items():
                # A prior release before that minor cannot promise the behavior at login.
                skips = stage == "upgrading" and int(first) > 18
                self.assertEqual(judged.get(name), f"in, value: [ok, before {first}]" if skips else "eq, value: ok",
                                 f"{stage}.{name} in plans/ltt-pair.yaml")


if __name__ == "__main__":
    unittest.main()
