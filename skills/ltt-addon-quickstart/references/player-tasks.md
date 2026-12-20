# What do you want the player to do?

[Try five interactive examples](../assets/review.html) · [Review a design and start an addon](first-addon.md) · [Integrate an existing addon](integration.md) · [Full component guide](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md)

Download the HTML file and open it locally. Choose a task, try the controls, and read the notes next to the example. Each picture below is a browser preview using fictional data. Lua examples focus on the shared component. Supply the surrounding controls and styling in your addon. No agent or game installation is required.

**1.0.16 · LibStub minor 16** [`617f688f80f56a14695883863dc699a361852948`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/LibThatThat-1.0.lua) on Classic Era and WoW Forever. The examples require this reviewed source or a verified compatible provider. A packaged 1.0.14 does not include the new history and progress APIs.

## Audit first

Write down the player's task, trigger, screen, client, data source and possible side effects. For an existing addon, trace each entry point to its frame. Note direct Ace presentation, wrappers, pooled access, duplicated code, native actions and fallbacks. Check both manifests, packaged files and active provider separately. Mark missing evidence unknown. Record [the audit](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/ADOPTION.md#start-with-an-audit) in the integration issue before implementation, with permission to post.

| Player goal | Start here | What the addon decides |
| --- | --- | --- |
| [See low supplies and inspect one](#supplies) | `NewTracker` for a small list with a selection callback | Low threshold, counts and what inspection opens |
| [Compare days and inspect a result](#days) | `NewChart` for the pattern and `NewDataTable` for exact values | Date boundaries, formatting and detail by ID |
| [Copy diagnostics](#snapshot) | `NewCopyWindow` for a frozen report. `NewMultiline` for changing inline history | Redaction, retention and export |
| [Edit settings and switch profiles](#settings) | `NewSettingsWindow` and the complete `NewProfilesPage` descriptor | AceDB or native store, locks, callbacks and registration |
| [Follow a scan](#scan) | `NewProgress` with text while the total is unknown | Scan lifecycle, counts, cancellation and messages |

**Check the provider at use time.** The generated `ns.LTTProvider(minimum, ...)` checks active LibStub minor and every named method. An older consumer helper may check just one method. Inspect its implementation and check every required method. A second addon can supply the active copy. The first copy at the same minor wins, so compare hashes as well. On failure explain the unavailable feature. Keep safe existing paths for ordinary tasks. Profiles never falls back to another renderer. Never touch a pooled control. Preserve independent installs, Blizzard protected actions and host-owned transactions.

The floors below identify the first public capability. The examples require **16** for Profiles and **15** for the other tasks. For an older pin check that revision's options, dependencies and interaction tests. After [browser approval](first-addon.md#review-before-coding), append the desired Lua block to the generated `Main.lua` unless instructed otherwise. The starter supplies `name`, `ns` and the locale table `L`. Use the addon’s visible content frame as `parent`. Construct once per parent, refresh on changes and hide with the parent. Handle `nil, reason` at the call site. Assertions below check fixed example inputs.

## Supplies

![Tracker with low supplies and an explanation of the selection callback](../assets/images/example.png)

[Tracker contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · [Try inspection](../assets/review.html#supplies) · basic tracker since 6, compact rows since 9. Use minor 15 or later for idle keyboard release.

```lua
function ns.Supplies(parent, inspect)
    local lib, why = ns.LTTProvider(15, "NewTracker")
    if not lib then return nil, why end
    local rows = {{id="linen", title=L["Linen cloth"], trailing="2 / 8"}}
    local list = assert(lib.NewTracker(parent, {
        search=false, rowHeight=20, empty=L["Stocked up"],
        items=function() return rows end, select=inspect,
    }))
    list.frame:SetPoint("TOPLEFT")
    assert(list.Refresh(300, 80))
    return list
end
```

Call `ns.Supplies(parent, function(id) print(id) end)`. Selecting Linen cloth sends `"linen"` once. Replace the fictional rows with your filtered inventory. Use unique, nonempty string IDs (convert numeric item IDs with `tostring`), localize labels, and call `list.Refresh()` after counts change. The illustrated icons stand in for optional host-formatted inline textures in the title. Remove hand-built buttons, scrolling and key handlers. The host decides what is low and rechecks actions. Without a safe tracker, keep a read-only count or the existing accessible list. Verify chat still accepts typing before and after refresh, Escape and hide/show.

## Days

![Tuesday selected on both the chart and the table at 18 items](../assets/images/days.png)

[Chart and table contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/STANDALONE.md) · [Try a day](../assets/review.html#days) · both since 7.

```lua
function ns.Days(parent, inspect)
    local lib, why = ns.LTTProvider(15, "NewChart", "NewDataTable")
    if not lib then return nil, why end
    local rows = {
        {id="mon", day=L.Mon, amount="12", values={count=12}},
        {id="tue", day=L.Tue, amount="18", values={count=18}},
    }
    local chart = assert(lib.NewChart(parent, {
        kind="bars", series={{id="count", title=L.Items}}, select=inspect,
    }))
    local grid = assert(lib.NewDataTable(parent, {
        columns={{id="day", title=L.Day}, {id="amount", title=L.Items, numeric=true}},
        select=inspect,
    }))
    chart.frame:SetPoint("TOPLEFT")
    grid.frame:SetPoint("TOPLEFT", chart.frame, "BOTTOMLEFT", 0, -8)
    assert(chart.Render(rows, 340, 120))
    assert(grid.Render(rows, 340, 120))
    return chart, grid
end
```

Call `ns.Days(parent, function(id) print(id) end)`. Tuesday's bar and row both send `"tue"`. Replace custom plotting and row pooling. Join numeric observations and localized strings by ID. The host decides how to display gaps versus zero and opens the requested detail. If only precise lookup matters or the chart is missing, use a verified table alone. Otherwise retain a short text summary.

## Snapshot

![Only the two safe lines of diagnostic text selected for copying](../assets/images/snapshot.png)

[Copy contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/BUTTONS.md) · [Try a snapshot](../assets/review.html#snapshot) · copy helper since 2, shared presentation since 13. Requires AceGUI and its widgets.

```lua
local report
function ns.CopyReport()
    local lib, why = ns.LTTProvider(15, "NewCopyWindow")
    if not lib then return nil, why end
    if not report then
        local gui = LibStub("AceGUI-3.0", true)
        report, why = lib.NewCopyWindow(gui)
        if not report then return nil, why end
    end
    local safe = name .. "\n" .. L["Items checked"] .. " 24"
    return report.Show("diagnostics", L.Diagnostics, safe, L["Select and copy"])
end
```

Bind `ns.CopyReport` to the export action. Assign AceGUI to a local first. Passing both LibStub return values would send the minor as the options argument. Build an allowlist of safe fields first. The player selects and copies a fixed report, then Escape closes it. Remove the extra copy dialog. Never send it to chat automatically. If unavailable, keep the existing sanitized export or disable copying with a localized reason.

For **live history inside a window**, [#79](https://github.com/NullStatBonus/wow-libthatthat/issues/79) is covered by the [working history example](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-TEXT.md#live-history). Check `ns.LTTProvider(15, "NewMultiline")`, then `lib.NewMultiline(parent, {mode="history", get=readSafeText})` and `view.Refresh(width)`. The host retains, filters and redacts history. On 14 keep the snapshot or an existing native history view.

## Settings

![TrailKit settings showing the six shared profile controls](../assets/images/skill-profile.png)

[Read the offline Profiles contract](integration.md#settings-and-profiles) for the snapshot fields, protected keys and operation table.

[Registered settings contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SETTINGS.md) · [Try profile persistence](../assets/review.html#settings) · standard Profiles page since 16. The [complete starter](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/samples/starter/Main.lua) requires at least 9 for About and diagnostics.

The [standard Profiles page](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/PROFILES.md) is already wired in the starter. Find this block where the window is built. Keep its single registered tree, profile callbacks and diagnostics.

```lua
local provider,reason=ns.LTTProvider(16,"NewProfilesPage")
if provider then
    pages[#pages+1]=assert(provider.NewProfilesPage(ns.ProfileActions(db)))
else
    print(name,L.Profiles,reason)
end
```

Append the descriptor between optional Advanced and About in the Addon section. Keep Home first. Never render Profiles with Ace or a custom replacement. If unavailable, explain the missing feature and keep other pages working. On 16 supply `read` and `apply` to the same six-row component across addons. LTT alone confirms switch, reset, copy and delete. Call raw AceDB or host operations once, bypassing AceConfigDialog and old prompts. Toggle a preference, switch away and back, cancel Reset and verify persistence after reload.

At this pin keep the host's [registration, refresh and Blizzard launchers #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75), existing [registered multiselect and inline layout #77](https://github.com/NullStatBonus/wow-libthatthat/issues/77), and Ace's [other registered confirmations #78](https://github.com/NullStatBonus/wow-libthatthat/issues/78). Standalone controls do not provide these bindings. Minor 15 [settings search and deep links](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY.md#settings-links) can open a target in the same window. Preserve localized paths, cancellation and one write per accepted edit. If the shell is unavailable, report missing capabilities. Only unrelated pages may use their original route.

## Scan

![Progress meter at 17 of 50 with simulated controls](../assets/images/scan.png)

[Progress contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY.md#compact-progress) · [Try a scan](../assets/review.html#scan) · [#80](https://github.com/NullStatBonus/wow-libthatthat/issues/80) has a public API starting at 15.

```lua
function ns.Scan(parent)
    local lib, why = ns.LTTProvider(15, "NewProgress")
    if not lib then return nil, why end
    local meter = assert(lib.NewProgress(parent))
    meter.frame:SetPoint("TOPLEFT")
    assert(meter.Render(240, L["Finding items"], 0, nil))
    return meter
end
```

Call `local meter, why = ns.Scan(parent)` at scan start. On success use `meter.Update(L["Checked %d of %d"]:format(17, 50), 17, 50)`. A nil total shows only text. A known positive total adds a clamped track. Use `meter.Clear()` on cancellation or dismissal and `Render` to restart. Remove custom bar painting. Keep scan scheduling, cancellation and localized counts in the host. On **14** or a partial 15, feature-check `ns.LTTProvider(6, "NewStatus")` and use `lib.NewStatus(parent)` with `status.Render(240, "info", L.Scan, L["Finding items"])`, or update an existing native label. A synchronous count needs only its final label. Never invent a percentage.

## Other tasks

Reuse an existing container first. The numbers below are the first minor with the named entry point. Check individual options at the requested revision.

| If the player wants to… | Use the smallest fit | Keep in the addon |
| --- | --- | --- |
| Work alongside a vendor | [`NewCompanionWindow(host, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/INTEGRATION.md#companion-windows) · 4. For an independent surface use [`NewWindow(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · 6 | Blizzard frame lifetime, eligibility and transactions |
| Browse grouped items as a tree, ledger or gallery | [`NewCollectionBrowser(parent, source)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/COLLECTIONS.md) · 6 | Stable keys, item data, filters and allowed commands |
| Scroll rows with different heights | [`NewList(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-LISTS.md) · 15. Uniform columns can use `NewDataTable` · 7 | Measure rows, order results and choose the ID to reveal |
| Edit one value or several related fields | [`NewControl(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/STANDALONE.md) · 7 or [`NewForm(parent, items, changed)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SHARED.md) · 10 | Localized labels, validation, persistence and permissions |
| Narrow results without reopening the menu | [`NewActionMenu(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-ACTIONS.md) · 6. Require 15 for `keepOpen` or deferred search on supported fields | Filter logic, selections and expensive queries |
| Review an item before acting | [`NewItemCue(parent, options)` and `NewConfirmation(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · 6 | Item links, actual cost, confirmation rules and protected actions |
| See a transient event or permanent record | [`NewToastQueue(parent, width, capacity, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SHARED.md) · 10, [`FormatChatLine(title, ...)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/COMMUNICATIONS.md) or [`NewLogger(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/LOGGING.md) · 12 | Channel, redaction, lifetime, storage and chat delivery |

See [all eleven 1.0.15 interactions](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY.md) for position recovery, sorting, item drops, settings links and paste. For a missing shared capability, search existing issues, state the smallest reproduction and measurable pass condition, and keep a safe fallback. A proposed feature or prototype cannot satisfy a dependency.
