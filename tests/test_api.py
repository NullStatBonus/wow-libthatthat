"""The option checker and editor annotations come from the API reference and must match it."""
from pathlib import Path
import re
from subprocess import run
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import api
from test_contract import exports

CHECK = r"""
package.path="samples/starter/?.lua;"..package.path
local watch=require("ltt_options").watch
local caller=""
function debugstack() return caller end
local lib={}
function lib.NewWindow(o) return o,nil end
function lib.NewForm(_,items) return items end
function lib.NewControl() lib.NewFieldRow(nil,{internalOnly=1});error("inner") end
function lib.NewFieldRow() return nil,"kind" end
function lib.NewSettingsWindow() return nil,nil end
function lib.NewLogger(o) return o end
function lib.NewTutorial() end
local found=watch(lib,{mine=true})

-- A call keeps its arguments, results and errors.
assert(lib.NewWindow({title="A",heigth=900,mine=1}).heigth==900)
assert(select("#",lib.NewSettingsWindow({}))==2)
local ok,why=pcall(lib.NewControl,{},{kind="button",zzzzzz=1})
assert(not ok and why:find("inner"))
assert(lib.NewLogger(setmetatable({addon="A"},{__index=function() error("probed") end})))

lib.NewWindow({heigth=1,close=print,actions={{title="Save",disable=true}}})
lib.NewForm({},{{title="A",get=1,disable=true},{actions={{title="Go",rum=1}}}},nil,{heading="rule"})
lib.NewSettingsWindow({formLayout={maxWitdh=1},pages={{id="home",tilte="Home",width=1}},recovery={phase=1}})
lib.NewForm({},{{actions={{title="Go",run=1,visible=1}}}})
lib.NewTutorial({},300,{},{back="Back",skip="Skip",next="Next",finish="Done"},nil,nil,{endOnHide=true})
lib.NewTutorial({},300,{},{back="Back",skipp="Skip"},nil,nil,{back="Back"})
-- LTT passes its own fields to its own functions.
caller="Interface/AddOns/A/Libs/LibThatThat-1.0/LibThatThat-1.0.lua:1: in function"
lib.NewForm({},{{hidden=1,blocked=1}})
caller="Interface/AddOns/A/Main.lua:1: in function"
assert(#watch(lib,20)==0)
table.sort(found)
print(table.concat(found,"\n"))
"""


class ApiTests(unittest.TestCase):
    def test_generated_files_match_the_reference(self):
        for path, data in api.build().items():
            self.assertEqual(path.read_text(), data, f"Run python3 tools/api.py to update {path.name}")

    def test_every_function_is_annotated(self):
        annotated = set(re.findall(r"(?m)^function LibThatThat\.([\w.]+)\(", api.TYPES.read_text()))
        self.assertEqual(annotated, set(exports()))
        self.assertEqual(run(["luajit", "-bl", str(api.TYPES)], capture_output=True).returncode, 0)

    def test_annotations_describe_the_right_table(self):
        ref = api.Reference()
        self.assertEqual(list(ref.options("NewConfirmation")), ["rgb", "style"])
        self.assertNotIn("close", ref.options("NewWindow"))
        self.assertLessEqual({"Open", "Close", "Select", "Reveal", "frame"}, set(ref.members("NewSettingsWindow")))
        self.assertNotIn("fill", ref.members("NewSettingsWindow"))
        self.assertLessEqual({"frame", "Refresh", "Commit", "Layout"}, set(ref.members("NewFieldRow")))
        for name in ref.pages:
            stray = {m for m in ref.members(name) if m in ref.source or m in ("gold", "Button", "CheckButton")}
            self.assertFalse(stray, f"{name} controller lists {stray}")
        # A nested table's fields belong to that table alone.
        self.assertEqual(ref.nested("NewSettingsWindow")["pages"],
                         ["cards", "group", "help", "id", "legacy", "path", "render", "sub", "targets", "title"])
        self.assertEqual(list(ref.members("NewTooltipSections")), ["Attach", "Clear", "Register", "Render"])
        self.assertEqual(list(ref.members("NewSettingsRegistry")),
                         ["Notify", "Register", "Release", "Resolve", "Subscribe"])
        self.assertIn("---@field title string string, required", api.TYPES.read_text())

    def test_typos_are_reported_and_never_rejected(self):
        result = run(["luajit", "-e", CHECK], cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines(), sorted([
            'NewWindow: unknown option "heigth", did you mean "height"?',
            'NewWindow: unknown option "close", did you mean "closed"?',
            'NewWindow actions 1: unknown option "disable", did you mean "disabled"?',
            'NewControl: unknown option "zzzzzz"',
            'NewForm: unknown option "heading", did you mean "headings"?',
            'NewForm items 1: unknown option "disable", did you mean "disabled"?',
            'NewForm items 2 actions 1: unknown option "rum", did you mean "run"?',
            'NewSettingsWindow formLayout: unknown option "maxWitdh", did you mean "maxWidth"?',
            'NewSettingsWindow pages 1: unknown option "tilte", did you mean "title"?',
            'NewSettingsWindow pages 1: unknown option "width"',
            'NewSettingsWindow recovery: unknown option "phase"',
            'NewForm items 1 actions 1: unknown option "visible"',
            'NewTutorial strings: unknown option "skipp", did you mean "skip"?',
            'NewTutorial: unknown option "back"',
        ]))


if __name__ == "__main__":
    unittest.main()
