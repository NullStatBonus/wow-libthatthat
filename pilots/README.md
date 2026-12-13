# KeepThat diagnostics trial

This historical diagnostics-only experiment is for local regression checks. For the complete settings and presentation integration follow [the current guide](../docs/INTEGRATION.md).

Run `make pilot-keepthat` from the library root. It reads KeepThat 0.8.0 commit `bac3b3cafc60fdc4a2469801a98ed7823ee4f505` from the sibling wow-keepthat repository using git archive. All edits run on temporary files. The target runs standard library tests, Conftest holdouts and strict OpenSpec validation. It skips the CheckThat tool and leaves sibling trees alone.

The builder combines [host changes](keepthat.patch) with the current pinned library. It runs KeepThat Lua, Python and packaging checks, exercises the bundled AceGUI with simulated frames and verifies that removing the slash route fails the test. It checks both client manifests, archive contents and pinned hashes, then reverses the patch and compares the original files.

Use `build/KeepThat-diagnostics.zip` for a private trial. It contains only the KeepThat folder and retains the original version. The complete source diff is `build/KeepThat-diagnostics.patch`. On a disposable copy of the pinned revision, use `git apply --check` with that file before applying it. Reverse with `git apply -R` and the same file. The tracked host patch alone omits the library.

With WoW closed, back up the existing KeepThat folder outside Interface/AddOns and back up SavedVariables. Extract the trial into Interface/AddOns. To roll back, close WoW, remove the trial folder and restore the original folder. No profile migration is involved.

On Vanilla and Camelot, open `/kt log`, then Advanced → Show debug report. Verify one window, translated title and copy hint, full selection, exact clipboard text, scrolling, read-only recovery and Escape while focused. Alternate with `/kt probe` and confirm it retains its original window. Check ordinary text fields after closing. Keep reports private. Recording, clearing, profile data and short links remain host-owned. Live client testing is pending.
