# Integrate LibThatThat-1.0 minor 17

First, [audit the addon and record the findings](ADOPTION.md#start-with-an-audit). Use the audit to choose the APIs and identify which player tasks need a browser review.

Start a new addon with [the generator](TOOLING.md). Minor 17 adds [rendered settings](SETTINGS.md#rendered-pages) and [native copy](BUTTONS.md#native-snapshots). Both run without a GUI framework. An existing host keeps its startup, events and store.

Use [NewProfilesPage](PROFILES.md) for one consistent settings page and confirmation flow across addons. Require minor 16 for this descriptor.

The [minor 15 gallery](GALLERY.md) maps eleven player tasks to public methods and runnable examples. Require minor 15 for these calls. For this release use the [reviewed minor 17 pin](ADOPTION.md#reviewed-pins-and-rollback) and verify the packaged copy against its SHA256SUMS.

[Command styles and copy windows](BUTTONS.md) default to Raised Steel for every host. Authors can opt into a different style on their own windows. Use [action states](BUTTONS.md#action-states) for a single recommended next step and explicit keyboard focus.

Use [NewLogger](LOGGING.md) to bind local history, levels, debug recording and log command actions to the host. Use [FormatChatLine](COMMUNICATIONS.md#local-chat-api) for local replies with a shared title, literal text and explicit trusted game links.

See [item presentation](ITEM-PARITY.md) for optional tint layers and native Shift refresh.

See [shared presentation](SHARED.md) for minor 10 capabilities, lifecycle and fallback.

See [starter and packaging](TOOLING.md) for a complete project. Generated Versions.lua exposes `local lib, minorOrReason = ns.LTTProvider(9, "NewControl")`. Check at use time. Failure returns nil and `missing`, `older` or the missing method name. Disable only the affected feature. For diagnostics, add `features={{id="exact",method="NewFieldRow",minimum=9,title="Exact editing"}}` to the LTT pin in memory before passing pins to NewAbout and VersionReport. Localize titles. Source and SHA describe the embedded copy. Active provenance remains unknown.

Use one reviewed pin and ship one complete change per addon. The [preview](archive/mockups/preview.html) shows the requested product experience. The shared library implements presentation primitives. Each addon session supplies its domain-specific pages, content and actions.

## Choose the settings entry point

| Existing host | Integration |
| --- | --- |
| Session-only tool or existing store | Use [direct fields](SETTINGS.md#direct-callbacks-without-ace) with the host's scope and write callbacks. No Ace modules required. |
| New managed settings | Load LibStub, CallbackHandler and AceDB. Add [shared Profiles](PROFILES.md) next to the native pages. |
| Registered options | Add AceConfigRegistry and the [named bindings](REGISTRY.md). Reuse the original handler and paths. Render the declared pages through `native=true`. |
| Legacy AceConfigDialog | [Existing callers](SETTINGS.md#installation-and-lifetime) retain their previous dependencies during migration. Replace an entire ordinary page at a time. Keep Profiles exclusively in LTT. |

For an AceDB host the minimum database setup after loading its saved variable is `local db=LibStub("AceDB-3.0"):New("TrailKitDB", {profile={greet=true}}, true)`. Supply the variable in each manifest. The [starter adapter](../samples/starter/ProfileActions.lua) shows profile ownership and [Main.lua](../samples/starter/Main.lua) shows window construction. Keep the same database name, defaults and keys during migration.

Create one window per addon. Route [Game Settings and commands](LAUNCHERS.md) to that instance. Check for `NewFormPage`, `NewSettingsRegistry` and `NewSettingsLauncher` only where each is needed. A missing category API must leave the slash command available. Verify both clients, changed profiles, stale decisions, drafts and Retry before replacing a route.

## Package a copy

Use Git and Python 3.9+ at build time. A player needs only the resulting addon. Choose a reviewed 40-character SHA from this repository and save it in the consumer build configuration. Do not resolve a moving branch during packaging.

```sh
git clone https://github.com/NullStatBonus/wow-libthatthat.git
cd wow-libthatthat
git checkout --detach "$PIN"
python3 tools/embed.py build/embed --revision "$PIN" --ace /path/to/host/Libs
```

Omit `--ace` for a host without Ace3. Point it at the exact module tree you ship and load. The builder reads nested Ace*-3.0.lua declarations, including AceConfig submodules. It rejects unrecognized declarations and duplicates. A partially loaded upstream Ace distribution will overstate the inventory. Stage only loaded modules. Check versions against the packaged manifests.

The builder checks HEAD and source bytes against the requested revision and [checksums](../SHA256SUMS), then writes into a new directory. Review the tool in a clean checkout. Record the tag when available, full commit, checksums and license in the addon repository. Keep credentials outside the package. Check in the verified output if downstream builds run offline.

Merge the generated Libs tree into the addon staging tree. Compare an existing LibStub with the pinned copy before reusing it. Include the MIT file beside the library. Load the following scripts once per addon in both the Vanilla and Camelot manifests, before host initialization. Keep existing Ace modules in dependency order and load AceGUI widgets before opening copy windows.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
```

For XML use Script file entries in the same order. The generated Versions.lua runs even when a newer library wins. It writes only to the addon's private namespace. [Package examples](../tests/packages.py) cover both formats.

## Bind the UI

Use [standalone settings](SETTINGS.md) for the shared dark and gold experience, AceConfig pages, custom content and Profiles. Follow the [per-addon implementation plans](ADOPTION.md). The earlier fixed helpers remain available.

Use [samples/Integration.lua](../samples/Integration.lua) as a host adapter. Copy it into the host or adapt its functions. Load it after Versions.lua. Use dot calls throughout. Provide two host-created frames, a settings viewport and a toast anchor. The following example assumes an English locale and an existing profile accessor. Substitute localized strings and the addon's existing keys and setters.

```lua
local _, ns = ...
if not ns.presentation then return end -- retain the host's unavailable state
local pages, choices, stack, about = ns.presentation(settingsFrame, toastAnchor, 640, {
    alerts = "Notifications", scope = "Current profile",
    about = "About", version = addonName .. " " .. addonVersion,
    options = {
        {id="toast", title="Compact toast", description="Show a short alert beside your tracker."},
        {id="chat", title="Chat", description="Keep messages in the chat history."},
    },
    read = function() return currentProfile().notification end,
    choose = function(id) return setNotification(id) end,
    labels = {libraries="Library versions", embedded="Embedded", active="Active",
        missing="Missing", older="Older", newer="Newer", matching="Matching"},
})
assert(stack.Render({{text="Arcanite Bar × 1", icon=134459, accent={0.3,0.7,1}}}, 0.8, 1, 1))
```

The icon argument is a texture ID or path. Resolve item icons in the host. Build controls once per owning frame and refresh through host events. Never construct new frames on every notification. Keep controls inside a suitably sized or scrolling host viewport. The width supplied at construction is the layout width in UI units.

| Call | Contract |
|---|---|
| `NewSettings(parent, width, pages)` | Width ≥400. Give each page a unique string id, title and scope. First page opens. Attach controls to `content[id]` using returned `width`. Call `Select(id)` to navigate. Invalid IDs leave the current pane intact. |
| `NewChoices(parent, width, entries, read, choose)` | Width ≥120. Each key choice has id, title and description. Selection comes from read() after every click, including rejection. Call Refresh() after a profile switch. Buttons and total height are exposed. Keep routine controls compact. |
| `NewActions(parent, width, actions)` | One row of equal buttons with 8-unit gaps. Supply id, title and run per action. Allow ≥88 units per button plus gaps. Anchor the row beside previews or below the moving surface. Host owns lock, reset and confirmation behavior. |
| `NewToastStack(parent, width, capacity)` | Width ≥120. Render a dense array in display order plus background, text and icon alpha in [0,1]. Each row needs text, with optional icon and RGB accent. Rows wrap, use 28-unit icons and 8-unit gaps. Invalid snapshots are rejected before rendering. An optional fifth argument accepts a background RGB array in `color` and a positive `scale` multiplier. The stack wraps within the requested displayed width and reports scaled height. Render an empty list to clear. Host owns expiry, priority and capacity decisions. |
| `LibraryVersions(pins)` | Fresh rows with major, embedded, active, status, embedded revision and file sha256. Status is matching, newer, older or missing. Never derive a loaded commit from a minor. |
| `VersionReport(pins)` | Generate multiline diagnostic text with embedded SHA-256, known source revision, active minor and comparison status. |
| `NewAbout(parent, width, pins, strings)` | Width ≥180. First pin stays visible. Toggle shows module minors and known source revision. Refresh() queries LibStub again. Use the page scope for addon version. |
| `ApplySurface`, `NewMove`, `NewCopyWindow` | See [items, surface and move](reference/items-surface-and-move.md) and [copy contract](archive/RETROFIT.md). |

Use dense lists, valid WoW frames and synchronous callbacks. Invalid documented inputs normally return nil and a reason. Native frame failures and host callback errors may throw. Surface failures can leave partial updates. Redraw from the authoritative profile. Apply the user's existing opacity and display preferences before defaults. Show alternative vendor arrows, Shift explanations and trade decisions in host code.

## Companion windows

Minor 6 includes the bounded scrolling update from minor 4. LibStub keeps the first copy loaded at the same minor.

Call `NewCompanionWindow(host, options)` once per addon and host, after the Blizzard frame exists. Reuse the controller for later visits. [Merchant example](../samples/Integration.lua) shows a paged list, protected items tab, detail area, settings and tutorial.

```lua
local panel = assert(lib.NewCompanionWindow(MerchantFrame, {
    title="Merchant review", width=420, height=360, background=.92,
    scroll=true, scrollStep=32, detailHeight=64, status=true,
}))
local text = panel.content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
text:SetPoint("TOPLEFT")
text:SetText("Linen Cloth × 20")
panel.SetContentHeight(32)
panel.status:SetText("1 stack")
```

Supply a nonempty title, width ≥320 and maximum height ≥120 in host units. The library caps the actual height at the smaller of the requested height, Blizzard host height and screen height. The list viewport resizes. Tabs, details, status, pagination and actions stay fixed outside it. If the host cannot fit those controls plus 48 units of content, the window hides and returns when space is available. Invalid options return `nil, reason`. Supply localized button labels and keep the title and status short.

| Option | Behavior |
|---|---|
| `background` | Defaults to .96. `panel.SetBackground(0..1)` changes the backdrop and accent independently of content. |
| `settings={title=..., run=...}` | Adds the settings button beside Close. |
| `tabs={{id=...,title=...}, ...}`, `onTab(id)` | Starts on the first tab. `panel.Select(id)` updates `panel.tab` and calls the host on change. Render the initial tab yourself. |
| `scroll=true` | Mount rows in `panel.content`. After rendering, call `panel.SetContentHeight(rowCount * rowHeight)`, including zero for empty lists. It preserves the offset and clamps it to the new range. Tab and page changes reset to the top. |
| `scrollStep` | Optional wheel increment ≥1 with `scroll=true`. The merchant example uses 32 units per row, with up to five rows visible. `panel.scroll` uses Blizzard’s scroll frame and scrollbar. |
| `onPage(page)` | Adds previous and next controls. Call `panel.SetPages(current, total)` with positive integers after filtering or changing tabs. This updates controls without invoking the callback. Use 1 of 1 for an empty list. |
| `detailHeight`, `status=true` | Mount extra content under the list in `panel.detail`. Set the one-line status with `panel.status:SetText(message)`. |
| `actions` | Footer uses the same entries as NewActions. Access `panel.actions[id]` or `panel.tabs[id]` for tutorial anchors. |

The companion inherits host visibility and scale. `panel.Close()` dismisses it for this visit. `panel.Open()` restores it. Both keep the Blizzard window open. Use `panel.Refresh()` after custom repositioning. Attach rendering to `panel.frame` and dismiss active tutorials on hide.

Windows registered on the same host fill the right side first, then the left. If they cannot all fit, the title bar cycles through those that fit individually. A window with no free edge stays hidden until space returns. Unregistered addon windows are outside this coordination. The host owns data, row recycling, settings and every transaction.

## Tutorials

Minor 4 adds `NewTutorial(parent, width, steps, strings, onStep, onClose)`. Create once with a stable report parent, width ≥300 and localized `back`, `skip`, `next` and `finish` labels. Each ordered step needs a unique string `id`, a frame or region `target`, `title` and `text`. Optional `side` places the tip TOP, RIGHT, BOTTOM (default) or LEFT of the target. Choose a side with room, including for translated text. Keep the target visible and scrolled into view.

- `Start()` starts or replays. `Back()` revisits the previous step. `Next()` advances or finishes. `Skip()` dismisses. Call Skip on report close or unrelated navigation.
- Next is visible by default. Call `Advance(id)` to let the highlighted control advance the same step. Set `action=true` only for steps that require a confirmed host action and hide Next. Wrong IDs, repeated confirmations and inactive calls return false.
- Optional `onStep(id, index)` runs before anchoring, including on Back. Restore the host page there or call Skip if the target is unavailable. Optional `onClose(completed, id)` runs after detaching. The host decides whether to remember completion.

[SellThat adapter](../samples/SellThatTutorial.lua) uses Report.lua’s Today cards in order (1 Sell Your Bags, 2 Buy to Vendor, 3 Buy to Resell). Load after LibStub and the library. Create a guide with `local guide = ns.NewReportTutorial(reportFrame, v, i)` once the report is built. Start from the selected card’s visible page with `if guide then guide.Start() end`. Next opens the report through TodayReview. To also support Review as a shortcut, in that card’s existing Review callback, call `v:TodayReview(page, card.itemID)` first, then `if guide and v.page == page then guide.Advance("review") end`. Keep one guide active per report. The adapter points at the existing Profit header. The [offline mockups](archive/mockups/tutorials.html) add a practice exercise there.

## About and diagnostics

For the single-column About tab, supply localized `heading` (addon and version), `purpose`, `gettingStarted`, `guide`, `libraryHelp`, `library` and `status` alongside the standard NewAbout strings. Set `libraries` to the section title. The view shows every provider and stacks labels on narrow screens. Use `Refresh(width)` and read `height` to size the page. Optional `copyTitle` and `onCopy` keep report access below the table. Omit `heading` for expandable diagnostics.

Use button emphasis `plain` for text-only information markers with a neutral hover. Settings leave 18 units after page help, preserving the Profiles layout.

Keep LibThatThat visible without a command. The expanded list must include every Ace3 library actually loaded by the addon. Append `ns.versionReport()` to redacted diagnostic text before opening the copy window. Leave importable data untouched. The summary shows the embedded revision when known. The report includes full embedded hashes. A newer active revision can come from another addon. Missing helper or GUI support must leave an actionable host status or fallback.

## Release checklist

- [ ] Link the initial audit. Match each finding to the shipped change, a retained exception or an open gap with a safe fallback. Record offline and native results separately for both clients.
- [ ] Review the [addon issue](../openspec/changes/archive/2026-12-12-plan-addon-adoption/tasks.md), OpenSpec change, approved scenes and current profile behavior. Include all required settings, notifications, positioning, About and diagnostics in the same release.
- [ ] Package independently on both clients. Test both mixed-version orders, disabled peers and reload. Compare embedded metadata with actual files, then open About and export diagnostics after a later upgrade.
- [ ] Exercise long translations, small UI scales, keyboard and mouse, profile changes, combat, stale callbacks, canceled and confirmed moves, notification expiry and clipboard fidelity. Check for taint and unexpected writes.
- [ ] Run native regression tests, offline fixtures and independent Conftest holdouts. Report screenshots, measured overhead and outstanding live checks. Preserve data and settings through rollback.
- [ ] Roll back host calls and package pins together. Reload, verify existing SavedVariables and test with a newer copy still active. A lower embedded minor cannot downgrade an existing registry entry.
