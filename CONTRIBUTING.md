# Contributing

For addon integrations, make the [audit](docs/ADOPTION.md#start-with-an-audit) the first task in the host issue. Link the findings from the [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) and follow the [integration contract](docs/INTEGRATION.md). Open an OpenSpec change for a behavior or API change. Include a failing consumer scenario before modifying the runtime.

## Local workflow

Use LuaJIT (Lua 5.1), Python 3.9+, Git and make. `make test-standard` runs without addon checkouts. Use OpenSpec 1.14.3 and Conftest 0.71.1 for `make verify`. Run `make test` with the pinned CheckThat 1.6.0 checkout for the additional offline client gate. Never report a skipped gate as passing. No game account, player data or network is required by these suites.

- [Runtime](LibThatThat-1.0.lua) stays in one embeddable file. No addon-specific imports, global UI state, event loops, profile access or required Ace dependency on load.
- [Host examples](samples/) and [packager](tools/embed.py) form the consumption path. [Tests](tests/) cover behavior and isolated direct/XML installs. [Policy](policy/) checks independently observed behavior. Keep negative mutations independent of implementation expectations.
- [OpenSpec](openspec/changes/) contains decisions and acceptance checks. [Historical research](RESEARCH.md), [review choices](walkthrough.html) and [visual preview](preview.html) explain the constraints. [Pilot](pilots/README.md) is optional and requires a sibling checkout.

### Development and final verification

During development select one behavior, for example `make test-fast FOCUS="visible row updates"`. Use the smallest relevant command for non-simulator work. `make ci` checks standard units, pins, policies, package integrity and a two-client startup scenario from the extracted review ZIP.

Only when work is complete, run `make verify-release` from the committed checkout. This runs the CI checks, browser cases and full integration tests, including starter builds, input, real Ace3 and rollback. For local dependencies follow the pinned versions and checksums in [verify.yml](.github/workflows/verify.yml). Set `CT` to the CheckThat executable, `LTT_CACHE` to the starter archive directory, `ACE_LIBS` to the staged Ace3 checkout and both UI source variables as described below. Set `NODE_PATH` to the directory containing playwright-core and install its Chromium browser. Use `make verify-status` before merge. Local pass records live under `git rev-parse --git-path verified-release` and apply only to that clean commit. A manual workflow run cannot supply this local record.

For coordinated work run `python3 tools/verify-family.py /path/to/projects` from this checkout after all six candidates are complete. The parent directory should contain the five addon checkouts named wow-checkthat, wow-keepthat, wow-sellthat, wow-closest-vendor and wow-dontdothat. Use each project's documented dependencies and set `GATE_BASE` to CheckThat's PR base when needed. Check the six records with `--status`. Rerun `make verify-release` in any changed repository. The separate pinned consumer matrix tests historic versions and remains manual.

## Submit a change

1. Preserve dot calls, returned values and active controllers. For a compatible runtime change, freeze the last shipped Lua as a test fixture and raise the integer minor. Use a new major for a breaking API. Update the builder, version assertions, policy and changelog together.
2. Review source diffs before refreshing pins with `shasum -a 256 vendor/LibStub.lua LibThatThat-1.0.lua LICENSE > SHA256SUMS`. Preserve third-party headers. Never update pins to silence a failure.
3. Run `make verify` and the additional offline gate when available. Exercise [real AceGUI](RETROFIT.md#verification) if changing copy behavior. Test the builder on a clean commit. Confirm packaging excludes development files.
4. Include the OpenSpec change, test results and limitations in the PR. Separate simulated evidence from native gameplay results. Do not commit generated packages, credentials, local skills or player reports.

For `make test-ace`, run `python3 tools/ui_source.py --prepare era` and `python3 tools/ui_source.py --prepare forever` from the pinned CheckThat checkout. Export both printed CT_UI_SOURCE paths. AceGUI and AceConfigDialog create game tooltips at load time. The pinned UI source provides the Era tooltip initializer. The offline suite requires both providers and keeps strict checks enabled. No UI source enters addon packages.

Original library code and documentation use the [MIT license](LICENSE). LibStub retains its public-domain notice. Existing third-party material remains subject to its own terms.

The [verification workflow](.github/workflows/verify.yml) checks PRs and main once. Manual dispatch adds the exhaustive suites. Both paths use only LTT and pinned test tools. Run OpenSpec and policy locally. The [consumer matrix](README.md#release-candidate-checks), prior-run replay and inventory are manual. Keep addon checkouts and deploy keys out of automatic CI. Update [the roadmap](ROADMAP.md) when scope, evidence or release status changes. Use LF endings to preserve file hashes.
