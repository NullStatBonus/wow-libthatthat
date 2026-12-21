# Contributing

For addon integrations, make the [audit](docs/ADOPTION.md#start-with-an-audit) the first task in the host issue. Link the findings from the [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) and follow the [integration contract](docs/INTEGRATION.md). Open an OpenSpec change for a behavior or API change. Include a failing consumer scenario before modifying the runtime.

## Local workflow

Run [focused checks](docs/LAYOUT.md#choose-focused-checks) locally and leave full suites to CI. Skip browser testing for flows that pass offline with HIGH confidence on both clients.

For player-facing changes, [prepare the playtest](AGENTS.md) as soon as focused offline checks pass. CI runs in parallel. An authorized install can use an unmerged candidate. Check the installed files, report the version and wait for explicit owner playtest approval and green CI before merging.

Use LuaJIT (Lua 5.1), Python 3.9+, Git and make. `make test-standard` runs without addon checkouts. Use OpenSpec 1.14.3 and Conftest 0.71.1 for `make verify`. The full `make test` target includes the additional offline client gate with CheckThat CLI 1.5.0 installed. Never report a skipped gate as passing. No game account, player data or network is required by these suites.

- [Runtime](LibThatThat-1.0.lua) stays in one embeddable file. No addon-specific imports, global UI state, event loops, profile access or required Ace dependency on load.
- [Host examples](samples/) and [packager](tools/embed.py) form the consumption path. [Tests](tests/) cover behavior and isolated direct/XML installs. [Policy](policy/) checks independently observed behavior. Keep negative mutations independent of implementation expectations.
- [OpenSpec](openspec/changes/) contains decisions and acceptance checks. [Historical research](RESEARCH.md), [review choices](walkthrough.html) and [visual preview](preview.html) explain the constraints. [Pilot](pilots/README.md) is optional and requires a sibling checkout.

## Submit a change

1. Preserve dot calls, returned values and active controllers. For a compatible runtime change, freeze the last shipped Lua as a test fixture and raise the integer minor. Use a new major for a breaking API. Update the builder, version assertions, policy and changelog together.
2. Review source diffs before refreshing pins with `shasum -a 256 vendor/LibStub.lua LibThatThat-1.0.lua LICENSE > SHA256SUMS`. Preserve third-party headers. Never update pins to silence a failure.
3. Check CI results for `make verify` and the offline client gate. Exercise [real AceGUI](RETROFIT.md#verification) if changing copy behavior. Test the builder on a clean commit. Confirm packaging excludes development files.
4. Include the OpenSpec change, test results and limitations in the PR. Separate simulated evidence from native gameplay results. Do not commit generated packages, credentials, local skills or player reports.

For `make test-ace`, run `python3 tools/ui_source.py --prepare era` and `python3 tools/ui_source.py --prepare forever` from the pinned CheckThat checkout. Export both printed CT_UI_SOURCE paths. AceGUI and AceConfigDialog create game tooltips at load time. The pinned UI source provides the Era tooltip initializer. The offline suite requires both providers and keeps strict checks enabled. No UI source enters addon packages.

Original library code and documentation use the [MIT license](LICENSE). LibStub retains its public-domain notice. Existing third-party material remains subject to its own terms.

The [release workflow](.github/workflows/verify.yml) uses only LTT and pinned test tools. It covers standard tests, browser interactions, CheckThat on both clients, real Ace3 rollback, generated addons and packaging. Run OpenSpec and policy locally. The [consumer matrix](README.md#release-candidate-checks), prior-run replay and inventory are manual. Keep addon checkouts and deploy keys out of automatic CI. Update [the roadmap](ROADMAP.md) when scope, evidence or release status changes. Use LF endings to preserve file hashes.
