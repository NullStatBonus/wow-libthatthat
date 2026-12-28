"""Run every addon of the owner with !LTTLatest, the library build under development.

Each addon runs its own CheckThat tests twice: as it ships, and with !LTTLatest loaded first.
A test that passes alone and fails with !LTTLatest is a bug to fix before the release.
Then all addons load together with !LTTLatest and open their windows, and every settings page must follow
docs/SETTINGS-STANDARD.md. First, planted faults prove that this check still finds what it looks for.

  python3 tests/acceptance.py PROJECTS                 PROJECTS holds the wow-* repositories
  python3 tests/acceptance.py PROJECTS --only KeepThat --ref KeepThat=some-branch

It reads committed files only and never changes a repository. Results go to build/acceptance.
CheckThat needs CT_UI_SOURCE_ERA and CT_UI_SOURCE_FOREVER from level 10 (ct setup --ui-source).
"""
import argparse
import json
import os
from pathlib import Path
import re
from shutil import copy, copytree, rmtree
from subprocess import PIPE, STDOUT, check_output, run
import sys
from tempfile import TemporaryDirectory

CT = os.environ.get("CT", "ct")
LATEST = "!LTTLatest"
STANDARD = Path("tests/acceptance/standard")

def depend(folder, names):
    """Add optional dependencies to every TOC of an addon."""
    for toc in folder.glob("*.toc"):
        lines = toc.read_text().splitlines()
        at = next((i for i, line in enumerate(lines) if line.lower().startswith("## optionaldeps:")), None)
        have = [] if at is None else [name.strip() for name in lines[at].split(":", 1)[1].split(",")]
        line = "## OptionalDeps: " + ", ".join([name for name in names if name not in have] + have)
        if at is None:
            lines.insert(1, line)
        else:
            lines[at] = line
        toc.write_text("\n".join(lines) + "\n")

def as_ct(args):
    """Stand in for ct while an addon's own make target runs: keep the results of each test run."""
    CT = os.environ["LTT_ACCEPTANCE_CT"]  # make exports its own CT, which is this script
    if args[:1] != ["test"]:
        return run([CT, *args]).returncode
    out, latest = Path(os.environ["LTT_ACCEPTANCE_OUT"]), os.environ.get("LTT_ACCEPTANCE_LATEST")
    if latest:
        folder = Path(args[1]).resolve()
        if not (folder.parent / LATEST).exists():
            copytree(latest, folder.parent / LATEST)
            # Its chat line at login is a real message, and an addon's tests count those.
            script = folder.parent / LATEST / "Latest.lua"
            script.write_text("local function print() end\n" + script.read_text())
        depend(folder, [LATEST])
    result = out / f"{len(list(out.glob('*.json')))}.json"
    code = run([CT, *args, "--confidence", "--format", "json", "-o", str(result)]).returncode
    kept = json.loads(result.read_text()) if result.exists() else {"tests": []}
    if code and all(test["ok"] for test in kept.get("tests", [])):  # it stopped without saying which test
        kept.setdefault("tests", []).append({"name": None, "client": "both", "ok": False, "detail": f"exit {code}: {' '.join(args)}"})
        result.write_text(json.dumps(kept))
    return 0  # the comparison decides

def results(out):
    found = {}
    for path in sorted(out.glob("*.json")):
        for test in json.loads(path.read_text()).get("tests", []):
            # CheckThat gives a file that it stopped, such as after 300 seconds, one result without a name.
            name = test.get("name") or "UNFINISHED: no test of this file counts"
            key = path.stem, test.get("client"), test.get("file"), name
            if key not in found or found[key]["ok"]:  # of two tests with one name, a failure stays
                found[key] = test
    return found

def export(repo, ref, to, untracked=()):
    to.mkdir(parents=True)
    archive = check_output(["git", "-C", str(repo), "archive", ref])
    run(["tar", "x", "-C", str(to)], input=archive, check=True)
    for pattern in untracked:  # libraries that the tests download and git leaves out
        for path in repo.glob(pattern):
            copytree(path, to / path.relative_to(repo))

def staged_latest(root):
    sys.path.insert(0, "tests")
    import pair
    new = Path(pair.LUA).read_bytes()
    build = check_output(["git", "describe", "--always", "--dirty"], text=True).strip()
    pair.stage(root, new, new, build)
    rmtree(root / "LTTPrior")
    return root / LATEST

def own_tests(name, source, out, latest):
    env = {**os.environ, "LTT_ACCEPTANCE_CT": CT, "LTT_ACCEPTANCE_OUT": str(out), "LTT_ACCEPTANCE_LATEST": str(latest or "")}
    out.mkdir(parents=True)
    done = run(["make", "test-ct", f"CT={Path('tests/acceptance/ct').resolve()}"], cwd=source, env=env,
               stdout=PIPE, stderr=STDOUT, text=True, errors="replace")
    (out / "log.txt").write_text(done.stdout)
    if done.returncode or not list(out.glob("*.json")):
        print(f"FAIL {name}: make test-ct did not run. See {out / 'log.txt'}", flush=True)
        return None
    return results(out)

def lua(value):
    """Write a JSON value as Lua."""
    if isinstance(value, dict):
        return "{" + ",".join(f"[{lua(key)}]={lua(item)}" for key, item in value.items()) + "}"
    if isinstance(value, list):
        return "{" + ",".join(map(lua, value)) + "}"
    return json.dumps(value, ensure_ascii=False)

def host(stage, title, needs, files):
    """Make a small addon that loads after the others and holds the parts of a check."""
    from packages import clients
    folder = stage / title
    folder.mkdir()
    for flavor, interface in clients.items():
        (folder / f"{title}_{flavor}.toc").write_text(
            f"## Interface: {interface}\n## Title: {title}\n## Dependencies: {', '.join(needs)}\n" + "\n".join(files) + "\n")
    return folder

def record(latest, stage):
    """Copy !LTTLatest and let it keep what each addon asks it to show."""
    copytree(latest, stage / LATEST)
    copy(STANDARD / "Record.lua", stage / LATEST)
    tocs = list((stage / LATEST).glob("*.toc"))
    for toc in tocs:
        lines = toc.read_text().splitlines()
        at = next(i for i, line in enumerate(lines) if line.replace("\\", "/").endswith("LibThatThat-1.0.lua"))
        toc.write_text("\n".join(lines[:at + 1] + ["Record.lua"] + lines[at + 1:]) + "\n")

def run_host(folder, tests, out, wanted, level=None):
    """Run tests against a host on both clients. Every wanted test must have a result."""
    out.mkdir(parents=True)
    result = out / "0.json"
    done = run([CT, "test", str(folder), "--tests", str(tests), "--client", "both", "--confidence",
                "--format", "json", "-o", str(result)], stdout=PIPE, stderr=STDOUT, text=True, errors="replace",
               env={**os.environ, "CT_TEST_LEVEL": level or os.environ["CT_TEST_LEVEL"]})
    (out / "log.txt").write_text(done.stdout)
    if not result.exists():
        raise SystemExit(f"The addons did not load together. See {out / 'log.txt'}")
    found = results(out)
    sure = json.loads(result.read_text()).get("confidence", {})
    for client in ("era", "forever"):
        level = sure.get(client, {}).get("level")
        if level != "HIGH" and all(test["ok"] for key, test in found.items() if key[1] == client):
            found["0", client, "confidence", "the simulator is sure of its answers"] = {"ok": False, "detail": f"confidence {level}"}
        for name in wanted:
            if not any(key[1] == client and key[3] == name for key in found):
                found["0", client, "missing", name] = {"ok": False, "detail": "This test did not run."}
    return found

def faults():
    """The faults that the fixture can plant. Each one needs a test that finds it."""
    return sorted(set(re.findall(r'\bis\("([^"]+)"\)', (STANDARD / "Fixture.lua").read_text())))

def window_faults():
    return re.findall(r'^    \{"([^"]+)",', (STANDARD / "tests/test_windows.lua").read_text(), re.M)

def knows_level(folder):
    """An older CheckThat ignores CT_TEST_LEVEL and runs at its own level. A newer one refuses level 1."""
    done = run([CT, "test", str(folder), "--tests", str(STANDARD / "tests"), "--client", "era"], stdout=PIPE, stderr=STDOUT,
               text=True, errors="replace", env={**os.environ, "CT_TEST_LEVEL": "1"})
    return "CT_TEST_LEVEL must be" in done.stdout

def check_standard(latest, stage, out):
    """Prove that the settings check finds each planted fault before it judges an addon."""
    record(latest, stage)
    folder = host(stage, "StandardCheck", [LATEST], ["Standard.lua", "Commands.lua", "Windows.lua", "Fixture.lua"])
    for name in ("Standard.lua", "Commands.lua", "Windows.lua", "Fixture.lua"):
        copy(STANDARD / name, folder)
    return run_host(folder, STANDARD / "tests", out,
                    ["standard/no difference in an addon that follows it", "standard/no difference in commands that follow it",
                     "windows/no difference in a window that follows it", *(f"standard/finds {name}" for name in faults()),
                     *(f"windows/finds {name}" for name in window_faults())],
                    "9")  # they prove the rules, and Blizzard's own UI code of level 10 makes each test ten times slower

def together(addons, sources, latest, stage, out):
    """Load every addon with !LTTLatest behind one host and run tests/acceptance/together."""
    record(latest, stage)
    needs = []
    for name, addon in addons.items():
        copytree(sources[name] / name, stage / name)
        depend(stage / name, [LATEST])
        for need, path in addon.get("needs", {}).items():
            copytree(sources[name] / path, stage / need)
            needs.append(need)
    folder = host(stage, "Together", [LATEST, *needs, *addons], ["Addons.lua", "Standard.lua", "Commands.lua", "Windows.lua", "Player.lua"])
    for name in ("Standard.lua", "Commands.lua", "Windows.lua", "Player.lua"):
        copy(STANDARD / name, folder)
    listed = [{"name": name, "open": addon["open"], "settings": addon["settings"], "title": addon["title"],
               "replaces": "replaces" in addon, **addon["standard"]} for name, addon in addons.items()]
    (folder / "Addons.lua").write_text(f"local _,ns=...\nns.addons={lua(listed)}\n")
    # CheckThat stops a file after 300 seconds, so each addon gets its own.
    tests = stage / "tests"
    tests.mkdir()
    for path in Path("tests/acceptance/together").glob("*.lua"):
        text = path.read_text()
        if "CheckThat" in addons:  # without this option the tests get a stand-in and not the real addon
            text, count = re.subn(r'^(.*\bct\.test\(.*),function\(ctx\)', r'\1,{checkThat="installed"},function(ctx)', text, flags=re.M)
            assert count == text.count("ct.test("), f"{path.name}: a test does not load the real CheckThat"
        names = re.search(r'ipairs\(\{("[^}]*)\}\)', text)
        for name in addons if names else [None]:
            (tests / (f"{path.stem}_{name}.lua" if name else path.name)).write_text(
                text.replace(names.group(1), f'"{name}"') if name else text)
    return run_host(folder, tests, out, [f"{name} {what}" for name in addons for what in (
        "follows the settings standard", "follows the commands standard", "changes the theme of every addon",
        "shows its notices like the others", "follows the window standard", "keeps every changed setting")]
                    + ["the windows that show at login follow the window standard"])

def line(key, test):
    return f"    {key[1]:8} {key[2]}: {key[3]}\n             {(test.get('detail') or '').strip()}"

def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("projects", type=Path)
    parser.add_argument("--only", action="append", default=[], help="test only this addon (repeatable)")
    parser.add_argument("--ref", action="append", default=[], metavar="ADDON=REF", help="default: origin/main")
    parser.add_argument("--level", default="11", help="offline level for tests that name none")
    parser.add_argument("--out", type=Path, default=Path("build/acceptance"))
    parser.add_argument("--together-only", action="store_true")
    args = parser.parse_args()
    os.environ["CT_TEST_LEVEL"] = args.level
    addons = json.loads(Path("tests/acceptance/addons.json").read_text())
    refs = dict(item.split("=", 1) for item in args.ref)
    unknown = (set(args.only) | set(refs)) - set(addons)
    if unknown:
        parser.error(f"Unknown addon: {', '.join(sorted(unknown))}")
    chosen = {name: addon for name, addon in addons.items() if not args.only or name in args.only}
    out = args.out.resolve()
    rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)
    bad = 0
    with TemporaryDirectory(prefix="ltt-acceptance-") as tmp:
        tmp = Path(tmp).resolve()
        (tmp / "level").mkdir()
        if not knows_level(host(tmp / "level", "LevelCheck", [], [])):
            raise SystemExit(f"This CheckThat ignores the offline level {args.level}. Use a newer one: CT=/path/to/ct")
        latest, sources = staged_latest(tmp / "latest"), {}
        for name, addon in chosen.items():
            repo, ref = args.projects / addon["repo"], refs.get(name, "origin/main")
            commit = check_output(["git", "-C", str(repo), "rev-parse", "--short", ref], text=True).strip()
            print(f"{name} {ref} {commit}", flush=True)
            sources[name] = tmp / "with" / name
            export(repo, ref, sources[name], addon.get("untracked", ()))
            if args.together_only:
                if addon.get("needs"):
                    run(["make", "stage"], cwd=sources[name], check=True)
                continue
            export(repo, ref, tmp / "alone" / name, addon.get("untracked", ()))
            alone = own_tests(name, tmp / "alone" / name, out / name / "alone", None)
            both = own_tests(name, sources[name], out / name / "with", latest)
            if alone is None or both is None:
                bad += 1
                continue
            broken = {k: t for k, t in both.items() if not t["ok"] and alone.get(k, {"ok": True})["ok"]}
            missing = [k for k in alone if k not in both]
            missing += [k for k, t in both.items() if not t.get("name")]
            missing += [("", client, "", "no test ran") for client in ("era", "forever") if not any(k[1] == client for k in both)]
            old = {k: t for k, t in alone.items() if not t["ok"]}
            passed = sum(t["ok"] for t in both.values())
            print(f"{'FAIL' if broken or missing or not passed else 'ok  '} {name} {ref} {commit}: {passed} of {len(both)} pass with "
                  f"{LATEST}, {len(broken)} new failures, {len(missing)} missing or unfinished, {len(old)} fail alone too", flush=True)
            for title, some in ("new", broken), ("alone too", old):
                for key, test in some.items():
                    print(f"  {title}\n{line(key, test)}")
            for key in missing:
                print(f"  missing or unfinished\n    {key[1]:8} {key[2]}: {key[3]}")
            bad += len(broken) + len(missing) + (not passed)
        groups = {"together": chosen}
        if any("replaces" in addon for addon in chosen.values()):
            groups["together-clean"] = {name: addon for name, addon in chosen.items() if "replaces" not in addon}
        for title, group in {"standard-check": {}, **groups}.items():
            if title == "standard-check":
                (tmp / title).mkdir()
                found = check_standard(latest, tmp / title, out / title)
            elif not group:
                continue
            else:
                found = together(group, sources, latest, tmp / title, out / title)
            failed = {k: t for k, t in found.items() if not t["ok"]}
            print(f"{'FAIL' if failed or not found else 'ok  '} {title} ({', '.join(group)}): "
                  f"{len(found) - len(failed)} of {len(found)} pass", flush=True)
            for key, test in failed.items():
                print(line(key, test))
            bad += len(failed) + (not found)
    partial = args.only or args.together_only or args.level != "11"
    print(f"{'FAIL' if bad else 'ok  '} {'PARTIAL: does not count for a release' if partial else 'FULL'} at level {args.level}")
    raise SystemExit(bool(bad))

if __name__ == "__main__":
    main()
