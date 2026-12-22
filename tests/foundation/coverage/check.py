"""Source-only roadmap checks, with optional local replay of both-client CT reports."""
import argparse
from datetime import date, datetime
from hashlib import sha256
import json
from pathlib import Path
import re
from subprocess import check_output

ROOT = Path(__file__).resolve().parents[3]
DOCS = ROOT / "tests/foundation/evidence"
INDEX = DOCS / "coverage.json"
BUILD = ROOT / "build/foundation/q0"
CLIENTS = {"era", "forever"}
SUITES = {"Vendor": "tests/ct", "Warning": "tests/ct", "SettingsFixture": "tests/ace",
          "LTTReleaseCheck": "tests/release", "LTTReleaseCheck-Ace": "tests/release"}


def require(value, message):
    if not value:
        raise ValueError(message)


def one(pattern, source):
    matches = re.findall(pattern, source, re.M)
    require(len(matches) == 1, "Expected exactly one " + pattern)
    return matches[0]


def audit_rows(audit, todo, reviews):
    anchors = re.findall(r"^\[(r\d\d[a-z])\]: (https://github.com/NullStatBonus/wow-[\w-]+/blob/"
                         r"(?:[a-f0-9]{40}|v1\.0\.16)/\S+#L\d+)$", audit, re.M)
    links = dict(anchors)
    sections = re.split(r"^### (\d\d) · (\w+) · (.+)$", audit, flags=re.M)
    require(sections[1::4] == [f"{n:02}" for n in range(1, 41)], "Expected audit IDs 01–40 once in order")
    rows = []
    for n, host, title, body in zip(*(sections[i::4] for i in range(1, 5))):
        kind, marks, tasks, refs = one(r"^\*\*(Prove|Extend|Recover|Retain) · (.+)\*\* · Fixture UX"
                                       + n + r" · Tasks (.*?) · (.+)$", body)
        tasks = tasks.split(", ")
        milestones = list(dict.fromkeys(t[:2] for t in tasks))
        require(marks == " → ".join(f"[{m}](todo.md#{m.lower()})" for m in milestones), "Milestones UX" + n)
        sources = re.findall(r"\[(r" + n + r"[a-z])\]", refs)
        require(sources and all(key in links for key in sources), "Source link UX" + n)
        rows.append(dict(id="UX" + n, host=host, title=title, disposition=kind, tasks=tasks,
                         sources=sources, milestones=milestones, acceptance=one(r"^\*\*Pass\*\* · (.+)$", body)))
    require(sorted(k for row in rows for k in row["sources"]) == sorted(links)
            and len(anchors) == len(links), "Duplicate or unused audit source")
    require("- [x] **B6 ·" in todo, "Missing baseline approval")
    baseline = one(r"^\*\*Approval state\*\* · The owner approved B6 and M1 on (\d+ \w+ \d{4}) ",
                   (DOCS / "baseline.md").read_text())
    baseline_date = datetime.strptime(baseline, "%d %B %Y").date().isoformat()
    for m in ("M1", "M2", "M3", "M4", "M5", "M6"):
        section = one(r"^## " + m + r"\n([\s\S]*?)(?=^## )", todo)
        require(f"- [x] **{m}M ·" in section, "Missing approval " + m)
        stamp = one(r"^\*\*" + m + r" · (.+?)\.\*\* The owner (?:approved|selected) .+", reviews)
        approved = datetime.strptime(stamp, "%d %B %Y").date().isoformat()
        require(approved >= baseline_date, "Approval predates baseline " + m)
        for row in rows:
            if m in row["milestones"]:
                row.setdefault("approvals", {})[m] = approved
        refs = []
        for span in one(r" · Audit ([\d, –]+) ·", section).split(", "):
            bounds = span.split("–")
            refs.extend(f"UX{n:02}" for n in range(int(bounds[0]), int(bounds[-1]) + 1))
        require(refs == [row["id"] for row in rows if m in row["milestones"]], "Audit cross-reference " + m)
        for task in {t for row in rows for t in row["tasks"] if t.startswith(m)}:
            one(r"^- \[[ x]\] \*\*" + task + r" ·", section)
    return rows, links


def cases(index, suite):
    return {c for row in index["flows"] for c in row["checks"] if c.startswith(suite + "/")}


def digest(index, suite):
    values = (row["id"] + "/" + c for row in index["flows"] for c in row["checks"] if c.startswith(suite + "/"))
    return sha256("\n".join(sorted(values)).encode()).hexdigest()


UI_PINS = {"era": "7ad9be457306c17e91c6a4dac64a4c118342c41d",
           "forever": "28a0b3411eda620d36866662e04400b8d27cdd2f"}


def check_report(report, expected, ui_source=False):
    require(report["ok"] is True and report["strict"] is True and not report["strictFailures"]
            and not report["skipped"] and not report["failed"] and len(report["tests"]) == report["passed"]
            and sorted(report["clients"]) == sorted(CLIENTS), "Incomplete strict run")
    stats = {}
    for client in sorted(CLIENTS):
        results = [t for t in report["tests"] if t["client"] == client]
        names = {t["file"] + "#" + t["name"] for t in results if t["ok"] is True}
        confidence = report["confidence"][client]
        require(confidence.get("handledErrors") == 0 and report.get("handledErrors", {}).get(client) == [],
                "Handled errors or missing error report " + client)
        if ui_source:
            require(confidence.get("uiSourcePin") == UI_PINS[client], "UI source mismatch " + client)
        require(len(names) == len(results) == confidence["passed"] and not confidence["failed"],
                "Failed or duplicated result " + client)
        require(expected and expected <= names, f"Missing {client} cases {expected - names}")
        require(confidence["level"] in {"HIGH", "PARTIAL"}, "Missing confidence " + client)
        stats[client] = dict(passed=len(names), confidence=confidence["level"])
        if ui_source:
            stats[client]["uiSourcePin"] = UI_PINS[client]
    return stats


def record(index, pin, operator):
    require(re.fullmatch("[0-9a-f]{40}", pin), "Expected full candidate SHA")
    runtime = check_output(["git", "show", pin + ":LibThatThat-1.0.lua"], cwd=ROOT)
    require(runtime == (ROOT / "LibThatThat-1.0.lua").read_bytes(), "Runtime differs from candidate")
    require(not check_output(["git", "diff", "--name-only", pin, "--", "samples", *set(SUITES.values())],
                             cwd=ROOT), "Samples or tests differ from candidate")
    require(not check_output(["git", "ls-files", "--others", "--exclude-standard", "--", "samples",
                              *set(SUITES.values())], cwd=ROOT), "Candidate has untracked tests or samples")
    run = dict(candidate=pin, runtime=sha256(runtime).hexdigest(), operator=operator, reports={})
    for host, suite in SUITES.items():
        raw = (BUILD / pin / (host + ".json")).read_bytes()
        doc = json.loads(raw)
        require(doc["suite"] == suite and doc["candidate"] == pin and doc["runtime"] == run["runtime"],
                "Candidate mismatch " + host)
        report = doc["report"]
        for key, val in (("builds", report["builds"]), ("locale", doc["locale"]), ("harness", doc["harness"])):
            require(run.setdefault(key, val) == val, "Mixed " + key)
        expected = cases(index, suite)
        run["reports"][host] = dict(date=doc["date"], sha256=sha256(raw).hexdigest(), mapped=digest(index, suite),
                                     **check_report(report, expected, host in {"SettingsFixture", "LTTReleaseCheck-Ace"}))
    return run


def validate(index, audit, todo, reviews, ready=False):
    rows, links = audit_rows(audit, todo, reviews)
    require(index["release"] == one(r"^\*\*Target ([\d.]+) ·", todo), "Wrong release")
    require(set(index["hosts"]) == {row["host"] for row in rows}, "Missing host")
    for host, source in index["hosts"].items():
        require(source["original"] == one(r"\[" + host + r" · \w+\]\(.+?/tree/(\w{40})/", audit)
                and re.fullmatch("[a-f0-9]{40}", source["current"]) and source["delta"].strip(), "Host " + host)
    require(len(index["flows"]) == len(rows), "Missing or extra finding")
    require(index["native"] == dict.fromkeys(CLIENTS, "unverified"), "Record native evidence per finding")
    for row, flow in zip(rows, index["flows"]):
        require(set(flow) - {"native"} == {"id", "host", "title", "disposition", "tasks", "sources", "checks",
                                          "recipe", "remove", "risk"}, "Unexpected or missing field " + row["id"])
        require(all(row[k] == flow[k] for k in ("id", "host", "title", "disposition", "tasks", "sources")),
                "Audit mismatch " + row["id"])
        require(all(flow[k].strip() for k in ("recipe", "remove", "risk")), "Blank " + row["id"])
        require(flow["checks"] and len(set(flow["checks"])) == len(flow["checks"]), "Cases " + row["id"])
        row["tests"] = {}
        for case in flow["checks"]:
            path, title = case.split("#", 1)
            require(re.fullmatch(r"tests/(ct|ace|release)/test_\w+\.lua", path), "Unknown suite " + path)
            lines = (ROOT / path).read_text().splitlines()
            found = [n for n, line in enumerate(lines, 1) if line.startswith(f'ct.test("{title}",')]
            require(len(found) == 1, "Missing or ambiguous case " + case)
            row["tests"][case] = f"{path}#L{found[0]}"
        row.update(flow)
        row["links"] = [links[key] for key in row["sources"]]
        original = index["hosts"][row["host"]]["original"]
        require(all(f"/blob/{original}/" in link or "/wow-libthatthat/blob/v1.0.16/" in link
                    for link in row["links"]), "Source revision " + row["id"])
        row["native"] = flow.get("native", index["native"])
        require(set(row["native"]) == CLIENTS, "Missing native status")
        for result in row["native"].values():
            if result == "unverified":
                continue
            require(isinstance(result, dict) and result["status"] in ("pass", "fail", "inapplicable")
                    and result["owner"].strip() and re.fullmatch(r"[\w-]+\.md", result["evidence"])
                    and (DOCS / result["evidence"]).is_file(), "Missing native evidence")
            require(not ready or result["status"] != "fail", "Unresolved native failure " + row["id"])
            date.fromisoformat(result["date"])
            if result["status"] != "inapplicable":
                require(result["build"].strip() and result["locale"].strip()
                        and result["candidate"] == index["run"]["candidate"], "Missing native build or candidate")
            if result["status"] == "inapplicable":
                require(result["reason"].strip(), "Missing native exception reason")
    run = index.get("run")
    require(index["simulated"] == dict.fromkeys(CLIENTS, "pass" if run else "unverified"), "Unsupported pass")
    if run:
        require(run["operator"].strip() and run["harness"].strip() and re.fullmatch("[a-f0-9]{40}", run["candidate"])
                and re.fullmatch("[a-f0-9]{64}", run["runtime"]) and set(run["reports"]) == set(SUITES),
                "Incomplete capture metadata")
        for key in ("builds", "locale"):
            require(set(run[key]) == CLIENTS and all(v.strip() for v in run[key].values()), "Missing " + key)
        for host, suite in SUITES.items():
            report = run["reports"][host]
            date.fromisoformat(report["date"])
            require(re.fullmatch("[a-f0-9]{64}", report["sha256"]) and report["mapped"] == digest(index, suite)
                    and all(report[c]["passed"] >= len(cases(index, suite)) and report[c]["confidence"] in {"HIGH", "PARTIAL"}
                            for c in CLIENTS), "Missing or stale result " + host)
    if ready or index["combinedApproval"] != "pending":
        require(run and index["combinedApproval"] == "approved", "Combined approval pending")
        stamp, pin = one(r"^\*\*Qualification · (.+?)\.\*\* The owner approved the combined review for `([a-f0-9]+)`\.", reviews)
        require(len(pin) >= 7 and run["candidate"].startswith(pin), "Approval candidate mismatch")
        accepted = datetime.strptime(stamp, "%d %B %Y").date().isoformat()
        require(all(accepted >= r["date"] for r in run["reports"].values()), "Approval predates capture")
        for row in rows:
            row["signOff"] = accepted
    if run:
        for row in rows:
            row["reports"] = [f"build/foundation/q0/{run['candidate']}/{host}.json"
                              for host, suite in SUITES.items() if any(t.startswith(suite + "/") for t in row["checks"])]
    return dict(index, flows=rows)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--record", metavar="OPERATOR")
    parser.add_argument("--candidate", help="Full SHA of a captured candidate before documentation-only commits")
    parser.add_argument("--ready", action="store_true", help="Replay reports and require dated combined approval")
    args = parser.parse_args()
    data = json.loads(INDEX.read_text())
    if args.candidate and args.record is None:
        parser.error("--candidate requires --record")
    if args.record is not None:
        pin = args.candidate or check_output(["git", "rev-parse", "HEAD"], text=True, cwd=ROOT).strip()
        data["run"] = record(data, pin, args.record)
        data["simulated"] = {"era": "pass", "forever": "pass"}
        data["combinedApproval"] = "pending"
    expanded = validate(data, *((DOCS / (name + ".md")).read_text() for name in ("audit", "todo", "reviews")), args.ready)
    if args.ready:
        run = data["run"]
        require(run == record(data, run["candidate"], run["operator"]), "Report digest mismatch")
    if args.record is not None:
        INDEX.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    BUILD.mkdir(parents=True, exist_ok=True)
    (BUILD / "index.json").write_text(json.dumps(expanded, ensure_ascii=False, indent=2) + "\n")
    print("UX01–40", data["simulated"], "combined review", data["combinedApproval"])
