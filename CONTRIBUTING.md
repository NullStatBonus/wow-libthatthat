# Contributing

## Quick start for contributors

Small fixes and documentation PRs do **not** require sibling addon checkouts, private repositories, OpenSpec, or a World of Warcraft client. The maintainer handles in-game playtests.

1. Fork and clone the repository.
2. Install prerequisites: **LuaJIT** (Lua 5.1), **Python 3.9+**, **Git**, and **make**.
3. Run `make setup` to download the checksum-pinned Ace3 and Foundry archives into `build/starter-cache` (used offline by starter and CI checks).
4. Choose a focused check for the change. For standalone unit and package checks use `make test-standard`.
5. PR CI runs `make ci`, including `make test-standard`. Reproduce that gate locally only when needed (also needs **Conftest 0.71.1** on `PATH` and the **[CheckThat CLI at main commit `0047528`](https://github.com/NullStatBonus/wow-checkthat/tree/00475281bc9532bc00636caeebf6c06720396df5)**; run `ct setup --ui-source` once first; pass `CT=/path/to/ct` if `ct` is not on `PATH`).
6. Open a pull request describing what changed, which checks ran, which clients were simulated, and any remaining native gaps.

Never report a skipped gate as passing. No game account, player data, or network access is required by the test suites after `make setup`.

### Repository boundaries

- [Runtime](LibThatThat-1.0.lua) stays in one embeddable file. No addon-specific imports, global UI state, event loops, profile access or required Ace dependency on load.
- [Host examples](samples/) and [packager](tools/embed.py) form the consumption path. [Tests](tests/) cover behavior and isolated direct/XML installs. [Policy](policy/) checks independently observed behavior. Keep negative mutations independent of implementation expectations.
- [OpenSpec](openspec/changes/) contains decisions and acceptance checks.
- Use LF line endings to preserve file hashes.
- Do not commit generated packages, credentials, local skills or player reports.

### Compatibility and PR rules

1. Preserve dot calls, returned values and active controllers. For a compatible runtime change, freeze the last shipped Lua as a test fixture and raise the integer minor. Every change to `LibThatThat-1.0.lua` that merges to `main` needs a higher integer minor than every earlier build on `main`, even a small fix, because LibStub keeps the first copy at an equal minor. One raise per PR is enough, and `tests/test_minor.py` enforces this in `make test-standard` from `v1.0.17` onward. It needs the full history of `main`, so a shallow clone must run `git fetch --unshallow origin main`. Use a new major for a breaking API. Update the builder, version assertions, policy and changelog together.
   Follow the [compatibility contract](AGENTS.md#compatibility-contract). `make test-compat` compares this tree with every build on `main` since minor 18 and runs older and newer copies together. After changing the API reference in `skills/ltt-addon-quickstart/references/api`, run `python3 tools/api.py` to regenerate the option checker and editor annotations (`tests/test_api.py` fails when they drift).
2. Review source diffs before refreshing pins with `shasum -a 256 vendor/LibStub.lua LibThatThat-1.0.lua LICENSE > SHA256SUMS`. Preserve third-party headers. Never update pins to silence a failure.
3. Check CI results for `make verify` and the offline client gate. Exercise real AceGUI if changing copy behavior. Test the builder on a clean commit. Confirm packaging excludes development files.
4. Include any OpenSpec change, test results and limitations in the PR. Separate simulated evidence from native gameplay results.

### License

Original library code and documentation use the [MIT license](LICENSE). LibStub retains its public-domain notice. Existing third-party material remains subject to its own terms.

---

## Maintainers

The workflows below apply to maintainer releases, addon integrations, and coordinated multi-repo verification.

### Addon integrations and local workflow

For addon integrations, make the [audit](docs/ADOPTION.md#start-with-an-audit) the first task in the host issue. Link the findings from the [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) and follow the [integration contract](docs/INTEGRATION.md). Open an OpenSpec change for a behavior or API change. Include a failing consumer scenario before modifying the runtime.

Start with [focused checks](docs/LAYOUT.md). For player-facing changes, verify the affected flow in CT Visual on both clients even at HIGH confidence. After the direct and browser checks pass, prepare the candidate for an authorized playtest. Verify the installed files and report the version. Open the PR after owner playtest approval. Keep merge approval separate.

Use OpenSpec 1.14.3 and Conftest 0.71.1 for `make verify`. The full `make test` target includes the additional offline client gate with CheckThat CLI at main commit `0047528` installed.

### Test gates

`make test` runs all four gates. Missing tools and incomplete test matrices fail the run. CheckThat and Conftest are offline development dependencies only.

| Target | Evidence |
| --- | --- |
| `make test-standard` | LuaJIT contracts, frozen minors through 16, compatible synthetic revisions, pinned sample installs and doc integrity checks |
| `make test-ace ACE_LIBS=../wow-keepthat/KeepThat/Libs` | Real Ace3 settings, profile persistence, and minor 8 through 18 → 19 → original rollback across both clients. Two library copies also share one pooled Ace button and return it to Ace unchanged (`tests/ace_mixed`). |
| `make test-ct` | CheckThat level 11 fake clients on fresh direct and XML installs, strict and HIGH confidence. Conftest checks [layout coverage](docs/LAYOUT.md) per client. Override the toolkit with `make test-ct CT=/path/to/ct`. |
| `make check-policy` | Conftest unit tests, independent runtime traces and six temporary source mutations |
| `make check-specs` | Strict OpenSpec validation |

[CheckThat cases](tests/ct/test_embeds.lua) cover missing runtime CheckThat, reload, hidden surfaces, late text, stale clicks, combat, text edits and release. [Holdout observations](tests/holdout/observe.lua) run in a fresh process without importing the standard fixtures or reading their results. [Rego](policy/embed.rego) owns the expected traces for revision, duplicate registration, rendering, invalid inputs, transactions, copy selection, cleanup and side effects. Review trace changes with the contract; never regenerate the expected policy from a candidate run.

For `make test-ace`, run `ct setup --ui-source`. Export the two printed `CT_UI_SOURCE` lines. AceGUI and AceConfigDialog create game tooltips at load time. The pinned UI source provides the Era tooltip initializer. The offline suite requires both providers and keeps strict checks enabled. No UI source enters addon packages.

### Release candidate checks

Run `make test-ct` to build and smoke-test `build/LTTReleaseCheck.zip`. Extract its single folder into `Interface/AddOns` on a test client (its library can win LibStub while enabled; remove the folder and reload after testing):

- `/lttux` — Combined nine-tab UX contract review (Merchant, Amounts, Items, Alerts, Corners, Home, Move, Dock, Preview)
- `/lttforms` — Native and registered `NewFormPage` layouts and Game Settings launcher
- `/lttstyle` — Button styles, secondary emphasis, and independent 4-channel opacity comparison
- `/ltttracker` — Compact tracker with Jump, Expand, More, and picker actions
- `/lttreport finance` — Report boundaries, charts, and companion views
- `/lttdecision item` — One-time approvals vs. lasting exceptions
- `/lttcheck`, `/lttcheck15`, `/lttcheck17` — Focused component galleries and draft recovery
- `/lttchat` and `/lttchat log` — Bracketed local chat titles and six synthetic timestamped log lines

For an optional local consumer check, run `make test-consumers` with sibling clones of `wow-keepthat`, `wow-sellthat`, `wow-closest-vendor`, `wow-dontdothat`, and `wow-checkthat` at the [pinned commits](docs/COMMUNICATIONS.md#run-locally).

### Upgrade pair

`!LTTLatest` carries the library build under development and loads before other addons. Install it alone to test other addons with this build. At login, it prints the live build in chat. It also warns you if another addon loaded a newer copy.

`LTTPrior` brings the last released library and the upgrade cases. It loads just before `!LTTLatest`, so each login upgrades the library under open UI. It also loads this tree again at a higher minor to stand for the next release.

Run `make test-compat` or `python3 tests/pair.py` for the offline check. It tests every released build from minor 18, each planted bug, and `!LTTLatest` alone. Run `make pair` to build `build/LTTPair.zip` and `build/ltt-pair.ct` for live in-game runs.

To add a case:

1. Add `case(id, from, run)` in `tests/pair/Cases.lua`. Set `from` to the first minor that promises the behavior.
2. In `run`, use the older copy, `upgrade()`, and `wait()`. Build the UI before `upgrade()`.
3. Add a planted bug in `tests/pair/faults.json` under `upgrading.<case>` or `following.<case>`. Add `/name` for a second bug.
4. In `plans/ltt-pair.yaml`, add a `login` entry and a `following` entry. Add assertions for `upgrading.<case>` and `following.<case>`.
5. Match the `version` value in `plans/ltt-pair.yaml` to the minor in `LibThatThat-1.0.lua`. `tests/test_pair.py` fails if anything is missing.

### Addon acceptance test

Every LTT release must pass `make acceptance PROJECTS=/path/to/projects CT=/path/to/ct` before tagging. `PROJECTS` is the folder that holds the `wow-*` repositories. The runner (`tests/acceptance.py`) reads the addon list (`tests/acceptance/addons.json`) and runs the combined check (`tests/acceptance/together/test_together.lua`). It covers Attune Endgame, Closest Vendor, Don't Do That, KeepThat, MissedThat and SellThat on Classic Era and WoW Forever at CheckThat level 11.

For each addon, the runner runs `make test-ct` twice: as it ships, and with `!LTTLatest` loaded first. A test that passes alone and fails with `!LTTLatest` is a new failure. Next, all addons load together with `!LTTLatest` and open their windows.

The runner tests `origin/main` of each repository. It reads committed files only and never changes a repository. Set `ACCEPTANCE="--ref MissedThat=branch"` to pick another branch, or `ACCEPTANCE="--only KeepThat"` to run one addon. Results go to `build/acceptance`. Level 11 needs a CheckThat build after 1.8.1 and the Blizzard UI code (`CT_UI_SOURCE_ERA`, `CT_UI_SOURCE_FOREVER`).

A passing run has no new failures, no missing tests, and all combined checks passing. Read each failure that also occurs alone and report it to that addon. Report simulator faults to CheckThat. Never skip a test or edit `addons.json` to make the run pass. Add each new addon of the owner that uses LTT to `addons.json`.

This is a heavy run. Run it on the Linux machine over ssh, not on the main computer. Run it once on the release candidate commit, and again only if the library changes after that. It does not replace the live `make pair` run.

### Development and final verification

During development select one behavior, for example `make test-fast FOCUS="visible row updates"`. Use the smallest relevant command for non-simulator work. `make ci` checks standard units, pins, policies, package integrity and a two-client startup scenario from the extracted review ZIP.

Record the commit and results in the PR. PR CI covers `make ci`. A manual verification run also covers `make test-full`. Rejoin pending jobs. When both browser and integration checks are missing, use `make test-full` once. Otherwise run only the missing `make test-browser` or `make integration` target. Integration covers starter builds, input, real Ace3 and rollback.

Before a release tag, check `make verify-status`. If the exact clean commit has no valid record or active run, run `make verify-release` once. It includes CI, browser and integration checks. For local dependencies follow the pinned versions and checksums in [verify.yml](.github/workflows/verify.yml). Set `CT` to the CheckThat executable, `LTT_CACHE` to the starter archive directory, `ACE_LIBS` to the staged Ace3 checkout and both UI source variables as described above. Set `NODE_PATH` to the directory containing playwright-core and install its Chromium browser. Local pass records live under `git rev-parse --git-path verified-release` and apply only to that clean commit. A manual workflow run cannot supply this local record.

For a coordinated release run `python3 tools/verify-family.py /path/to/projects` from this checkout after all six candidates are complete. The parent directory should contain the five addon checkouts named wow-checkthat, wow-keepthat, wow-sellthat, wow-closest-vendor and wow-dontdothat. Use each project's documented dependencies and set `GATE_BASE` to CheckThat's PR base when needed. Check the six records with `--status`. Run `make verify-release` only for changed candidates that still need a record. Rejoin an active run. The separate pinned consumer matrix tests historic versions and remains manual.

### CI workflows and roadmap

The [verification workflow](.github/workflows/verify.yml) checks PRs and main once. Manual dispatch adds the exhaustive suites. Both paths use only LTT and pinned test tools. Run OpenSpec and policy locally. The [consumer matrix](.github/workflows/consumers.yml), prior-run replay and inventory are manual. Keep addon checkouts and deploy keys out of automatic CI. Update [the roadmap](ROADMAP.md) when scope, evidence or release status changes.
