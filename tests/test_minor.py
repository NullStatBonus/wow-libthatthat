"""Every library build that reaches main needs its own minor.

LibStub keeps the first copy it loads at an equal minor. Two builds that share a
minor can leave an addon running one that lacks a method it needs.
"""
from pathlib import Path
import re
from subprocess import run
import unittest

ROOT = Path(__file__).resolve().parents[1]
LUA = "LibThatThat-1.0.lua"
START = "715bf7afeb673a2233c784b7d20f38a363290d9a"  # v1.0.17. Earlier builds predate this rule.


def minor(source):
    found = re.findall(rb'NewLibrary\("LibThatThat-1\.0", (\d+)\)', source)
    if len(found) != 1:
        raise ValueError(f"Expected one LibThatThat-1.0 minor, found {len(found)}")
    return int(found[0])


def git(*args, root=ROOT):
    result = run(["git", *args], cwd=root, capture_output=True)
    if result.returncode:
        raise RuntimeError("Fetch the full history of main (git fetch --unshallow origin main): "
                           + result.stderr.decode().strip())
    return result.stdout


def published(root=ROOT, start=START, main="origin/main"):
    """Return each build that reached main, from the start commit onward."""
    git("merge-base", "--is-ancestor", start, main, root=root)
    commits = git("log", "--first-parent", "--format=%H", f"{start}..{main}", "--", LUA, root=root)
    return {commit: git("show", f"{commit}:{LUA}", root=root)
            for commit in [start, *commits.decode().split()]}


def conflicts(source, builds):
    """List published builds that differ from source without a lower minor."""
    return [f"{commit[:12]} already uses minor {minor(build)}" for commit, build in builds.items()
            if build != source and minor(source) <= minor(build)]


class MinorTests(unittest.TestCase):
    def test_changed_library_raises_the_minor(self):
        source = (ROOT / LUA).read_bytes()
        self.assertEqual(conflicts(source, published()), [],
                         f"{LUA} changed. Raise its minor above every build on main.")

    def test_rule(self):
        def build(number, body=b""):
            return b'stub:NewLibrary("LibThatThat-1.0", %d)' % number + body
        builds = {"a" * 40: build(17), "b" * 40: build(18, b"x")}
        self.assertEqual(conflicts(build(18, b"x"), builds), [])
        self.assertEqual(conflicts(build(19), builds), [])
        self.assertEqual(len(conflicts(build(18, b"y"), builds)), 1)
        self.assertEqual(len(conflicts(build(17, b"y"), builds)), 2)
        # Restoring an old file still needs a new minor.
        self.assertEqual(len(conflicts(build(17), builds)), 1)
        for broken in (b"", build(17) + build(18)):
            with self.assertRaises(ValueError):
                minor(broken)

    def test_missing_history_fails(self):
        with self.assertRaisesRegex(RuntimeError, "full history"):
            published(start="0" * 40)


if __name__ == "__main__":
    unittest.main()
