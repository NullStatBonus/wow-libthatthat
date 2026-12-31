# Input checks for UX05, UX06 and #87

Use `python3 tests/foundation/input/run.py --candidate` for the current
working tree. Both clients must pass with HIGH confidence. The
`build/foundation/input/candidate.json` report includes the safety checks
below and additional checks for mouse-only combat use, keyboard recovery,
reentrant dismissal, first construction in combat and legacy pooled receivers.

## Reproduce the original failures

Run `python3 tests/foundation/input/run.py` from a checkout with commit
`617f688f80f56a14695883863dc699a361852948` available. Use the CheckThat 1.5.0
`CT`, `CT_UI_SOURCE_ERA`, `CT_UI_SOURCE_FOREVER` and `ACE_LIBS` from the
[verification workflow](https://github.com/NullStatBonus/wow-libthatthat/blob/3cbcd09/.github/workflows/verify.yml). The runner
extracts the frozen 1.0.16 runtime and LibStub from Git. It never installs an
addon. CheckThat writes `build/foundation/input/report.json`.

This historical probe stays outside release CI. It intentionally exits nonzero
for unsafe behavior. On 20 December 2026 each simulated client (Era 71313,
Forever 71427) reported 9 passing and 5 failing probes, 52 interactions, no
skips, and LOW confidence. The following failures all had the same sequence.

1. Open, press Escape, enter combat while hidden, then reopen during lockdown.
2. Send W, Space and a number key to the visible keyboard receiver.
3. The action menu, confirmation, standalone window, Settings and collection
   inspector each retained disabled propagation for all three keys.

The negative control detected a deliberately consuming receiver. Entering
combat with the menu open was safe in the simulated event order. The HUD,
picker, filter, expansion, jump, editor, focused footer and grouped controls
also passed. The HUD test explicitly models a client enabling keyboard input
at handler registration. The picker scrolls its viewport directly.

CheckThat dispatches keys to a named receiver. It does not prove what reaches
actual movement, chat or keybindings. The tests fire a missing simulated
edit notification after clearing the search. Keep native confirmation separate
on both clients. The candidate keeps these windows usable by mouse during
combat and restores keyboard operation afterward.
