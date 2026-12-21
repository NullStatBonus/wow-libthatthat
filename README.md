# LibThatThat-1.0

**1.0.17** · [Generate an addon](docs/TOOLING.md) · [Review the working examples](docs/foundation/index.html) · [Qualification and live checks](tasks/ux-foundation/qualification.md)

Embed **minor 17** in a World of Warcraft addon to share [companion windows](docs/INTEGRATION.md#companion-windows), interactive tutorials, settings presentation, descriptive choices, toast layout, surface opacity, position changes, copy windows and version reporting. One Lua implementation, no standalone addon, event loop, SavedVariables or runtime downloads. Use [native copy windows](docs/BUTTONS.md#native-snapshots) and [rendered settings pages](docs/SETTINGS.md#rendered-pages) without a GUI framework. Existing Ace integrations retain their original entry points. See the [five adoption plans](docs/ADOPTION.md).

[Shared Profiles page](docs/PROFILES.md) · [Command styles and copy windows](docs/BUTTONS.md) · [Standard logging](docs/LOGGING.md) · [Local chat](docs/COMMUNICATIONS.md#local-chat-api) · [Bag tint and live Shift](docs/ITEM-PARITY.md) · [Shared presentation and migration](docs/SHARED.md) · [Standalone controls and charts](docs/STANDALONE.md) · [Shared widgets](docs/WIDGETS.md) · [UI readiness audit](docs/UX-AUDIT.md) · [Collection browser](docs/COLLECTIONS.md) · [Install and integrate](docs/INTEGRATION.md) · [Complete example](samples/Integration.lua) · [Approved preview](preview.html) · [Contribute](CONTRIBUTING.md) · [Changes](CHANGELOG.md) · [MIT](LICENSE)

The library renders into your frames. Your addon owns localized text, profiles, navigation policy, expiration, animation, triggers, game actions and approval policy. LTT presents the standard profile confirmations. A complete adoption includes the settings and domain views in the [consumer issues](openspec/changes/plan-addon-adoption/tasks.md). No consumer is migrated by installing these files.

See the [eleven interactive examples](docs/GALLERY.md) for new list, menu, placement, input, settings and progress APIs. See the [release roadmap](ROADMAP.md) for planned releases, compatibility gates and developer tooling.

## Start here

[What do you want the player to do?](skills/ltt-addon-quickstart/references/player-tasks.md) matches five player tasks to runnable Lua. [Try the offline examples](skills/ltt-addon-quickstart/assets/review.html) or [install the optional agent skill](skills/ltt-addon-quickstart/references/first-addon.md#optional-agent-setup).

1. [Audit the addon](docs/ADOPTION.md#start-with-an-audit) and record the findings in its integration issue. For visual changes, complete the [browser approval](docs/ADOPTION.md#browser-approval-before-addon-implementation) before implementation.
2. Pin a reviewed commit of this private repository. Run `python3 tools/embed.py build/embed --revision "$PIN"` from that checkout, adding `--ace /path/to/loaded/Libs` for Ace3 hosts. Use a **new** staging directory.
3. Merge the generated files into the addon package using the [load order](#embed-contract). Keep the license. Ship one copy of LibStub.
4. Use the [settings and About example](samples/Integration.lua) and the [API guide](docs/INTEGRATION.md). Test a clean install before testing mixed versions.

Run `make verify` for the local Lua, packaging, Rego and OpenSpec suites. Run `make test` to include the offline CheckThat tool. [Contributor setup](CONTRIBUTING.md) lists dependencies. `make samples` writes inspectable fixtures under a new `build/samples/`. These exercises use simulated frames. Native rendering, client input and protected actions require in-game verification on both clients.

## Test gates

`make test` runs all four gates. Missing tools and incomplete test matrices fail the run. CheckThat and Conftest are offline development dependencies only.

| Target | Evidence |
|---|---|
| `make test-standard` | LuaJIT contracts, frozen minors through 16, compatible synthetic revisions and pinned sample installs |
| `make test-ace ACE_LIBS=../wow-keepthat/KeepThat/Libs` | Real Ace3 settings, profile persistence and minor 8 through 16 → 17 → original rollback across both clients |
| `make test-ct` | CheckThat level 9 fake clients on fresh direct and XML installs, strict and HIGH confidence. Conftest checks [layout coverage](docs/LAYOUT.md) per client. Override the toolkit with `make test-ct CT=/path/to/ct`. |
| `make check-policy` | Conftest unit tests, independent runtime traces and six temporary source mutations |
| `make check-specs` | Strict OpenSpec validation |

[CheckThat cases](tests/ct/test_embeds.lua) cover missing runtime CheckThat, reload, hidden surfaces, late text, stale clicks, combat, text edits and release. The copy test uses a small widget adapter over a fake-client EditBox. CheckThat dispatches key-down and key-up only, so the test invokes the installed Escape script directly. The optional [real AceGUI check](RETROFIT.md#verification) exercises widget pooling separately. No in-game plan, player logs or CheckThat addon install are needed.

[Holdout observations](tests/holdout/observe.lua) run in a fresh process without importing the standard fixtures or reading their results. [Rego](policy/embed.rego) owns the expected traces for revision, duplicate registration, rendering, invalid inputs, transactions, copy selection, cleanup and side effects. The gate rejects missing or extra fields and malformed values. It verifies each intentional regression fails its designated rule using a temporary copy. Review trace changes with the contract. Never regenerate the expected policy from a candidate run. The holdout is separate and visible in this repository.

### Release candidate checks

Run `make test-ct` to build and smoke-test `build/LTTReleaseCheck.zip`. Extract its single folder into Interface/AddOns on a test client. Type `/lttchat` to review bracketed titles or `/lttchat log` for six synthetic timestamped log lines. Type `/lttcheck` and switch between KeepThat (appearance), SellThat (price and buttons), Closest Vendor and CheckThat (trackers), About (diagnostics), Sales (nested scrolling and drawer) and Prompts (confirmations). The fixture uses synthetic data and has no saved variables. Its library can win LibStub while enabled. Remove the folder and reload after testing.

Type `/lttcheck17` in the disposable review addon to import a practice plan. Choose a recent plan or paste `TRAIL-17`. Open the practice report mid-edit and press Escape. The draft should still have focus.

Try `/ltttracker` for [CheckThat and Closest Vendor row actions](docs/TRACKERS.md), `/lttreport finance` for [report details](tasks/ux-foundation/m5.md) and `/lttdecision item` for [one-time actions and lasting exceptions](tasks/ux-foundation/m6.md). All three use practice data.

Type `/lttcheck15` to try the [eleven new interactions](docs/GALLERY.md#review-both-clients). Settings links require Ace3. The CI review ZIP includes the required modules. The minimal local build expects them to be loaded already.

For an optional local consumer check, run `make test-consumers` with sibling clones of wow-keepthat, wow-sellthat, wow-closest-vendor, wow-dontdothat and wow-checkthat containing the [pinned commits](docs/COMMUNICATIONS.md#run-locally). It runs the [chat, merchant and auction checks](docs/COMMUNICATIONS.md) on both clients, observes the actual dependency order, then runs 440 standalone and mixed cells, four simultaneous notice cases and two normal dependency cases. The reversed order disables optional dependencies only for stress testing. Don’t Do That #122 tracks the existing overlap. The suite rejects increases in the default heights.

[Release CI](.github/workflows/verify.yml) checks out only LTT. It verifies the pinned CheckThat toolkit and upstream Ace3 and Foundry, then tests library behavior, browser interactions, both clients, rollback, three managed [starter setups and a temporary tracker](docs/TOOLING.md), documentation examples and packaging.

**Optional consumer verification** · In GitHub Actions select [Consumer verification](.github/workflows/consumers.yml) → Run workflow. The default uses public hosts including a test-only Closest Vendor embed. The repository owner may select `sellthat` to run the private matrix and ten manifest inventories using `SELLTHAT_READ_ONLY_KEY`. Both modes exercise the CheckThat player addon, replay previous saved runs and reject a deliberately incorrect LibStub winner on each client. Consumer checks run only on request, independently of release CI. [Roadmap and evidence](ROADMAP.md).

## Embed contract

Copy the pinned files below into **each** host. In both Host_Vanilla.toc (11509) and Host_Camelot.toc (16001), use this order directly, or list embeds.xml then Host.lua and place the three scripts in XML Script elements in the same order. See [package builder](tests/packages.py) and [host examples](samples/).

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Host.lua
```

[SHA256SUMS](SHA256SUMS) pins the exact source bytes. LibStub minor 2 comes unchanged from SellThat 0.23.0, base 6cde7cd, SellThat/Libs/LibStub/LibStub.lua. Its [source header](vendor/LibStub.lua) declares public domain and retains author credits. All five reviewed copies matched. Original LibThatThat code is [MIT licensed](LICENSE), credited to NullStatBonus. Third-party code retains its own terms. Record source revision, license, digest and patch history with every pin. Verify terms before copying third-party code. Never silently patch a shipped minor.

Increase integer minor for every compatible change. Preserve signatures, return conventions and existing controllers. Breaking changes require a different major. Validate dependencies before NewLibrary because registration has no rollback. Equal or older copies return immediately. Retain the library table and look up functions at call time. Newer copies replace functions in place. Old controllers finish using their original closures.

Check capabilities before binding, as in [Vendor](samples/Vendor.lua#L1) and [Warning](samples/Warning.lua#L1). Missing or insufficient copies leave sample hooks unset. A real host should retain its existing local path or disable the affected feature and report through its own UI. Never depend on another addon loading first. Verify the package independently even when runtime lookup succeeds.

## Settings in minor 17

Use [one LTT window](docs/SETTINGS.md#form-pages) for commands and [Game Settings](docs/LAUNCHERS.md). Start with direct fields. If the addon already has a registered tree, [bind selected fields](docs/REGISTRY.md) to the original callbacks. Profiles always uses [the shared page](docs/PROFILES.md).

[Compare the layouts](docs/foundation/settings.html#kt/compare) or run `/lttforms` in the review addon. Check Bank under Wrap, then open Expand to see the same selection.

## Copy windows

Minor 14 adds [visible keyboard focus, disabled feedback, status tones and an optional primary footer action](docs/BUTTONS.md#action-states). Minor 13 gives `NewCopyWindow` the [shared window and action appearance](docs/BUTTONS.md). The original minor 2 calls still work. See the [retrofit guide](RETROFIT.md) for the host adapter, version checks, fallback, single-release handoff and in-game tests. Surface and movement APIs are unchanged.

## Surface

[Recessed actions](docs/BUTTONS.md#secondary-actions) · [Independent controller opacity](docs/BUTTONS.md#independent-opacity) · [Close in a custom header](docs/CLOSE.md). In the review addon, type `/lttstyle` and open the comparison. Change each channel in one window while the other stays visible.

```lua
local ok, reason = lib.ApplySurface({
    fill = frame.fill, edge = frame.border,
    text = frame.label, icon = frame.icon,
}, cfg.backgroundPercent / 100, cfg.textPercent / 100, cfg.iconPercent / 100)
if not ok then report(reason) end
```

The three levels and optional final edge level must be finite numbers in [0,1]. An omitted edge follows the background. Resolve defaults, legacy units and percentages locally. Every role is optional. Pass a plain table keyed by fill, edge, accent, text and icon. Only named roles run, in that order. Direct decoration requires SetAlpha, Hide and Show. Zero hides it, positive sets alpha then shows it. Ink only receives SetAlpha. Supply dedicated layers only. Never pass a parent, an optional indicator or both a group and its children for the same alpha.

A role may instead be a function of (alpha, visibleDecoration). The second argument is false for ink. Handle backdrop restoration, texture tint, static accent factors, lists and semantic visibility locally. Return false or throw to signal failure. All direct methods are checked before dispatch. Errors inside renderers can leave partial changes. Repaint from authoritative settings on recovery and on attachment of new rows, even at unchanged levels. No caching or implicit retry. Failures return nil plus `surface` for invalid arguments, the role for an invalid target or rejected callback, or the thrown error.

## Move

[Vendor.bind](samples/Vendor.lua#L23) shows explicit restart. [Warning.bind](samples/Warning.lua#L18) keeps the same preview on repeated Begin. Each controller takes eight synchronous callbacks, called without a receiver.

```lua
local move, reason = lib.NewMove(callbacks)
if not move then return report(reason) end
local id, err = move.Begin()
if not id then return report(err) end
-- Bind these closures to this preview only.
local function done() return move.Done(id) end
local function cancel() return move.Cancel(id) end
```

Use pure owner() and locked() queries. Return a fresh opaque generation object on every profile transition, reset, copy or storage replacement, even A → B → A. Return the same object while stable. Missing ownership refuses entry. Only literal false unlocks. Include combat restrictions. The host signals Cancel on Escape, hide, lock, profile change or real warning. Switch authoritative state before restoration on profile change. Capture the original id in delayed handlers. Never resolve a late click against the latest id.

preview(id) builds disposable UI. stop() ends dragging. candidate() reads and validates the stopped anchor, point names, finite offsets, scale and clamping. Return a complete fresh placement or nil. The controller checks generation and lock again immediately before commit(point, generation). Validate before mutation and replace one saved slot atomically. Keep these checks synchronous. apply() restores current saved state. finish(success) discards preview references and handlers even after partial setup. Make cleanup safe after any failure.

Begin returns the session, Done and Cancel return true on success. Failures return nil and a reason. Stale or nested transitions have no effect. Action callbacks may return nothing on success, false on rejection or throw. Cleanup attempts each remaining step once and reports the first failure. finish receives true only for confirmation successful through apply. A failed confirmation may already have written. Read back storage, never retry automatically. No rollback guarantee after mutation.

A missing callback returns its key. Begin reports `busy`, `owner` or `locked`. Repeated Begin returns the same session while eligible and cancels it on owner or lock failure. Completion rejects stale or nested calls with `inactive`. Action refusal returns `rejected`. Callback errors propagate as reasons.

See [fixture results and adoption gates](EVIDENCE.md).

## Visual review

Compare [SellThat and KeepThat choice cards](choice-cards.html) locally. The proposed shared style is a browser mockup.


Open [SellThat tutorials](tutorials.html) locally. Choose Sell Your Bags, Buy to Vendor or Buy to Resell. Use Next and Finish in the tooltip. Highlighted controls also advance the tour. Back, Skip and Restart are available. Escape skips. These offline mockups use invented prices and a practice-only Check profit button. See [NewTutorial](docs/INTEGRATION.md#tutorials) for the in-game API.

Open [walkthrough.html](walkthrough.html) directly in a browser. Compare three options per element, add notes, then use **Review & copy**. **Fill unanswered** keeps your existing votes. Paste the summary into chat. The preview runs offline and never changes game settings.

## Selected preview

Open [preview.html](preview.html) directly. **45 selections** jumps to a chosen treatment. **Copy tweaks** gathers notes across the 31 scenes. The preview uses an offline snapshot. The illustrations, example progress and layout approximate the game. No game API calls, profile writes or connections to the source folders.

Choose any addon and press **Settings** to see a representative SellThat-style page. Strategy and notification styles use large explanatory buttons. Other controls stay compact. Pages without implemented examples appear as muted labels. **Diagnostics** in Don’t Do That, **Copy item ID** in KeepThat Materials and **Export results** in CheckThat Summary preview the three copy formats.

The real examples combine separate sources and dates. They do not describe one character or session.

- Closest Vendor uses a recorded sell trigger with 0 free slots, 87% durability and 2,541 bullets. Alternative names, coordinates and capabilities come from Data/Vendors.lua for Stormwind, map 1453. The checkmark identifies the preview default. No nearest-vendor computation runs here.
- KeepThat uses the exact UI/Toast.lua demo stack, material IDs 12360, 14047 and 12359. Counts of 1, 20 and 5 are demo quantities. Data/Catalog_Era.lua provides recipe inputs for 16660 and 18401. The tooltip examples do not claim current inventory.
- Don’t Do That uses UI/Demo.lua and Data/TrainerPrices.lua for spells 10059, 7322 and 130. The copy box reformats two recorded projections from the saved ledger. They are separate from the trainer scenario.
- SellThat uses the Auctionator posting archive for IDs 14409, 10940, 2589 and 2771. The [Stonecloth Cape item record](https://legacyofwarcraft.com/db/classic/item/14409.html) identifies 14409. Dates are UTC. Each observation is a posting, including repeat listings. Listed totals equal asking price times quantity. No completed sale, current opportunity or collected proceeds can be inferred.
- CheckThat uses the WoW Forever version of plans/keepthat.display.yaml, including both Do and all three Expect lines for kt.s3.1. The independent summary uses the saved 0.17 run with digest fd7df5ec. Its 22 final step records include 14 passed, 1 partial, 2 failed, 1 skipped, 3 deselected and 1 inapplicable. Attempts are excluded from totals.

Saved examples are limited to selected fields from the local shared-addon-resources/saved archive. No account names, character names, entire logs or SavedVariables files are included.
