"""Keep the upgrade cases, their planted bugs and the in-game plan together."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
PLAN = (ROOT / "plans/ltt-pair.yaml").read_text()
CASES = re.findall(r'(?m)^case\("(\w+)"', (ROOT / "tests/pair/Cases.lua").read_text())
FAULTS = json.loads((ROOT / "tests/pair/faults.json").read_text())


class PairTests(unittest.TestCase):
    def test_every_case_can_fail(self):
        proven = {key.split(".")[1] for key in FAULTS if key.split(".")[0] in ("candidate", "following")}
        self.assertEqual(proven, set(CASES), "Plant a bug in tests/pair/faults.json for each case")

    def test_every_player_check_can_fail(self):
        checks = set(re.findall(r"key: (\w+\.\w+), op", PLAN))
        player = {key for key in checks if key.split(".")[0] not in ("candidate", "following", "entry")}
        # A broken library cannot fake a fresh start. Only the plan gate can test that one.
        self.assertLessEqual(player - {"fresh"} | {"upgrade"}, set(FAULTS))

    def test_the_plan_names_this_minor(self):
        minor = re.search(r'NewLibrary\("LibThatThat-1\.0", (\d+)\)', (ROOT / "LibThatThat-1.0.lua").read_text())[1]
        self.assertIn(f"key: version, op: ge, value: {minor},", PLAN)

    def test_the_plan_runs_every_case(self):
        for stage in ("candidate", "following"):
            called = re.findall(rf"entry: {stage}, args: \[(\w+)\]", PLAN)
            judged = re.findall(rf"key: {stage}\.(\w+), op: eq, value: ok", PLAN)
            self.assertEqual(sorted(called), sorted(CASES), f"{stage} calls in plans/ltt-pair.yaml")
            self.assertEqual(sorted(judged), sorted(CASES), f"{stage} assertions in plans/ltt-pair.yaml")


if __name__ == "__main__":
    unittest.main()
