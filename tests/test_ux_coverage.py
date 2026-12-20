"""Qualification references remain verifiable without a consumer checkout or game client."""
import json
import unittest

from foundation.coverage import check


class Coverage(unittest.TestCase):
    def setUp(self):
        self.index = json.loads(check.INDEX.read_text())
        self.audit, self.todo, self.reviews = [
            (check.DOCS / (name + ".md")).read_text() for name in ("audit", "todo", "reviews")]

    def verify(self, ready=False):
        return check.validate(self.index, self.audit, self.todo, self.reviews, ready)

    def test_source_evidence(self):
        self.assertEqual(len(self.verify()["flows"]), 40)

    def test_removed_audit_link(self):
        self.audit = self.audit.replace("[r01a]: ", "")
        self.assertRaisesRegex(ValueError, "Source link UX01", self.verify)

    def test_missing_task_and_milestone(self):
        todo = self.todo
        self.todo = todo.replace("**M1d ·", "")
        self.assertRaisesRegex(ValueError, "M1d", self.verify)
        self.todo = todo.replace("Audit 01, 05–06", "Audit 05–06")
        self.assertRaisesRegex(ValueError, "cross-reference M1", self.verify)

    def test_removed_owner_gate(self):
        self.reviews = self.reviews.replace("**M1 ·", "")
        self.assertRaisesRegex(ValueError, "M1", self.verify)

    def test_approval_cannot_precede_baseline(self):
        self.reviews = self.reviews.replace("**M1 · 20 December 2026.", "**M1 · 1 January 2000.")
        self.assertRaisesRegex(ValueError, "predates baseline", self.verify)

    def test_duplicate_id_or_invented_case(self):
        flow = self.index["flows"][0]
        flow["id"] = "UX02"
        self.assertRaisesRegex(ValueError, "Audit mismatch", self.verify)
        flow["id"] = "UX01"
        flow["checks"][0] += " fabricated"
        self.assertRaisesRegex(ValueError, "Missing or ambiguous case", self.verify)

    def test_no_inferred_pass_or_approval(self):
        self.index["combinedApproval"] = "pending"
        self.assertRaisesRegex(ValueError, "approval pending", self.verify, True)
        self.index.pop("run", None)
        self.index["simulated"] = {"era": "pass", "forever": "pass"}
        self.assertRaisesRegex(ValueError, "Unsupported pass", self.verify)
        self.index["simulated"] = {"era": "unverified"}
        self.assertRaisesRegex(ValueError, "Unsupported pass", self.verify)
        self.index["simulated"]["forever"] = "unverified"
        self.index["native"]["era"] = "pass"
        self.assertRaisesRegex(ValueError, "native evidence", self.verify)

    def test_blank_recipe_or_anonymous_exception(self):
        row = self.index["flows"][0]
        recipe = row["recipe"]
        row["recipe"] = " "
        self.assertRaisesRegex(ValueError, "Blank UX01", self.verify)
        row["recipe"] = recipe
        row["native"] = dict(era="unverified", forever=dict(status="inapplicable", owner=" "))
        self.assertRaisesRegex(ValueError, "Missing native evidence", self.verify)

    def test_changing_the_source_pin_breaks_the_mapping(self):
        pin = self.index["hosts"]["CT"]["original"]
        self.audit = self.audit.replace("/blob/" + pin, "/blob/" + "a" * 40, 1)
        self.assertRaisesRegex(ValueError, "Source revision UX01", self.verify)

    def test_both_clients_must_run_the_named_case(self):
        case = self.index["flows"][0]["checks"][0]
        path, name = case.split("#")
        stats = dict(passed=1, failed=0, level="HIGH", handledErrors=0)
        tests = [dict(client=c, file=path, name=name, ok=True) for c in ("era", "forever")]
        report = dict(ok=True, strict=True, strictFailures=[], skipped=[], passed=2, failed=0,
                      clients=["era", "forever"], confidence=dict(era=stats.copy(), forever=stats), tests=tests,
                      handledErrors={"era": [], "forever": []})
        check.check_report(report, {case})
        self.assertRaisesRegex(ValueError, "UI source", check.check_report, report, {case}, True)
        for client, pin in check.UI_PINS.items():
            report["confidence"][client]["uiSourcePin"] = pin
        check.check_report(report, {case}, True)
        stats["handledErrors"] = 1
        self.assertRaisesRegex(ValueError, "Handled errors", check.check_report, report, {case})
        stats["handledErrors"] = 0
        tests[1]["name"] += " wrong"
        self.assertRaisesRegex(ValueError, "Missing forever", check.check_report, report, {case})


if __name__ == "__main__":
    unittest.main()
