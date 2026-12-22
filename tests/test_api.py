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
local calls=0
local lib={}
function lib.NewWindow(o) calls=calls+1;return o,nil end
function lib.NewForm(_,items) return items end
function lib.NewControl() lib.NewFieldRow(nil,{internalOnly=1});error("inner") end
function lib.NewFieldRow() return nil,"kind" end
local found=watch(lib,{mine=true})
assert(lib.NewWindow({title="A",heigth=900,mine=1}).heigth==900 and calls==1)
lib.NewWindow({heigth=1})
lib.NewForm({},{{title="A",get=1,disable=true},{title="B"}})
local ok,why=pcall(lib.NewControl,{},{kind="button",zzzzzz=1})
assert(not ok and why:find("inner"))
assert(select("#",lib.NewFieldRow({},{}))==2)
assert(#watch(lib,19)==0)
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

    def test_typos_are_reported_and_never_rejected(self):
        result = run(["luajit", "-e", CHECK], cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines(), [
            'NewWindow: unknown option "heigth", did you mean "height"?',
            'NewForm row 1: unknown option "disable", did you mean "disabled"?',
            'NewControl: unknown option "zzzzzz"',
        ])


if __name__ == "__main__":
    unittest.main()
