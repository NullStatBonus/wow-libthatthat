# Add LTT to an existing addon

[Choose a widget](README.md) · [New project](../skills/ltt-addon-quickstart/references/first-addon.md) · [Use an agent](AGENT-GUIDE.md)

Try one visible change first. This walkthrough adds a progress meter to an addon with no Ace3 dependency. You will know it works when `/lttmeter` shows **Checked 17 of 50** and `/lttmeter hide` clears it.

Before editing, [trace the current player task](ADOPTION.md#start-with-an-audit). For a visual change, open [Follow a scan](../skills/ltt-addon-quickstart/assets/review.html#scan) locally. Click **Start scan**, **Advance** and **Cancel**. Review the adapted, working example with the owner and get approval before implementation.

## Package a copy

You need Git, Python 3.9+ and read access to LTT. Work from a fresh build directory. Use the published version below or a reviewed revision that supplies the APIs you need.

```sh
PIN=617f688f80f56a14695883863dc699a361852948
LTT="$PWD/ltt-source"
git clone --branch v1.0.16 --depth 1 https://github.com/NullStatBonus/wow-libthatthat.git "$LTT"
python3 "$LTT/tools/embed.py" "$PWD/ltt-stage" --revision "$PIN"
```

The builder checks the commit, file contents and hashes. It writes only to a new directory. If you already have the right checkout, set `LTT` to its absolute path and skip the clone.

**Already using Ace3?** Add `--ace /absolute/path/to/YourAddon/Libs` to the builder command. Use the actual staged modules your manifests load. This inventories dependencies. It does not install Ace3. Keep CallbackHandler before Ace modules and include their license. [Check the inventory](TOOLING.md#existing-hosts).

Merge `ltt-stage/Libs` into the **staged addon**, retaining its other libraries. Compare an existing LibStub with the pinned file and keep one compatible copy. Include `Libs/LibThatThat-1.0/LICENSE`. Never ship a second nested `Libs/Libs` folder.

### Load the files

In `YourAddon_Vanilla.toc` (Era, interface `11509`) and `YourAddon_Camelot.toc` (Forever, `16001`), put these three library lines first, followed by your existing dependencies and addon code. Add `Meter.lua` once to each manifest for the exercise.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Meter.lua
```

Using XML? Keep the same order in `Script` entries and reference the XML once. Choose direct lines or XML for each file. [Both formats are tested](../tests/packages.py).

## Show your first widget

![TrailKit browser preview showing a progress bar at 17 of 50, with Advance and Cancel buttons](../skills/ltt-addon-quickstart/assets/images/scan.png)

*Browser preview.* LTT draws the label and meter. This exercise uses a slash command in place of the two demo buttons. Save this code in `Meter.lua` beside your manifests.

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

1. Enable only your addon on a test client. Reload after changing code. Restart if the client has not discovered a new addon.
2. Run `/lttmeter` twice. You should see one label and one bar about a third full. Run `/lttmeter hide`, then show it again.
3. For a real scan, replace the demo command with your event handlers. Call `Render` on start. Call `Update` as results arrive. A nil total shows only the label. Call `Clear` on cancellation and `Render` again on restart. Use your own parent frame, localized text and namespace. Remove the demo slash command before shipping.

[How the meter works](GALLERY.md#compact-progress) · [Verify the packaged addon](TOOLING.md#existing-hosts) · [Troubleshoot a missing widget](TOOLING.md#troubleshooting)

## Bind the UI

Keep one controller per parent. Use dot calls, refresh from authoritative data and leave decisions, protected actions, saved data and transactions in your addon.

| Next task | Where to start |
| --- | --- |
| Settings with custom pages | Register one AceConfig tree, then mount [`NewSettingsWindow`](SETTINGS.md). |
| Profile management | Require minor 16 and insert [`NewProfilesPage`](PROFILES.md) directly. Never open an Ace or custom Profiles page, including fallback. |
| A panel beside Blizzard UI | [Create a companion](#companion-windows) after the owning frame exists. |
| A downloadable report | [Freeze a redacted snapshot](../skills/ltt-addon-quickstart/references/player-tasks.md#snapshot) with AceGUI. For changing text use [inline history](GALLERY-TEXT.md). |
| Check the active library | [Diagnose a version mismatch](TOOLING.md#troubleshooting). The generated `Versions.lua` describes your embedded bytes even if another copy wins. |

For help with code-level choices, see the [offline integration reference](../skills/ltt-addon-quickstart/references/integration.md). It covers capability checks, fallback rules, profile operations and the host responsibilities for each component.

## Earlier fixed helpers

The following example supports hosts maintaining the older fixed settings layout. New settings windows use the [shared settings shell](SETTINGS.md).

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
| `ApplySurface`, `NewMove`, `NewCopyWindow` | See [opacity and move callbacks](REFERENCE.md#surface) and [copy contract](../RETROFIT.md). |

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

[SellThat adapter](../samples/SellThatTutorial.lua) uses Report.lua’s Today cards in order (1 Sell Your Bags, 2 Buy to Vendor, 3 Buy to Resell). Load after LibStub and the library. Create a guide with `local guide = ns.NewReportTutorial(reportFrame, v, i)` once the report is built. Start from the selected card’s visible page with `if guide then guide.Start() end`. Next opens the report through TodayReview. To also support Review as a shortcut, in that card’s existing Review callback, call `v:TodayReview(page, card.itemID)` first, then `if guide and v.page == page then guide.Advance("review") end`. Keep one guide active per report. The adapter points at the existing Profit header. The [offline mockups](../tutorials.html) add a practice exercise there.

## About and diagnostics

Show the library list on About so players can find it without a command. Resolve `ns.LTTProvider(9, "NewAbout", "VersionReport")` and handle a missing provider before calling either method. Pass the generated `ns.LibThatThatPins` to `lib.NewAbout(parent, width, ns.LibThatThatPins, strings)`. Expand the list and check every Ace3 module your addon loads.

Append `lib.VersionReport(ns.LibThatThatPins)` to redacted diagnostics before opening the copy window. Leave importable data untouched. The summary shows the embedded revision when known. The report includes full embedded hashes. Another addon may have loaded a newer minor. If the GUI is unavailable, offer the text through your existing diagnostics command.

## Release checklist

For an independent addon, check the package, both clients, fallback behavior and saved data. The five family integrations also track issues, OpenSpec and policy evidence.

- [ ] Link the initial audit. Match each finding to the shipped change, a retained exception or an open gap with a safe fallback. Record offline and native results separately for both clients.
- [ ] Review the [addon issue](../openspec/changes/plan-addon-adoption/tasks.md), OpenSpec change, approved scenes and current profile behavior. Include all required settings, notifications, positioning, About and diagnostics in the same release.
- [ ] Package independently on both clients. Test both mixed-version orders, disabled peers and reload. Compare embedded metadata with actual files, then open About and export diagnostics after a later upgrade.
- [ ] Exercise long translations, small UI scales, keyboard and mouse, profile changes, combat, stale callbacks, canceled and confirmed moves, notification expiry and clipboard fidelity. Check for taint and unexpected writes.
- [ ] Run native regression tests, offline fixtures and independent Conftest holdouts. Report screenshots, measured overhead and outstanding live checks. Preserve data and settings through rollback.
- [ ] Roll back host calls and package pins together. Reload, verify existing SavedVariables and test with a newer copy still active. A lower embedded minor cannot downgrade an existing registry entry.
