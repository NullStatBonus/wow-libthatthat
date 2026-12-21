# LibThatThat

**1.0.17** · [Generate an addon](docs/TOOLING.md) · [Review the working examples](docs/foundation/index.html) · [Qualification and live checks](tasks/ux-foundation/qualification.md)

Embed **minor 17** in a World of Warcraft addon to share [companion windows](docs/INTEGRATION.md#companion-windows), interactive tutorials, settings presentation, descriptive choices, toast layout, surface opacity, position changes, copy windows and version reporting. One Lua implementation, no standalone addon, event loop, SavedVariables or runtime downloads. Use [native copy windows](docs/BUTTONS.md#native-snapshots) and [rendered settings pages](docs/SETTINGS.md#rendered-pages) without a GUI framework. Existing Ace integrations retain their original entry points. See the [five adoption plans](docs/ADOPTION.md).

[![TrailKit supplies tracker showing three low items, Linen cloth selected at 2 of 8, and the selection callback note](skills/ltt-addon-quickstart/assets/images/example.png)](skills/ltt-addon-quickstart/references/player-tasks.md#supplies)

*Illustrative browser mockup using fictional TrailKit inventory.* [Download review.html](skills/ltt-addon-quickstart/assets/review.html) and open it locally to try five interactive controls without launching the game. Select **Healing potion**, then click **Simulate restock** to watch the list update and empty out.

## Pick a starting point

- **New to LTT?** [Build TrailKit](skills/ltt-addon-quickstart/references/first-addon.md), a complete working addon with settings, profiles, dual-client tests and a verified ZIP.
- **Have an existing addon?** [Add one progress bar](docs/INTEGRATION.md) in a few minutes with no Ace3 dependency.
- **Using a coding agent?** [Install the optional quickstart skill](docs/AGENT-GUIDE.md) to audit your addon, build a browser preview and verify the packaged ZIP.
- **Looking for a specific widget?** [Open the author handbook](docs/README.md) or browse the [player task recipes](skills/ltt-addon-quickstart/references/player-tasks.md).

## See what it takes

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
local _, ns = ...
local lib, why = ns.LTTProvider(15, "NewTracker")
if not lib then print("Tracker unavailable", why) return end

local rows = {
    {id = "linen", title = "Linen cloth", trailing = "2 / 8"},
}
local list = assert(lib.NewTracker(UIParent, {
    search = false,
    rowHeight = 20,
    empty = "Stocked up",
    items = function() return rows end,
    select = function(id) print("Inspecting", id) end,
}))
list.frame:SetPoint("CENTER")
assert(list.Refresh(300, 80))
```

The three levels and optional final edge level must be finite numbers in [0,1]. An omitted edge follows the background. Resolve defaults, legacy units and percentages locally. Every role is optional. Pass a plain table keyed by fill, edge, accent, text and icon. Only named roles run, in that order. Direct decoration requires SetAlpha, Hide and Show. Zero hides it, positive sets alpha then shows it. Ink only receives SetAlpha. Supply dedicated layers only. Never pass a parent, an optional indicator or both a group and its children for the same alpha.

## More built-in screens

| [Compare daily totals](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [Manage settings profiles](docs/PROFILES.md) |
| --- | --- |
| [![TrailKit daily bar chart and matching totals table with Tuesday selected at 18 items in both views](skills/ltt-addon-quickstart/assets/images/days.png)](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [![TrailKit settings Profiles page showing the six standard rows for switching, resetting, creating, choosing, copying and deleting profiles](skills/ltt-addon-quickstart/assets/images/skill-profile.png)](docs/PROFILES.md) |
| Link a bar chart and data table with one shared row ID. | Mount the shared six-row Profiles page over AceDB or your own store. |

Browser mockups illustrate layout and interaction only. Always check fonts, sizing, focus and native input in both game clients before shipping.

## Target version and upgrade note

Embed [v1.0.16](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.16) (LibStub minor **16**). Keep the [MIT license](LICENSE) beside LTT and [verify your ZIP](docs/TOOLING.md#existing-hosts). Add Ace3 only for features that need it, such as Ace-registered settings pages or `NewCopyWindow`.

Upgrading from an older LTT release? **Profiles now requires `NewProfilesPage`.** Any Ace-rendered or custom Profiles page shows an unavailable notice on minor 16. [Migrate your Profiles page](docs/PROFILES.md#mount-once) before releasing.

[Settings windows](docs/SETTINGS.md) · [Standalone controls](docs/STANDALONE.md) · [Collections](docs/COLLECTIONS.md) · [Build and troubleshoot](docs/TOOLING.md) · [Browser examples](docs/EXAMPLES.md) · [Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Contribute](CONTRIBUTING.md) · [MIT license](LICENSE)
