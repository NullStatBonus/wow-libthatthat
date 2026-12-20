# What do you want the player to do?

[Try five interactive examples](../assets/review.html) · [Review a design and start an addon](first-addon.md) · [Integrate an existing addon](integration.md) · [Full component guide](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md)

Pick the player task below to see a working browser preview and a CI-tested Lua snippet you can copy directly into your addon. Download `review.html` and open it locally to try every control with fictional TrailKit data before launching the game. Each Lua snippet focuses on the shared LTT widget while your addon provides the surrounding frame, data and business rules.

**1.0.16 · LibStub minor 16** [`617f688f80f56a14695883863dc699a361852948`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/LibThatThat-1.0.lua) on Classic Era and WoW Forever. These recipes require this reviewed source or a verified compatible provider. A packaged 1.0.14 copy does not include the minor 15 history and progress APIs.

## Audit first

Before writing Lua, write down the player's task, trigger, screen, target clients, data source and side effects. In an existing addon, trace each slash command, event and launcher to its actual frame. Note direct Ace rendering, custom wrappers, pooled frame access, duplicated layout code, native actions and fallbacks. Inspect both TOC manifests, packaged files and the active provider separately, and mark unobserved facts unknown. Record [the audit](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/ADOPTION.md#start-with-an-audit) in the integration issue before implementation, with permission to post.

| Player goal | Start here | What the addon decides |
| --- | --- | --- |
| [See low supplies and inspect one](#supplies) | `NewTracker` for a compact list with a selection callback | Low threshold, counts and what inspection opens |
| [Compare days and inspect a result](#days) | `NewChart` for the pattern and `NewDataTable` for exact values | Date boundaries, formatting and detail by ID |
| [Copy diagnostics](#snapshot) | `NewCopyWindow` for a frozen report, or `NewMultiline` for live inline history | Redaction allowlist, retention and export |
| [Edit settings and switch profiles](#settings) | `NewSettingsWindow` and the complete `NewProfilesPage` descriptor | AceDB or native store, locks, callbacks and registration |
| [Follow a scan](#scan) | `NewProgress` with a text label while the total is unknown | Scan lifecycle, counts, cancellation and messages |

**Check the provider at use time.** The generated `ns.LTTProvider(minimum, ...)` verifies both the active LibStub minor and every named method. Older consumer helpers sometimes check only one method, so inspect the helper and verify every required method explicitly. Another addon can supply the active LibStub copy, and the first copy at the same minor wins, so compare SHA-256 hashes as well. When a capability is unavailable, explain why and keep safe existing paths for ordinary tasks. Profiles never falls back to another renderer. Never touch pooled controls, and preserve independent installs, Blizzard protected actions and host-owned transactions.

Each section lists the first minor that introduced the API. These recipes require **16** for Profiles and **15** for the other tasks. After [browser approval](first-addon.md#review-before-coding), append the Lua block to TrailKit's `Main.lua` (which already provides `name`, `ns` and `L`), or adapt `L` to your own locale table. Pass your addon's visible content frame as `parent`, construct each controller once per parent, refresh on data changes and hide with the parent. Always handle `nil, reason` at the call site.

## Supplies

![TrailKit supplies tracker with three low items, Linen cloth selected at 2 of 8, and the selection callback note](../assets/images/example.png)

[Tracker contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · [Try inspection](../assets/review.html#supplies) · basic tracker since 6, compact rows since 9, idle keyboard release since 15.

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

**Try it and see it work.** Call `ns.Supplies(parent, function(id) print(id) end)`. Clicking **Linen cloth** prints `"linen"` once. Emptying `rows` and calling `list.Refresh()` displays **Stocked up**. Typing when the tracker is idle still goes straight to chat.

**Adapt to your addon.** Replace `rows` with your filtered inventory using unique, nonempty string IDs (`tostring(itemID)` for numeric IDs) and localized labels, then call `list.Refresh()` when counts change. The preview icons represent optional host-formatted inline textures in `title`. Delete hand-built row buttons, scroll code and custom key handlers. Your addon still owns low thresholds and action checks. If `NewTracker` is unavailable, keep a read-only count or existing accessible list. Verify chat accepts typing before and after refresh, Escape and hide/show.

## Days

![TrailKit daily bar chart and matching totals table with Tuesday selected at 18 items in both views](../assets/images/days.png)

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

**Try it and see it work.** Call `ns.Days(parent, function(id) print(id) end)`. Clicking Tuesday's bar in the chart or Tuesday's row in the table both send `"tue"` to `inspect`.

**Adapt to your addon.** Join numeric series values and localized strings under one shared row ID so both views stay synchronized. Delete custom bar-drawing and row-pooling code. Your addon decides how to represent gaps versus zeros and what detail opens on click. If only exact lookup matters or `NewChart` is missing, use a verified `NewDataTable` alone or keep a short text summary.

## Snapshot

![TrailKit diagnostic snapshot dialog with only two safe lines selected for copying](../assets/images/snapshot.png)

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

**Try it and see it work.** Bind `ns.CopyReport` to an export button. Clicking opens a frozen dialog with only the redacted lines selected so the player can copy immediately and press Escape to close.

**Adapt to your addon.** Always assign `LibStub("AceGUI-3.0", true)` to a local before calling `lib.NewCopyWindow(gui)` because passing LibStub's two return values inline sends the minor as `options`. Build `safe` from an explicit allowlist of non-sensitive fields, remove custom copy frames and never post reports to chat automatically. If unavailable, keep an existing sanitized export or disable copying with a localized reason.

For **live inline history inside a window**, [#79](https://github.com/NullStatBonus/wow-libthatthat/issues/79) is covered by the [working history example](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-TEXT.md#live-history). Check `ns.LTTProvider(15, "NewMultiline")`, call `lib.NewMultiline(parent, {mode="history", get=readSafeText})` and refresh with `view.Refresh(width)`. Your addon retains, filters and redacts the history. On minor 14 keep a frozen snapshot or an existing native history view.

## Settings

![TrailKit settings Profiles page showing the six shared profile controls](../assets/images/skill-profile.png)

[Read the offline Profiles contract](integration.md#settings-and-profiles) for the snapshot fields, protected keys and operation table.

[Registered settings contract](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SETTINGS.md) · [Try profile persistence](../assets/review.html#settings) · standard Profiles page since 16. The [complete starter](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/samples/starter/Main.lua) requires at least 9 for About and diagnostics.

The [standard Profiles page](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/PROFILES.md) is already wired into the TrailKit starter. Find this block where `Main.lua` builds the settings window, and keep its single registered AceConfig tree, profile callbacks and diagnostics.

```lua
local provider,reason=ns.LTTProvider(16,"NewProfilesPage")
if provider then
    pages[#pages+1]=assert(provider.NewProfilesPage(ns.ProfileActions(db)))
else
    print(name,L.Profiles,reason)
end
```

**Try it and see it work.** Toggle a preference on **Home**, switch away to another profile and back, click **Reset Profile → Cancel**, then `/reload` and confirm your preference survived with zero writes on Cancel.

**Adapt to your addon.** Insert the descriptor between optional Advanced and About in the Addon section, keeping Home first. Never render Profiles through Ace or a custom fallback. When minor 16 is unavailable, report the missing feature and leave other pages usable. Pass `read` and `apply` to `NewProfilesPage` so LTT displays the single confirmation for switch, reset, copy and delete, then calls raw AceDB or host operations once without AceConfigDialog or duplicate prompts.

At this pin keep host [registration, refresh and Blizzard launchers #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75), existing [registered multiselect and inline layout #77](https://github.com/NullStatBonus/wow-libthatthat/issues/77), and Ace's [other registered confirmations #78](https://github.com/NullStatBonus/wow-libthatthat/issues/78). Standalone controls do not supply those bindings. Minor 15 [settings search and deep links](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY.md#settings-links) can open a target inside the same window. Preserve localized paths, cancellation and one write per accepted edit. If the shell is unavailable, report the missing capability and route only unrelated pages through their original opener.

## Scan

![TrailKit progress meter showing Checked 17 of 50 with Advance and Cancel controls](../assets/images/scan.png)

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

**Try it and see it work.** Call `local meter, why = ns.Scan(parent)` when a scan begins. Because the initial total is `nil`, LTT displays only **Finding items**. Once the total is known, call `meter.Update(L["Checked %d of %d"]:format(17, 50), 17, 50)` to show the clamped progress bar. Call `meter.Clear()` on cancel or dismissal, and call `Render` again before starting the next scan.

**Adapt to your addon.** Delete custom bar painting while keeping scan scheduling, cancellation and localized counts in your addon. Never invent a fake percentage, and use a plain label for a synchronous single-step count. On minor **14** or a partial 15, feature-check `ns.LTTProvider(6, "NewStatus")` and use `lib.NewStatus(parent)` with `status.Render(240, "info", L.Scan, L["Finding items"])`, or update an existing native label.

## Other tasks

Reuse an existing container before adding a new window. Each number below is the first LibStub minor that provides the named API. Check individual options against your pinned revision.

| If the player wants to… | Use the smallest fit | Keep in the addon |
| --- | --- | --- |
| Work alongside a vendor | [`NewCompanionWindow(host, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/INTEGRATION.md#companion-windows) · 4. For an independent surface use [`NewWindow(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · 6 | Blizzard frame lifetime, eligibility and transactions |
| Browse grouped items as a tree, ledger or gallery | [`NewCollectionBrowser(parent, source)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/COLLECTIONS.md) · 6 | Stable keys, item data, filters and allowed commands |
| Scroll rows with different heights | [`NewList(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-LISTS.md) · 15. Uniform columns can use `NewDataTable` · 7 | Measure rows, order results and choose the ID to reveal |
| Edit one value or several related fields | [`NewControl(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/STANDALONE.md) · 7 or [`NewForm(parent, items, changed)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SHARED.md) · 10 | Localized labels, validation, persistence and permissions |
| Narrow results without reopening the menu | [`NewActionMenu(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY-ACTIONS.md) · 6. Require 15 for `keepOpen` or deferred search on supported fields | Filter logic, selections and expensive queries |
| Review an item before acting | [`NewItemCue(parent, options)` and `NewConfirmation(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/WIDGETS.md) · 6 | Item links, actual cost, confirmation rules and protected actions |
| See a transient event or permanent record | [`NewToastQueue(parent, width, capacity, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/SHARED.md) · 10, [`FormatChatLine(title, ...)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/COMMUNICATIONS.md) or [`NewLogger(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/LOGGING.md) · 12 | Channel, redaction, lifetime, storage and chat delivery |

See [all eleven 1.0.15 interactions](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/docs/GALLERY.md) for position recovery, sorting, item drops, settings links and paste. When a shared capability is missing, search existing issues, state the smallest reproduction and measurable pass condition, and keep a safe fallback. A proposed feature or prototype never satisfies a runtime dependency.
