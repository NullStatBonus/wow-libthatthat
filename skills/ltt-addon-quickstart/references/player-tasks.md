# What do you want the player to do?

[Try five interactive examples](../assets/review.html) · [Review a design and start an addon](first-addon.md) · [Full component guide](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/WIDGETS.md)

Download the HTML file and open it locally. Choose a task, try the controls, and read the notes next to the example. All data is fictional. No agent or game installation is required.

**1.0.15 candidate** [`9e3978dd36114f9219e91eaf58131620127b7ffc`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/LibThatThat-1.0.lua) on Classic Era and WoW Forever. [PR #82](https://github.com/NullStatBonus/wow-libthatthat/pull/82) is held for testing. The examples require this reviewed source or a verified compatible provider. A packaged 1.0.14 does not include the new history and progress APIs.

## Audit first

Write down the player's task, trigger, screen, client, data source and possible side effects. For an existing addon, trace each entry point to its frame. Note direct Ace presentation, wrappers, pooled access, duplicated code, native actions and fallbacks. Check both manifests, packaged files and active provider separately. Mark missing evidence unknown. Record [the audit](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/ADOPTION.md#start-with-an-audit) in the integration issue before implementation, with permission to post.

| Player goal | Start here | What the addon decides |
| --- | --- | --- |
| [See low supplies and inspect one](#supplies) | `NewTracker` for a small list with a selection callback | Low threshold, counts and what inspection opens |
| [Compare days and inspect a result](#days) | `NewChart` for the pattern and `NewDataTable` for exact values | Date boundaries, formatting and detail by ID |
| [Copy diagnostics](#snapshot) | `NewCopyWindow` for a frozen report. `NewMultiline` for changing inline history | Redaction, retention and export |
| [Edit settings and switch profiles](#settings) | `NewSettingsWindow` over registered Ace options. `ProfileOptions` for a new Profiles group | AceDB, saved variables, profile policy and registration |
| [Follow a scan](#scan) | `NewProgress` with text while the total is unknown | Scan lifecycle, counts, cancellation and messages |

**Check the provider at use time.** The generated `ns.LTTProvider(minimum, ...)` checks active LibStub minor and every named method. An older consumer helper may check just one method. Inspect its implementation and check every required method. A second addon can supply the active copy. The first copy at the same minor wins, so compare hashes as well. On failure route once to a safe existing path or explain why the feature is unavailable. Never touch a pooled control. Preserve independent installs, Blizzard protected actions and host-owned transactions.

The floors below identify the first public capability. The examples use **15** for the tested behavior. For an older pin check that revision's options, dependencies and interaction tests. After [browser approval](first-addon.md#review-before-coding), append the desired Lua block to the generated `Main.lua` unless instructed otherwise. The starter supplies `name`, `ns` and the locale table `L`. Use the addon’s visible content frame as `parent`. Construct once per parent, refresh on changes and hide with the parent. Handle `nil, reason` at the call site. Assertions below check fixed example inputs.

## Supplies

[Tracker contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/WIDGETS.md) · [Try inspection](../assets/review.html#supplies) · basic tracker since 6, compact rows since 9. Use the candidate for idle keyboard release.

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

[Chart and table contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/STANDALONE.md) · [Try a day](../assets/review.html#days) · both since 7.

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

[Copy contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/BUTTONS.md) · [Try a snapshot](../assets/review.html#snapshot) · copy helper since 2, shared presentation since 13. Requires AceGUI and its widgets.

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

For **live history inside a window**, [#79](https://github.com/NullStatBonus/wow-libthatthat/issues/79) is covered by the candidate's [working history example](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY-TEXT.md#live-history). Check `ns.LTTProvider(15, "NewMultiline")`, then `lib.NewMultiline(parent, {mode="history", get=readSafeText})` and `view.Refresh(width)`. The host retains, filters and redacts history. On 14 keep the snapshot or an existing native history view.

## Settings

[Registered settings contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/SETTINGS.md) · [Try profiles](../assets/review.html#settings) · shell and profile adapter since 5, ordered sections since 6. The [complete starter](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/samples/starter/Main.lua) requires at least 9 for About and diagnostics.

The starter already registers one tree with AceConfigRegistry, owns one AceDB and opens `lib.NewSettingsWindow({app=name, title=name, pages=pages})` with `window.Open("home")`. Keep its localized pages, profile callbacks, `NotifyChange` and diagnostics. For a **new** tree, this is the equivalent LTT adapter. In the starter insert this block immediately before `local options=` in `OnInitialize`.

```lua
local lib, why = ns.LTTProvider(15, "NewSettingsWindow", "ProfileOptions")
if not lib then print(name, why) return end
local profiles, reason = lib.ProfileOptions(db)
if not profiles then print(name, reason) return end
```

Replace just the `profiles=LibStub("AceDBOptions-3.0"):GetOptionsTable(db),` line with `profiles=profiles,`. Existing hosts keep their wrapped group and keys. Never register twice or replace the host's database. Remove duplicate settings shells when routing works. Keep Home first, then feature pages, then Addon → optional Advanced → Profiles → About. Toggle the greeting, switch profile and switch back. Only the active profile should change, even after reload.

At this pin keep the host's [registration, refresh and Blizzard launchers #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75), existing [registered multiselect and inline layout #77](https://github.com/NullStatBonus/wow-libthatthat/issues/77), and Ace's [confirmation handling #78](https://github.com/NullStatBonus/wow-libthatthat/issues/78). Standalone controls do not provide these bindings. Minor 15 [settings search and deep links](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY.md#settings-links) can open a target in the same window. Preserve localized paths, cancellation and one write per accepted edit. If the shell is unavailable, use the existing safe settings route once or report the missing capability.

## Scan

[Progress contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY.md#compact-progress) · [Try a scan](../assets/review.html#scan) · [#80](https://github.com/NullStatBonus/wow-libthatthat/issues/80) has a working candidate API starting at 15.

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
| Work alongside a vendor | [`NewCompanionWindow(host, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/INTEGRATION.md#companion-windows) · 4. For an independent surface use [`NewWindow(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/WIDGETS.md) · 6 | Blizzard frame lifetime, eligibility and transactions |
| Browse grouped items as a tree, ledger or gallery | [`NewCollectionBrowser(parent, source)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/COLLECTIONS.md) · 6 | Stable keys, item data, filters and allowed commands |
| Scroll rows with different heights | [`NewList(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY-LISTS.md) · 15. Uniform columns can use `NewDataTable` · 7 | Measure rows, order results and choose the ID to reveal |
| Edit one value or several related fields | [`NewControl(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/STANDALONE.md) · 7 or [`NewForm(parent, items, changed)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/SHARED.md) · 10 | Localized labels, validation, persistence and permissions |
| Narrow results without reopening the menu | [`NewActionMenu(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY-ACTIONS.md) · 6. Require 15 for `keepOpen` or deferred search on supported fields | Filter logic, selections and expensive queries |
| Review an item before acting | [`NewItemCue(parent, options)` and `NewConfirmation(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/WIDGETS.md) · 6 | Item links, actual cost, confirmation rules and protected actions |
| See a transient event or permanent record | [`NewToastQueue(parent, width, capacity, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/SHARED.md) · 10, [`FormatChatLine(title, ...)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/COMMUNICATIONS.md) or [`NewLogger(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/LOGGING.md) · 12 | Channel, redaction, lifetime, storage and chat delivery |

See [all eleven 1.0.15 interactions](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/GALLERY.md) for position recovery, sorting, item drops, settings links and paste. For a missing shared capability, search existing issues, state the smallest reproduction and measurable pass condition, and keep a safe fallback. A proposed feature or prototype cannot satisfy a dependency.
