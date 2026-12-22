"""The 1.0 contract only grows. Compare this tree with every build on main since the baseline.

The older builds come from Git, so no snapshot can be regenerated to hide a break.
A change that cannot pass belongs in LibThatThat-2.0, which loads beside 1.0.
"""
import re
from subprocess import run
import unittest

from test_contract import ROOT, SKILL, SOURCE, exports, sections
from test_minor import LUA, git, minor, published

BASELINE = 18
FLOOR = 19  # From this minor on, copies share all live state.
API = str((SKILL / "api").relative_to(ROOT))
# Reaches the older copy's registry, so an upgrade can ask it about live claims.
ADOPTS = {"previous"}
# State that a newer copy cannot see. It must be gone at FLOOR. Only remove names.
# New shared state starts as lib.name=lib.name or {}.
PRIVATE = {
    "aceFaces", "claims", "focusTarget", "gallery.formRoots", "gallery.popups",
    "gallery.question", "launchers", "popups", "profiles.renderers", "releaseFocus", "roots",
    "windowClicks", "windows",
}
WALK = r"""
local env=setmetatable({},{__index=_G}); env._G=env
setfenv(assert(loadfile("vendor/LibStub.lua")),env)()
setfenv(assert(loadstring(io.read("*a"),"=lib")),env)()
local lib=env.LibStub("LibThatThat-1.0")
local seen={}
local walk
-- Anything on the library table is shared, also when a local names it.
local function shared(t)
    if seen[t] then return end
    seen[t]=true
    for _,v in pairs(t) do if type(v)=="table" then shared(v) end end
end
for _,v in pairs(lib) do if type(v)=="table" then shared(v) end end
local function value(name,v)
    if type(v)=="function" then walk(v)
    elseif type(v)=="table" and v~=lib and v~=env and v~=env.LibStub and v~=_G and not seen[v] then
        seen[v]=true
        local meta=getmetatable(v)
        if next(v)==nil or meta and meta.__mode then print(name) end
        for k,child in pairs(v) do
            if type(k)=="string" then value(name.."."..k,child) end
        end
    end
end
walk=function(fn)
    if seen[fn] then return end
    seen[fn]=true
    local info=debug.getinfo(fn,"S")
    if info.source~="=lib" then return end
    for i=1,255 do
        local name,v=debug.getupvalue(fn,i)
        if not name then break end
        if v==nil or type(v)=="boolean" then print(name) else value(name,v) end
    end
end
for _,v in pairs(lib) do if type(v)=="function" then walk(v) end end
"""


def private_state(source):
    """Name file-level state that lives in one copy of the library."""
    result = run(["luajit", "-e", WALK], input=source, cwd=ROOT, capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(result.stderr)
    # Fields that start out nil are invisible to the walk.
    fields = re.findall(r"(?m)^[ \t]+(?:.*[ ;])?(gallery\.[a-z]\w*)\s*=(?!=)", source)
    return (set(result.stdout.split()) | set(fields)) - ADOPTS


def replaced_state(source):
    """Find shared tables that a newer copy would reset instead of adopting."""
    return re.findall(r"\blib\.([a-z_]\w*)\s*=\s*(?:\{|setmetatable\b)", source)


def documented(body):
    """Return the option names and controller members that a reference section promises."""
    before, _, after = body.partition("- **Returns")
    options = set(re.findall(r"\x60([a-z]\w*)\x60 \(", before))
    after = after.split("- **Common reasons")[0]
    members = set(re.findall(r"(?m)^\s+- \x60([A-Za-z]\w*)\(", after))
    listed = re.search(r"\x60\{(.*?)\}\x60", after)
    if listed:
        text, depth, part = listed[1], 0, ""
        for char in text + ",":
            if char in "({[":
                depth += 1
            if char == "," and not depth:
                name = re.match(r"\s*([A-Za-z]\w*)", part)
                if name:
                    members.add(name[1])
                part = ""
            else:
                part += char
            if char in ")}]":
                depth -= 1
    return options, members


def breaks(old, new, old_docs, new_docs):
    """List everything an addon could rely on in old that new no longer has."""
    gaps = []
    for name, (args, options, reasons, _) in old.items():
        if name not in new:
            gaps.append(f"{name}: removed")
            continue
        now = new[name]
        if now[0][:len(args)] != args:
            gaps.append(f"{name}: arguments {args} became {now[0]}")
        for label, was, still in (("options", options, now[1]), ("reasons", reasons, now[2])):
            # An option or reason may move into a helper that the function calls.
            lost = sorted(x for x in was - still if x not in new.words)
            if lost:
                gaps.append(f"{name}: lost {label} {lost}")
        if name in old_docs:
            was, still = documented(old_docs[name][1]), documented(new_docs.get(name, ([], ""))[1])
            for label, a, b in zip(("documented options", "documented members"), was, still):
                if a - b:
                    gaps.append(f"{name}: lost {label} {sorted(a - b)}")
    return gaps


class Exports(dict):
    def __init__(self, source):
        super().__init__(exports(source))
        self.words = set(re.findall(r"\w+", source))


def builds():
    return {commit: data.decode() for commit, data in published().items() if minor(data) >= BASELINE}


def reference(commit):
    names = git("ls-tree", "--name-only", commit, API + "/").decode().split()
    return sections([git("show", f"{commit}:{name}").decode() for name in names])


class CompatibilityTests(unittest.TestCase):
    def test_contract_only_grows(self):
        new, docs, found = Exports(SOURCE), sections(), builds()
        self.assertTrue(found, f"No build on main at minor {BASELINE} or later")
        for commit, source in found.items():
            with self.subTest(commit[:12]):
                gaps = breaks(Exports(source), new, reference(commit), docs)
                self.assertEqual(gaps, [], "Restore these, or ship them in LibThatThat-2.0:\n" + "\n".join(gaps))

    def test_live_state_is_shared(self):
        found = private_state(SOURCE)
        if minor(SOURCE.encode()) >= FLOOR:
            self.assertEqual(sorted(PRIVATE), [], f"Minor {FLOOR} must share this state")
        self.assertEqual(sorted(found - PRIVATE), [],
                         "A newer copy cannot see this state. Use lib.name=lib.name or {}")
        self.assertEqual(sorted(PRIVATE - found), [], "Now shared. Remove these from PRIVATE")
        self.assertEqual(replaced_state(SOURCE), [], "Adopt the older copy's table: lib.name=lib.name or {}")

    def test_the_gates_catch_breaks(self):
        old, docs = Exports(SOURCE), sections()
        def after(before, now):
            self.assertIn(before, SOURCE)
            return breaks(old, Exports(SOURCE.replace(before, now)), docs, docs)
        self.assertEqual(breaks(old, old, docs, docs), [])
        self.assertIn("NewProgress: removed", after("function lib.NewProgress(", "function lib.Progress("))
        self.assertTrue(after("function lib.NewConfirmation(parent,options)", "function lib.NewConfirmation(options,parent)"))
        self.assertTrue(after("compactActions", "smallActions"))
        lost = {**docs, "NewDrawer": ([], docs["NewDrawer"][1].replace("\x60rgb\x60 (", "rgb ("))}
        self.assertTrue(breaks(old, old, docs, lost))
        anchor = "function lib.FormatChatLine("
        added = SOURCE.replace(anchor, "local hidden={}\nfunction lib.Probe() return hidden end\n" + anchor)
        self.assertIn("hidden", private_state(added) - PRIVATE)
        moved = SOURCE.replace("local windows,windowClicks={}",
                               "lib.windows=lib.windows or {}\nlocal windows,windowClicks=lib.windows")
        self.assertNotIn("windows", private_state(moved))
        self.assertEqual(replaced_state("lib.windows={}"), ["windows"])
        self.assertEqual(replaced_state("lib.windows=lib.windows or {}"), [])


if __name__ == "__main__":
    unittest.main()
