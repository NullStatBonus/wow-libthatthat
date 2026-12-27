"""Run every addon of the owner with !LTTLatest, the library build under development.

Each addon runs its own CheckThat tests twice: as it ships, and with !LTTLatest loaded first.
A test that passes alone and fails with !LTTLatest is a bug to fix before the release.
Then all addons load together with !LTTLatest and open their windows.

  python3 tests/acceptance.py PROJECTS                 PROJECTS holds the wow-* repositories
  python3 tests/acceptance.py PROJECTS --only KeepThat --ref KeepThat=some-branch

It reads committed files only and never changes a repository. Results go to build/acceptance.
CheckThat needs CT_UI_SOURCE_ERA and CT_UI_SOURCE_FOREVER from level 10 (ct setup --ui-source).
"""
import argparse
import json
import os
from pathlib import Path
from shutil import copytree, rmtree
from subprocess import PIPE, STDOUT, check_output, run
import sys
from tempfile import TemporaryDirectory

CT = os.environ.get("CT", "ct")
LATEST = "!LTTLatest"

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
    if not result.exists():
        result.write_text(json.dumps({"tests": [{"name": None, "client": "both",
                                                 "ok": False, "detail": f"exit {code}: {' '.join(args)}"}]}))
    return 0  # the comparison decides

def results(out):
    found = {}
    for path in sorted(out.glob("*.json")):
        for test in json.loads(path.read_text()).get("tests", []):
            # CheckThat gives a file that it stopped, such as after 300 seconds, one result without a name.
            name = test.get("name") or "UNFINISHED: no test of this file counts"
            found[path.stem, test.get("client"), test.get("file"), name] = test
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

def together(addons, sources, latest, stage, out):
    """Load every addon with !LTTLatest behind one host and run tests/acceptance/together."""
    copytree(latest, stage / LATEST)
    needs = []
    for name, addon in addons.items():
        copytree(sources[name] / name, stage / name)
        depend(stage / name, [LATEST])
        for need, path in addon.get("needs", {}).items():
            copytree(sources[name] / path, stage / need)
            needs.append(need)
    host = stage / "Together"
    host.mkdir()
    listed = "".join(f'{{name="{name}",open="{addon["open"]}",replaces={str("replaces" in addon).lower()}}},' for name, addon in addons.items())
    (host / "Addons.lua").write_text(f"local _,ns=...\nns.addons={{{listed}}}\n")
    from packages import clients
    for flavor, interface in clients.items():
        (host / f"Together_{flavor}.toc").write_text(
            f"## Interface: {interface}\n## Title: Together\n"
            f"## Dependencies: {', '.join([LATEST, *needs, *addons])}\nAddons.lua\n")
    out.mkdir(parents=True)
    result = out / "0.json"
    done = run([CT, "test", str(host), "--tests", "tests/acceptance/together", "--client", "both", "--confidence",
                "--format", "json", "-o", str(result)], stdout=PIPE, stderr=STDOUT, text=True, errors="replace")
    (out / "log.txt").write_text(done.stdout)
    if not result.exists():
        raise SystemExit(f"The addons did not load together. See {out / 'log.txt'}")
    return results(out)

def line(key, test):
    return f"    {key[1]:8} {key[2]}: {key[3]}\n             {(test.get('detail') or '').strip()[:400]}"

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
        latest, sources = staged_latest(tmp / "latest"), {}
        for name, addon in chosen.items():
            repo, ref = args.projects / addon["repo"], refs.get(name, "origin/main")
            commit = check_output(["git", "-C", str(repo), "rev-parse", "--short", ref], text=True).strip()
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
            broken = {k: t for k, t in both.items() if not t["ok"] and alone.get(k, {}).get("ok")}
            missing = [k for k in alone if k not in both]
            missing += [k for k, t in both.items() if not t.get("name")]
            old = {k: t for k, t in alone.items() if not t["ok"]}
            passed = sum(t["ok"] for t in both.values())
            print(f"{'FAIL' if broken or missing else 'ok  '} {name} {ref} {commit}: {passed} of {len(both)} pass with "
                  f"{LATEST}, {len(broken)} new failures, {len(missing)} missing or unfinished, {len(old)} fail alone too", flush=True)
            for title, some in ("new", broken), ("alone too", old):
                for key, test in some.items():
                    print(f"  {title}\n{line(key, test)}")
            for key in missing:
                print(f"  missing or unfinished\n    {key[1]:8} {key[2]}: {key[3]}")
            bad += len(broken) + len(missing)
        groups = {"together": chosen}
        if any("replaces" in addon for addon in chosen.values()):
            groups["together-clean"] = {name: addon for name, addon in chosen.items() if "replaces" not in addon}
        for title, group in groups.items():
            if not group:
                continue
            found = together(group, sources, latest, tmp / title, out / title)
            failed = {k: t for k, t in found.items() if not t["ok"]}
            print(f"{'FAIL' if failed or not found else 'ok  '} {title} ({', '.join(group)}): "
                  f"{len(found) - len(failed)} of {len(found)} pass", flush=True)
            for key, test in failed.items():
                print(line(key, test))
            bad += len(failed) + (not found)
    raise SystemExit(bool(bad))

if __name__ == "__main__":
    main()
