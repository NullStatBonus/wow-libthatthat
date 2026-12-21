# Contributing

For addon integrations, make the [audit](docs/ADOPTION.md#start-with-an-audit) the first task in the host issue. Link the findings from the [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) and follow the [integration contract](docs/INTEGRATION.md). Open an OpenSpec change for a behavior or API change. Include a failing consumer scenario before modifying the runtime.

## Local workflow

Run [focused checks](docs/LAYOUT.md) locally and leave full suites to CI. Skip browser testing for flows that pass offline with HIGH confidence on both clients.

For player-facing changes, prepare the playtest as soon as focused offline checks pass. CI runs in parallel. An authorized install can use an unmerged candidate. Check the installed files, report the version and wait for explicit owner playtest approval and green CI before merging.

Use LuaJIT (Lua 5.1), Python 3.9+, Git and make. `make test-standard` runs without addon checkouts. Use OpenSpec 1.14.3 and Conftest 0.71.1 for `make verify`. The full `make test` target includes the additional offline client gate with CheckThat CLI 1.5.0 installed. Never report a skipped gate as passing. No game account, player data or network is required by these suites.

- [Runtime](LibThatThat-1.0.lua) stays in one embeddable file. No addon-specific imports, global UI state, event loops, profile access or required Ace dependency on load.
- [Host examples](samples/) and [packager](tools/embed.py) form the consumption path. [Tests](tests/) cover behavior and isolated direct/XML installs. [Policy](policy/) checks independently observed behavior. Keep negative mutations independent of implementation expectations.
- [OpenSpec](openspec/changes/) contains decisions and acceptance checks. [Historical research](docs/archive/RESEARCH.md), [review choices](walkthrough.html) and [visual preview](preview.html) explain the constraints. [Pilot](pilots/README.md) is optional and requires a sibling checkout.

## Test gates

`make test` runs all four gates. Missing tools and incomplete test matrices fail the run. CheckThat and Conftest are offline development dependencies only.

| Target | Evidence |
| --- | --- |
| `make test-standard` | LuaJIT contracts, frozen minors through 16, compatible synthetic revisions, pinned sample installs and doc integrity checks |
| `make test-ace ACE_LIBS=../wow-keepthat/KeepThat/Libs` | Real Ace3 settings, profile persistence and minor 8 through 16 → 17 → original rollback across both clients |
| `make test-ct` | CheckThat level 9 fake clients on fresh direct and XML installs, strict and HIGH confidence. Conftest checks [layout coverage](docs/LAYOUT.md) per client. Override the toolkit with `make test-ct CT=/path/to/ct`. |
| `make check-policy` | Conftest unit tests, independent runtime traces and six temporary source mutations |
| `make check-specs` | Strict OpenSpec validation |

[CheckThat cases](tests/ct/test_embeds.lua) cover missing runtime CheckThat, reload, hidden surfaces, late text, stale clicks, combat, text edits and release. [Holdout observations](tests/holdout/observe.lua) run in a fresh process without importing the standard fixtures or reading their results. [Rego](policy/embed.rego) owns the expected traces for revision, duplicate registration, rendering, invalid inputs, transactions, copy selection, cleanup and side effects. Review trace changes with the contract; never regenerate the expected policy from a candidate run.

## Release candidate checks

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

## Submit a change

1. Preserve dot calls, returned values and active controllers. For a compatible runtime change, freeze the last shipped Lua as a test fixture and raise the integer minor. Use a new major for a breaking API. Update the builder, version assertions, policy and changelog together.
2. Review source diffs before refreshing pins with `shasum -a 256 vendor/LibStub.lua LibThatThat-1.0.lua LICENSE > SHA256SUMS`. Preserve third-party headers. Never update pins to silence a failure.
3. Check CI results for `make verify` and the offline client gate. Exercise [real AceGUI](docs/archive/RETROFIT.md#verification) if changing copy behavior. Test the builder on a clean commit. Confirm packaging excludes development files.
4. Include the OpenSpec change, test results and limitations in the PR. Separate simulated evidence from native gameplay results. Do not commit generated packages, credentials, local skills or player reports.

For `make test-ace`, run `python3 tools/ui_source.py --prepare era` and `python3 tools/ui_source.py --prepare forever` from the pinned CheckThat checkout. Export both printed `CT_UI_SOURCE` paths. AceGUI and AceConfigDialog create game tooltips at load time. The pinned UI source provides the Era tooltip initializer. The offline suite requires both providers and keeps strict checks enabled. No UI source enters addon packages.

Original library code and documentation use the [MIT license](LICENSE). LibStub retains its public-domain notice. Existing third-party material remains subject to its own terms.

The [release workflow](.github/workflows/verify.yml) uses only LTT and pinned test tools. It covers standard tests, browser interactions, CheckThat on both clients, real Ace3 rollback, generated addons, documentation examples and packaging. Run OpenSpec and policy locally. In GitHub Actions, [Consumer verification](.github/workflows/consumers.yml) is manual (`sellthat` mode uses `SELLTHAT_READ_ONLY_KEY`). Keep addon checkouts and deploy keys out of automatic CI. Update [the roadmap](ROADMAP.md) when scope, evidence or release status changes. Use LF endings to preserve file hashes.
