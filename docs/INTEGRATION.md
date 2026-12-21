# Integrate LibThatThat-1.0 minor 17

[Choose a widget](README.md) · [Start a new addon](../skills/ltt-addon-quickstart/references/first-addon.md) · [Work with an agent](AGENT-GUIDE.md)

Start a new addon with [the generator](TOOLING.md). Minor 17 adds [rendered settings](SETTINGS.md#rendered-pages) and [native copy](BUTTONS.md#native-snapshots). Both run without a GUI framework. An existing host keeps its startup, events and store.

Use [NewProfilesPage](PROFILES.md) for one consistent settings page and confirmation flow across addons. Require minor 16 for this descriptor.

The [minor 15 gallery](GALLERY.md) maps eleven player tasks to public methods and runnable examples. Require minor 15 for these calls. For this release use the [reviewed minor 17 pin](ADOPTION.md#reviewed-pins-and-rollback) and verify the packaged copy against its SHA256SUMS.

1. **Trace the existing route.** [Audit the player task](ADOPTION.md#start-with-an-audit) so you know which code goes away and which saved data must stay untouched.
2. **Approve a browser mockup for visual changes.** Download and open [Follow a scan](../skills/ltt-addon-quickstart/assets/review.html#scan) locally. Click **Start scan**, **Advance** and **Cancel**. Adapt the HTML with fictional data for your addon, review it with the owner and get explicit approval before writing visual Lua.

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

You need Git, Python 3.9+ and read access to the LTT repository. Run these commands from a fresh build directory outside your addon folder.

```sh
PIN=617f688f80f56a14695883863dc699a361852948
LTT="$PWD/ltt-source"
git clone --branch v1.0.16 --depth 1 https://github.com/NullStatBonus/wow-libthatthat.git "$LTT"
python3 "$LTT/tools/embed.py" "$PWD/ltt-stage" --revision "$PIN"
```

The builder checks the exact commit, file contents and SHA-256 hashes, then writes to a new `ltt-stage` directory. If you already have that clean checkout locally, set `LTT` to its absolute path and skip the clone.

**Already shipping Ace3?** Append `--ace /absolute/path/to/YourAddon/Libs` to the `embed.py` command, pointing at the exact Ace3 modules your manifests load. This records them in `Versions.lua` without installing extra files. Keep `CallbackHandler-1.0` ahead of Ace3 modules and keep the Ace3 license beside them. [Verify your inventory](TOOLING.md#existing-hosts).

Copy the contents of `ltt-stage/Libs` into your **staged addon's** `Libs` folder alongside your other libraries. Compare any existing `LibStub.lua` with the pinned copy and keep one compatible version. Keep `Libs/LibThatThat-1.0/LICENSE` in the package and avoid creating a nested `Libs/Libs` folder.

### Load the files

In both `YourAddon_Vanilla.toc` (Classic Era, interface `11509`) and `YourAddon_Camelot.toc` (WoW Forever, interface `16001`), list these three library files first, followed by your existing dependencies and addon files. Add `Meter.lua` once to each manifest for this walkthrough.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Meter.lua
```

If your addon uses an `embeds.xml` file, keep the same three files in the same order inside `Script` tags and reference the XML file once. Choose either direct TOC lines or XML for each file. [Both load styles are tested](../tests/packages.py).

## Show your first widget

![TrailKit browser mockup showing a progress bar at Checked 17 of 50 with Advance and Cancel buttons](../skills/ltt-addon-quickstart/assets/images/scan.png)

*Illustrative browser mockup.* LTT draws the label and progress track. This walkthrough triggers updates with a slash command instead of the two demo buttons. Save this code as `Meter.lua` next to your `.toc` manifests.

```lua
local _, ns = ...
SLASH_LTTMETER1 = "/lttmeter"
SlashCmdList.LTTMETER = function(message)
    if message == "hide" then
        if ns.meter then ns.meter.Clear() end
        return
    end
    local lib, why = ns.LTTProvider(15, "NewProgress")
    if not lib then print("Progress unavailable", why) return end
    if not ns.meter then
        ns.meter = assert(lib.NewProgress(UIParent))
        ns.meter.frame:SetPoint("CENTER")
    end
    ns.meter.Render(240, "Finding items", 0, nil)
    ns.meter.Update("Checked 17 of 50", 17, 50)
end
```

### Confirm it works

1. Enable **only** your addon on a test client. Reload after code edits, or restart the client if it has not discovered a new addon folder yet.
2. Run `/lttmeter`. You should see one label reading **Checked 17 of 50** and one bar about a third full.
3. Run `/lttmeter` a second time. The existing bar updates in place rather than stacking a duplicate frame.
4. Run `/lttmeter hide`. The bar disappears. Run `/lttmeter` again to confirm it reappears cleanly.

### Quick recovery

- **Nothing happens when you type `/lttmeter`.** Confirm `Meter.lua` is listed in the manifest for the client you launched and check for Lua load errors.
- **`ns.LTTProvider` is nil.** Make sure `Versions.lua` loads before `Meter.lua` in both manifests.
- **Chat prints `Progress unavailable`.** Check the reason printed beside it (`missing`, `older` or `NewProgress`), then see [Troubleshoot a missing widget](TOOLING.md#troubleshooting).

### Wire it to a real scan

Once the walkthrough works, remove the demo slash command and drive the meter from your real scan events. Anchor it to your own visible parent frame and localize the text.

- Call `Render(width, label, 0, nil)` when a scan starts. Passing `nil` for the total shows only the text label until the total is known.
- Call `Update(label, current, total)` as results arrive.
- Call `Clear()` on cancellation or completion, then call `Render` again before the next scan.

[Progress contract](GALLERY.md#compact-progress) · [Verify your packaged ZIP](TOOLING.md#existing-hosts) · [Full troubleshooting table](TOOLING.md#troubleshooting)

## Next steps for your addon

Keep one LTT controller per parent frame, use dot calls (`lib.New...` and `view.Refresh()`), and redraw from your addon's authoritative data. Your addon keeps all gameplay rules, saved data, localization, transactions and protected actions.

| What you want to add next | Where to go |
| --- | --- |
| A full settings window with custom pages | Register one AceConfig tree and mount [`NewSettingsWindow`](SETTINGS.md). |
| Shared profile management | Require minor 16 and insert [`NewProfilesPage`](PROFILES.md) directly. Never render Profiles with Ace or a custom fallback. |
| A panel docked beside a Blizzard frame | Read [Companion windows](#companion-windows) below. |
| A copyable diagnostics report | Use [`NewCopyWindow`](../skills/ltt-addon-quickstart/references/player-tasks.md#snapshot) with AceGUI, or [inline history](GALLERY-TEXT.md) for live text. |
| Library version diagnostics on About | Read [About and diagnostics](#about-and-diagnostics) below. |
| Offline code-level rules | Read the [offline integration reference](../skills/ltt-addon-quickstart/references/integration.md) for provider checks, fallbacks and profile operations. |

---

## Reference contracts

The sections below document companion panels, tutorials, diagnostics, legacy settings helpers and release gates. Skip them until your addon needs that surface.

## Companion windows

Call `NewCompanionWindow(host, options)` once per addon and Blizzard host frame after that host frame exists. Reuse the returned controller on later visits. The [merchant example](../samples/Integration.lua) shows a paged list, protected items tab, detail area, settings button and tutorial.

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

Supply a nonempty title, width of at least 320 and maximum height of at least 120 in host units. LTT caps the actual height at the smallest of the requested height, Blizzard host height and screen height. The list viewport resizes while tabs, details, status, pagination and actions stay fixed outside it. If the host cannot fit those controls plus 48 units of content, the window hides and returns when space opens up. Invalid options return `nil, reason`. Supply localized button labels and keep the title and status short.

| Option | Behavior |
| --- | --- |
| `background` | Defaults to `0.96`. `panel.SetBackground(0..1)` changes the backdrop and accent independently of content. |
| `settings={title=..., run=...}` | Adds a settings button beside Close. |
| `tabs={{id=...,title=...}, ...}`, `onTab(id)` | Starts on the first tab. `panel.Select(id)` updates `panel.tab` and calls the host on change. Render the initial tab yourself. |
| `scroll=true` | Mount rows in `panel.content`. After rendering, call `panel.SetContentHeight(rowCount * rowHeight)`, including `0` for empty lists. It preserves and clamps the scroll offset. Tab and page changes reset to the top. |
| `scrollStep` | Optional wheel increment of at least `1` when `scroll=true`. The merchant example uses `32` units per row with up to five rows visible. `panel.scroll` uses Blizzard's scroll frame and scrollbar. |
| `onPage(page)` | Adds previous and next controls. Call `panel.SetPages(current, total)` with positive integers after filtering or changing tabs. This updates controls without calling `onPage`. Use `1` of `1` for an empty list. |
| `detailHeight`, `status=true` | Mount extra content under the list in `panel.detail`. Update the one-line status with `panel.status:SetText(message)`. |
| `actions` | Footer uses the same entries as `NewActions`. Use `panel.actions[id]` or `panel.tabs[id]` as tutorial anchors. |

The companion inherits host visibility and scale. `panel.Close()` hides it for the current visit and `panel.Open()` restores it while keeping the Blizzard window open. Call `panel.Refresh()` after custom repositioning. Attach rendering to `panel.frame` and dismiss active tutorials on hide.

Multiple LTT companions on the same Blizzard frame fill the right edge first, then the left. If they cannot all fit at once, the title bar cycles through those that fit individually. A companion with no free edge stays hidden until space returns. Unregistered addon windows are outside this layout. The host owns all data, row recycling, settings and transactions.

## Tutorials

`NewTutorial(parent, width, steps, strings, onStep, onClose)` is available from minor 4. Create it once with a stable parent, width of at least 300 and localized `back`, `skip`, `next` and `finish` labels. Each step needs a unique string `id`, a frame or region `target`, `title` and `text`. Optional `side` places the tip `TOP`, `RIGHT`, `BOTTOM` (default) or `LEFT` of the target. Pick a side with room for translations and keep the target visible and scrolled into view.

- `Start()` starts or replays. `Back()` returns to the previous step. `Next()` advances or finishes. `Skip()` dismisses the tour. Call `Skip()` on frame close or unrelated navigation.
- Next is visible by default. Call `Advance(id)` when a highlighted control completes the current step. Set `action=true` only when a step requires a confirmed host action and should hide Next. Wrong IDs, repeated confirmations and inactive calls return `false`.
- Optional `onStep(id, index)` runs before anchoring, including on Back. Restore the right page there or call `Skip()` if the target is unavailable. Optional `onClose(completed, id)` runs after detaching. Your addon decides whether to save completion.

The [SellThat adapter](../samples/SellThatTutorial.lua) shows how to wire `NewTutorial` to existing report cards. The [offline tutorial mockups](../tutorials.html) let you test the interaction in a browser.

## About and diagnostics

Put the library version list on your About page so players can inspect it without typing a command. Resolve `ns.LTTProvider(9, "NewAbout", "VersionReport")` and handle a missing provider before calling either method. Pass the generated `ns.LibThatThatPins` table to `lib.NewAbout(parent, width, ns.LibThatThatPins, strings)`. Expand the list and check every Ace3 module your addon loads.

Append `lib.VersionReport(ns.LibThatThatPins)` to redacted support diagnostics before opening a copy window, leaving importable data untouched. The summary reports the embedded revision when known and includes full embedded SHA-256 hashes. Remember that another addon may have loaded a newer minor at runtime. If the GUI is unavailable, print or offer the report through your existing diagnostics command.

## Earlier fixed helpers

New settings windows should use [`NewSettingsWindow`](SETTINGS.md). The example below supports existing hosts maintaining the older fixed settings layout via [samples/Integration.lua](../samples/Integration.lua). Load your adapted copy after `Versions.lua`, use dot calls and supply host-created `settingsFrame` and `toastAnchor` frames. Replace the English sample strings and profile accessors with your localized strings and real setters.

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

Resolve item icon texture IDs or paths in the host. Construct controls once per owning frame and refresh on host events rather than building new frames on every notification. Keep controls inside a sized or scrolling host viewport. The width passed at construction is the layout width in UI units.

| Call | Contract |
| --- | --- |
| `NewSettings(parent, width, pages)` | Width ≥ 400. Give each page a unique string `id`, `title` and `scope`. The first page opens. Attach controls to `content[id]` using the returned `width`. Call `Select(id)` to navigate. Invalid IDs leave the current pane intact. |
| `NewChoices(parent, width, entries, read, choose)` | Width ≥ 120. Each entry has `id`, `title` and `description`. Selection comes from `read()` after every click, including rejections. Call `Refresh()` after a profile switch. Buttons and total height are exposed. Keep routine controls compact. |
| `NewActions(parent, width, actions)` | One row of equal buttons with 8-unit gaps. Supply `id`, `title` and `run` per action. Allow ≥ 88 units per button plus gaps. The host owns lock, reset and confirmation behavior. |
| `NewToastStack(parent, width, capacity)` | Width ≥ 120. Render a dense array in display order plus background, text and icon alpha in `[0,1]`. Each row needs `text` with optional `icon` and RGB `accent`. Rows wrap with 28-unit icons and 8-unit gaps. Invalid snapshots are rejected before rendering. An optional fifth argument accepts a background RGB array in `color` and a positive `scale` multiplier. Render an empty list to clear. The host owns expiry, priority and capacity. |
| `LibraryVersions(pins)` | Returns fresh rows with `major`, `embedded`, `active`, `status`, embedded revision and file SHA-256. Status is `matching`, `newer`, `older` or `missing`. Never infer a loaded commit from a minor alone. |
| `VersionReport(pins)` | Generates multiline diagnostic text with embedded SHA-256, known source revision, active minor and comparison status. |
| `NewAbout(parent, width, pins, strings)` | Width ≥ 180. The first pin stays visible. Expanding shows module minors and known source revision. `Refresh()` queries LibStub again. Use the page scope for the addon version. |
| `ApplySurface`, `NewMove`, `NewCopyWindow` | See [opacity and move callbacks](REFERENCE.md#surface) and [copy contract](../RETROFIT.md). |

Use dense lists, valid WoW frames and synchronous callbacks. Invalid documented inputs normally return `nil, reason`, while native frame failures and host callback errors may throw. Surface failures can leave partial updates, so redraw from the authoritative profile and apply saved opacity and display preferences before defaults.

## Release checklist

For an independent addon, verify the package, both clients, fallback paths and saved data. Addons in the shared That family also track issues, OpenSpec and policy evidence.

- [ ] Link the initial audit. Match each finding to the shipped change, a retained exception or an open gap with a safe fallback. Record offline and native results separately for both clients.
- [ ] Review the [addon issue](../openspec/changes/plan-addon-adoption/tasks.md), OpenSpec change, approved browser scenes and current profile behavior. Ship settings, notifications, positioning, About and diagnostics together.
- [ ] Package independently for both clients. Test mixed LTT load orders, disabled peers and `/reload`. Compare embedded metadata with actual files, then check About and diagnostics after an upgrade.
- [ ] Test long translations, small UI scales, keyboard and mouse navigation, profile switches, combat, stale callbacks, canceled and confirmed moves, notification expiry and clipboard fidelity. Check for taint and unexpected writes.
- [ ] Run native regression tests, offline fixtures and independent holdouts. Report measured overhead and any remaining live checks. Verify saved data and preferences survive rollback.
- [ ] Roll back host calls and package pins together. Reload, verify existing SavedVariables and test with a newer LTT copy active from another addon. A lower embedded minor cannot downgrade an active LibStub entry.
