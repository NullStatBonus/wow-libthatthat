"""Evaluate actual library behavior, then demonstrate that code regressions fail."""
import json
from pathlib import Path
from subprocess import PIPE, run
from tempfile import TemporaryDirectory


def verify(path, reject=None):
    trace = run(["luajit", "tests/holdout/observe.lua", path],
                text=True, check=True, stdout=PIPE).stdout.splitlines()
    observed = dict(line.split("\t", 1) for line in trace)
    if len(observed) != len(trace):
        raise SystemExit("Duplicate observation")
    proc = run(["conftest", "test", "--policy", "policy", "--parser", "json",
                "--fail-on-warn", "--output", "json", "-"],
               input=json.dumps(observed), text=True, stdout=PIPE)
    result, = json.loads(proc.stdout)
    failures = [f["msg"] for f in result.get("failures", [])]
    if reject:
        if proc.returncode not in (1, 2) or f"Missing or incorrect {reject} observation" not in failures:
            raise SystemExit(f"Expected policy rejection for {reject}, got {proc.stdout}")
    elif proc.returncode or failures or not result["successes"]:
        raise SystemExit(proc.stdout)
    else:
        print(f"Conftest accepted {len(observed)} independent observations")


original = Path("LibThatThat-1.0.lua")
verify(original)
source = original.read_text()
mutations = {
    "localReply": ('parts[i] = part:gsub("|", "||")', 'parts[i] = part'),
    "logging": ('local line = stamp .. prefix', 'local line = prefix'),
    "home": ('if not host.pageOrder and not reserved.home then', 'if false then'),
    "optional": ('return nil,"Ace3"', 'return true,"Ace3"'),
    "independent": ('if not host.native then', 'if true then'),
    "form": ('if profileRoute(nil,item.bind) or', 'if false or'),
    "versions": ("embedded=pin.minor", "embedded=active or 0"),
    "edge": ("i == 2 and edge or i <= 3", "i <= 3"),
    "layers": ("i == 4 and text or icon", "text"),
    "transactions": ("if not eligible(owner)", "if false"),
    "selection": ("if box:GetText() == text", "if true"),
    "cleanup": ('attempt(view.box.SetText, view.box, "")', 'do end'),
    "effects": ("local stub = _G.LibStub", 'print("leak")\nlocal stub = _G.LibStub'),
}
with TemporaryDirectory(dir=".") as folder:
    path = Path(folder) / original.name
    for field, (before, after) in mutations.items():
        if source.count(before) != 1:
            raise SystemExit(f"Update mutation for {field}")
        path.write_text(source.replace(before, after))
        verify(path, field)
        print("Rejected regression:", field)
