"""Run the communication contracts against real, unmodified host scripts."""
import json
import os
from collections import Counter
from pathlib import Path
from shutil import copyfile, copytree
from subprocess import check_output, run
from tempfile import TemporaryDirectory

from packages import clients

FIXTURES = Path("tests/communications")
KT, ST, CV, DDT, CT = "KeepThat", "SellThat", "ClosestVendor", "DontDoThat", "CheckThat"
CHECKTHAT = ("checkthat", "0463d7ce929e0216084e0ee798d174b4da5d78a6")  # v1.9.0
KEEPTHAT = ("keepthat", "cbccea520e08671c89cc196c48b814da63c1770e")


def extract(projects, pin, dest, *paths):
    repo, sha = pin
    source = projects / ("wow-" + repo)
    print("Consumer input", repo, sha, flush=True)
    archive = check_output(["git", "-C", source, "archive", sha, *paths])
    run(["tar", "-xf", "-", "-C", dest], input=archive, check=True)


def stage(projects, base, pins, cli):
    for name, pin in pins.items():
        dest = base / ("wow-" + pin[0])
        dest.mkdir()
        paths = [name] if name == CT else [name, "plans", "openspec/specs"]
        extract(projects, pin, dest, *paths)
        plans = sorted((dest / "plans").glob("*.yaml"))
        expected = {KT: 4, CV: 2, DDT: 2, ST: 2, CT: 0}
        if len(plans) != expected[name]:
            raise SystemExit(f"Review evidence plan coverage for {name}: {plans}")
        for plan in plans:
            for action in ("validate", "lines"):
                run([cli, action, plan, "--strict", "--addon-src", dest / name], check=True)
        (dest / name).rename(base / name)


def exercise(base, cli, order, suites):
    # Each load order has its own sibling directory. An omitted addon cannot
    # be discovered even if the invoking developer has it installed locally.
    with TemporaryDirectory(dir=base) as temp:
        root = Path(temp)
        # The simulator treats a dependency named CheckThat as the API stub.
        # Make the real CheckThat player addon the root when testing its UI.
        runner = root / (CT if CT in order else "Comms")
        for name in order:
            host = root / name
            copytree(base / name, host)
            (host / "Observe.lua").write_text(
                "local name,ns=...\nLTTObserved=LTTObserved or {}\n"
                "LTTObserved[name]=ns\nLTTObserved[#LTTObserved+1]=name\n")
            for toc in host.glob("*.toc"):
                with toc.open("a") as out:
                    out.write("\nObserve.lua\n")
        runner.mkdir(exist_ok=True)
        deps = [name for name in order if name != CT]
        if "orders" in suites:
            # Install the game boundary before either host binds its hooks.
            game = root / "MerchantFixture"
            game.mkdir()
            (game / "Game.lua").write_text(
                "function BuyMerchantItem(...) return LTTGamePurchase(...) end\n")
            for client, interface in clients.items():
                (game / f"MerchantFixture_{client}.toc").write_text(
                    f"## Interface: {interface}\nGame.lua\n")
            deps.insert(0, game.name)
        for client, interface in clients.items():
            toc = runner / f"{runner.name}_{client}.toc"
            with toc.open("a") as out:
                if CT not in order:
                    out.write(f"## Interface: {interface}\n")
                if deps:
                    out.write(f"## Dependencies: {', '.join(deps)}\n")
                out.write("Order.lua\n")
        (runner / "Order.lua").write_text(
            'local _,ns=...\nns.order={' + ','.join(json.dumps(n) for n in order) + '}\n'
            'assert(table.concat(LTTObserved,",")==table.concat(ns.order,","),"wrong addon load order")\n')
        tests = runner / "tests"
        tests.mkdir()
        for helper in FIXTURES.glob("*.lua"):
            if not helper.name.startswith("test_"):
                copyfile(helper, tests / helper.name)
        for suite in suites:
            script = "test_" + suite + ".lua"
            copyfile(FIXTURES / script, tests / script)
        report = root / "report.json"
        print("Communication case", order, suites, flush=True)
        proc = run([cli, "test", runner, "--no-optional-deps", "--client", "both",
                    "--confidence", "--format", "json", "-o", report])
        data = json.loads(report.read_text())
        if proc.returncode or not data["ok"] or data["skipped"]:
            for case in data["tests"]:
                if not case["ok"]:
                    print(case["client"], case["name"], case["detail"][:1000])
            raise SystemExit(f"Failed or skipped communication cases for {order}: {suites}")
        expected = {"chat": 1, "api": 6, "orders": 2, "guard": 9, "bundles": 1,
                    "sales": 2, "protected": 3, "settlement": 2, "amounts": 1, "layout": 1,
                    "scope": 1, "preview": 1}
        total = sum(expected[s] for s in suites)
        for client in ("era", "forever"):
            if data["confidence"][client]["passed"] != total:
                raise SystemExit(f"Incomplete {client} communication suite: {suites}")
        counts = Counter(t["name"].split(":")[0] if t["name"].startswith("REPRO ")
                         else "checks" for t in data["tests"])
        for suite, defect, cases in (("guard", "DDT #121", 4), ("bundles", "CV #115", 1),
                                     ("protected", "ST #102", 2)):
            if counts["REPRO " + defect] != (2 * cases if suite in suites else 0):
                raise SystemExit(f"Review the expected reproductions for {defect}")
        return counts


def verify(projects, pins, public, require_parity):
    cli = os.environ.get("CT", "ct")
    inputs = {**pins, KT: KEEPTHAT, CT: CHECKTHAT}
    if public:
        del inputs[ST]
    with TemporaryDirectory(dir=".") as temp:
        base = Path(temp)
        stage(projects, base, inputs, cli)
        older = base / "legacy"
        older.mkdir()
        extract(projects, pins[KT], older, KT)
        results = exercise(older, cli, [KT], ["chat"])
        for name in inputs:
            suites = ["chat"] if name == CT else ["chat", "api", "scope", "preview"]
            if name in (KT, ST):
                suites.append("amounts")
            results.update(exercise(base, cli, [name], suites))
        players = [name for name in (CV, DDT, KT, ST) if name in inputs]
        for order in (players, players[::-1]):
            results.update(exercise(base, cli, [*order, CT], ["chat", "amounts"]))
            for absent in [None, *players]:
                present = [name for name in order if name != absent]
                suites = ["orders"]
                if absent is None:
                    suites.append("layout")
                if DDT in present:
                    suites.append("guard")
                    if CV in present:
                        suites.append("bundles")
                if ST in present:
                    suites.extend(["sales", "settlement"])
                    if KT in present:
                        suites.append("protected")
                results.update(exercise(base, cli, present, suites))
        summary = [f"Communication baseline checks: {results.pop('checks')}"]
        for defect, count in sorted(results.items()):
            summary.append(f"{defect}: {count} known failures reproduced across both clients")
        print("\n".join(summary), flush=True)
        if os.environ.get("GITHUB_STEP_SUMMARY"):
            with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as out:
                out.write("### Pinned consumer observations\n\n")
                out.writelines(f"- {line}\n" for line in summary)
        if require_parity and results:
            raise SystemExit("Known consumer defects still reproduce")
