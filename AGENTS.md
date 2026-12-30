# LibThatThat testing and playtesting

Use the [layout guide](docs/LAYOUT.md#choose-focused-checks) for changes to player-facing behavior.

- Test affected flows on simulated Era and Forever. Report results and confidence per client. Keep interactive owner approval for new designs.
- Use a toolkit that supports CT Visual for the browser check. Keep frozen compatibility pins unchanged.
- For authorized installs, preserve local edits and saved variables. Verify `!LTTLatest` on both clients.
- Give the owner the tested versions, install status per client and one live check. Report any later failure on that build.
- Require separate authorization for tagging and publication.
- Before each release, run `make pair` and install both addons from `build/LTTPair.zip` on both clients. Import `build/ltt-pair.ct` in CheckThat and run the plan. An offline pass does not replace this live run. Remove only `LTTPrior` after the run. `!LTTLatest` can stay to test other addons.
- Before each release, run `make acceptance PROJECTS=/path/to/projects CT=/path/to/ct` on the Linux machine over ssh. It tests the owner's addons with `!LTTLatest` at CheckThat level 11 on both clients, alone and together. Require no new failures, no missing tests, and all combined checks to pass. Report solo failures to the addon and simulator faults to CheckThat. Never skip a test or edit `tests/acceptance/addons.json` to pass. Add each new owner addon that uses LTT to `addons.json`. It does not replace the live `make pair` run.

## Compatibility contract

Many addons embed LTT. LibStub gives every new lookup the highest minor, but UI built before that copy loaded keeps running the older code. Both must work together. **Minor 19 is the floor.** Every copy from 19 on shares live state with every later copy. The public contract is protected from minor 18.

1. **Only add.** Never remove, rename or reorder a public function, argument, option, return value, controller member or failure reason. Never change a default look or behavior. Make new behavior opt-in.
2. **Share live state.** State that coordinates more than one controller starts as `lib.name=lib.name or {}`. This includes windows, popups, focus, open questions, inherited styles and claims. Never reset it. Only add fields, and keep every field readable by older copies. State owned by one controller stays local to it.
3. **Accept unknown options.** Never reject or throw on an option LTT does not know. Development tools may report it.
4. **Prove it live.** Run `make test-compat` for every change to `LibThatThat-1.0.lua`. When you add shared state, add a check to `tests/mixed/test_mixed.lua` that uses it from both copies. For every upgrade bug, add a case in `tests/pair/Cases.lua`, a planted bug in `tests/pair/faults.json` and entries in `plans/ltt-pair.yaml`. `tests/test_pair.py` fails if you miss one.
5. **Put breaks in 2.0.** A change that cannot meet these rules belongs in `LibThatThat-2.0`, which loads beside 1.0. Ask the owner first.

The gates read older builds from `main`, so a release is protected as soon as it merges. When one fails, fix the library. Do not raise `BASELINE` or `FLOOR`, loosen a comparison, or add a name to `PRIVATE`, `ADOPTS` or `gaps` to make it pass. Minor 19 shares all of that state, so `PRIVATE` is empty and must stay empty. If a gate itself is wrong, stop and show the owner.

After changing the API reference in `skills/ltt-addon-quickstart/references/api`, run `python3 tools/api.py` so the option checker and editor annotations stay in sync.

The gates cannot see everything. They do not cover every default look or option effect, or a changed return value on a path they do not call. Review those by hand and say what you checked.

## Design contract

[`docs/design-contract.json`](docs/design-contract.json) names every design element: each color, font and texture LTT paints, and the main sizes. Themes (#89) build on these names. [Visual Roles](docs/VISUAL-ROLES.md) explains how each role must behave.

- **Name new paint.** Give every new color, font or texture a role in the same change. Reuse a role when the meaning is the same. Do not add a second value for the same meaning.
- **Name by meaning.** Use `element.part.state`, such as `table.row.selected`. Button roles put the style before the part, such as `command.standard.text`. Never name a role after its color.
- **Keep the defaults.** The values are today's look. An addon that sets no theme must see no change.
- For a defect reported by a host, isolate the behavior in a small library example
  before changing shared controls. Keep purchase authorization,
  routing choices and localized decisions in the host. Preserve existing defaults
  and public behavior.
- **Frozen at minor 19.** The contract status is `frozen`. Roles, groups and values are permanent from minor 19. We can only add.
- **Keep themes optional and scoped.** A theme belongs to one addon or window. A theme changes other addons only when the player makes a change under "All compatible addons". Each addon keeps its own theme and can go back to it. An unknown role in a theme is ignored.
- **Follow the standards.** New windows, title bar controls, glyphs, and notices follow the [Windows standard](docs/WINDOWS-STANDARD.md), alongside the [Settings standard](docs/SETTINGS-STANDARD.md) and [Commands standard](docs/COMMANDS-STANDARD.md).

`make test-compat` fails on paint without a role. It cannot tell when an existing value gains a second meaning in the same widget family, and it does not track every offset. Check those by hand.

## Testing by development stage

- **During development, run FOCUSED tests only.** Use `make test-fast FOCUS=...` or the smallest relevant test command. Exercise affected player flows on both simulated clients. Do not run exhaustive suites on intermediate edits, saves, pushes or playtest installs.
- When the code is complete, use CT Visual in a browser to test the changed control in a test host on Era and Forever.
  Verify the changed state, clipping, overlap and expected interaction. HIGH confidence never waives this.
  Fix defects and recheck affected cases. Missing, failed or incomplete browser checks block playtesting.
- After direct and visual checks pass, prepare the final build for an authorized install on both clients.
- After owner playtest approval, open the PR. Account for the full suite once per piece of work.
  PR CI runs `make ci` including `make test-standard`, compatibility, policy and startup.
  Keep required local checks. PR CI leaves browser and integration coverage pending.
  Check manual CI for a matching `make test-full` result. On the test host over SSH,
  run `make test-full` if both parts are missing, or only the missing `make test-browser`
  or `make integration` target. Keep release acceptance and live pair testing separate.
- Record the commit, results and any skips in the PR. Before a broad run, name the missing
  gate or explicit request. Rejoin pending jobs. Reuse passing results only for matching
  inputs and pins where allowed. Keep independent local requirements and push safeguards.
- Do not repeat the full suite for pushes, merges or fixes. Confirm the selected cases ran,
  preserve the exit status and recheck only failed or affected cases before returning to CI.
  Profile a timeout at the original limit. Preserve assertions, coverage and timeouts unless approved.
  Get fresh playtest approval for player-facing fixes.
  When the full result and required CI are green, ask for separate merge approval.
- For work with no playable changes, keep the applicable checks and approvals. Skip the game install and playtest.
- Before a release tag, require a passing `make verify-release` record for the exact clean commit.
  Reuse a valid record. Join an active run. Otherwise run it once. A missing or failed result blocks the tag.
  A playtest, PR or merge alone never requires release verification.
- Run `make acceptance` once on the release candidate commit on the Linux machine over ssh. Rerun it only if the library changes.

## Changelog

- Order `CHANGELOG.md` entries by `New:`, `Changed:`, `Fixed:`, and `Removed:`. Bold the main item. For each fix, say what players or addon authors saw before. Write one short line per entry in ASD-STE100 Simplified Technical English. Use active voice, simple tenses, common words, one fact per sentence, and at most 20 words per sentence. Describe what players and addon authors see. Put signatures, option lists and implementation details in the `docs/` guides and the skill reference.
- Head each release `## X.Y.Z` and add `(minor N)` for the LibStub minor.
