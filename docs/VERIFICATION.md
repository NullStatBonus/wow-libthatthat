# Testing the library

Building an addon? Start with the [TrailKit walkthrough](../skills/ltt-addon-quickstart/references/first-addon.md) or [verify your packaged files](TOOLING.md#existing-hosts). These checks are for working on LTT itself. See [contributor prerequisites](../CONTRIBUTING.md).

`make test` runs the standard, CheckThat, policy and spec suites. Run `make test-ace` separately for Ace3. Missing tools and incomplete test matrices fail the run. CheckThat and Conftest are offline development dependencies only.

| Target | Evidence |
|---|---|
| `make test-standard` | LuaJIT contracts, frozen minors 1–16, compatible synthetic revisions and pinned sample installs |
| `make test-ace ACE_LIBS="$ACE_LIBS"` | Real Ace3 settings, profile persistence and minor 8 through 18 → 19 → original rollback across both clients |
| `make test-ct` | CheckThat level 11 fake clients on fresh direct and XML installs, strict and HIGH confidence. Override the toolkit with `make test-ct CT=/path/to/ct`. |
| `make check-policy` | Conftest unit tests, independent runtime traces and six temporary source mutations |
| `make check-specs` | Strict OpenSpec validation |
| `make pair` | Offline upgrade-pair and planted-bug checks on both clients, plus `build/LTTPair.zip` and `build/ltt-pair.ct` for live runs |
| `make acceptance PROJECTS=/path/to/projects CT=/path/to/ct` | Required pre-release check at CheckThat level 11 (with Blizzard UI code). It runs across the owner's seven addons, CheckThat included, on both clients, alone and together with `!LTTLatest`. Use CheckThat `main` at `4ccb501d` or newer (after 1.8.1). The check needs this version because it loads the real CheckThat addon beside the others. Results go to `build/acceptance`. |

[CheckThat cases](../tests/ct/test_embeds.lua) cover missing runtime CheckThat, reload, hidden surfaces, late text, stale clicks, combat, text edits and release. The copy test uses a small widget adapter over a fake-client EditBox. CheckThat dispatches key-down and key-up only, so the test invokes the installed Escape script directly. The optional real AceGUI check exercises widget pooling separately. No in-game plan, player logs or CheckThat addon install are needed.

[Holdout observations](../tests/holdout/observe.lua) run in a fresh process without importing the standard fixtures or reading their results. [Rego](../policy/embed.rego) owns the expected traces for revision, duplicate registration, rendering, invalid inputs, transactions, copy selection, cleanup and side effects. The gate rejects missing or extra fields and malformed values. It verifies each intentional regression fails its designated rule using a temporary copy. Review trace changes with the contract. Never regenerate the expected policy from a candidate run. The holdout is separate and visible in this repository.

## Release candidate checks

Use `make samples` for inspectable fixture installs in a fresh `build/samples/` directory. Run `make test-ct` to build and smoke-test `build/LTTReleaseCheck.zip`. Extract its single folder into Interface/AddOns on a test client. Type `/lttchat` to review bracketed titles or `/lttchat log` for six synthetic timestamped log lines. Type `/lttcheck` and switch between KeepThat (appearance), SellThat (price and buttons), Closest Vendor and CheckThat (trackers), About (diagnostics), Sales (nested scrolling and drawer) and Prompts (confirmations). The fixture uses synthetic data and has no saved variables. Its library can win LibStub while enabled. Remove the folder and reload after testing.

Type `/lttcheck15` to try the [eleven new interactions](GALLERY.md#review-both-clients). Settings links require Ace3. The CI review ZIP includes the required modules. The minimal local build expects them to be loaded already.

For an optional local consumer check, run `make test-consumers` with sibling clones of wow-keepthat, wow-sellthat, wow-closest-vendor, wow-dontdothat and wow-checkthat containing the [pinned commits](COMMUNICATIONS.md#run-locally). It runs the [chat, merchant and auction checks](COMMUNICATIONS.md) on both clients, observes the actual dependency order, then runs 440 standalone and mixed cells, four simultaneous notice cases and two normal dependency cases. The reversed order disables optional dependencies only for stress testing. Don’t Do That #122 tracks the existing overlap. The suite rejects increases in the default heights.

[Release CI](../.github/workflows/verify.yml) checks out only LTT. It verifies the pinned CheckThat toolkit and upstream Ace3, then tests library behavior, browser interactions, both clients, rollback, two [generated starters](TOOLING.md), documentation examples and packaging.

**Optional consumer verification** · In GitHub Actions select [Consumer verification](../.github/workflows/consumers.yml) → Run workflow. The default uses public hosts including a test-only Closest Vendor embed. The repository owner may select `sellthat` to run the private matrix and ten manifest inventories using `SELLTHAT_READ_ONLY_KEY`. Both modes exercise the CheckThat player addon, replay previous saved runs and reject a deliberately incorrect LibStub winner on each client. Consumer checks run only on request, independently of release CI. See [roadmap and evidence](../ROADMAP.md).
