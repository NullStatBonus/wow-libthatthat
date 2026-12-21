# What do you want the player to do?

[Try five interactive examples](../assets/review.html) · [Review a design and start an addon](first-addon.md) · [Full component guide](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/WIDGETS.md)

Pick the player task below to see a working browser preview and a CI-tested Lua snippet you can copy directly into your addon. Download `review.html` and open it locally to try every control with fictional TrailKit data before launching the game. Each Lua snippet focuses on the shared LTT widget while your addon provides the surrounding frame, data and business rules.

**1.0.17 candidate** for Classic Era and WoW Forever. Use the same reviewed checkout for the generator, snippets and verification. This guide uses [`7972b4f810c4d2cb2d15b9388f729ea57778a6a2`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/LibThatThat-1.0.lua). Verify the installed method and active minor before using a newer option.

## Audit first

Write down the player's task, trigger, screen, client, data source and possible side effects. For an existing addon, trace each entry point to its frame. Note direct Ace presentation, wrappers, pooled access, duplicated code, native actions and fallbacks. Check both manifests, packaged files and active provider separately. Mark missing evidence unknown. Record [the audit](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/ADOPTION.md#start-with-an-audit) in the integration issue before implementation, with permission to post.

| Player goal | Start here | What the addon decides |
| --- | --- | --- |
| [See low supplies and inspect one](#supplies) | `NewTracker` for a compact list with a selection callback | Low threshold, counts and what inspection opens |
| [Compare days and inspect a result](#days) | `NewChart` for the pattern and `NewDataTable` for exact values | Date boundaries, formatting and detail by ID |
| [Copy diagnostics](#snapshot) | `NewCopyWindow` for a frozen report, or `NewMultiline` for live inline history | Redaction allowlist, retention and export |
| [Edit settings and switch profiles](#settings) | `NewSettingsWindow` and the complete `NewProfilesPage` descriptor | AceDB or native store, locks, callbacks and registration |
| [Follow a scan](#scan) | `NewProgress` with a text label while the total is unknown | Scan lifecycle, counts, cancellation and messages |

**Check the provider at use time.** The generated `ns.LTTProvider(minimum, ...)` verifies both the active LibStub minor and every named method. Older consumer helpers sometimes check only one method, so inspect the helper and verify every required method explicitly. Another addon can supply the active LibStub copy, and the first copy at the same minor wins, so compare SHA-256 hashes as well. When a capability is unavailable, explain why and keep safe existing paths for ordinary tasks. Profiles never falls back to another renderer. Never touch pooled controls, and preserve independent installs, Blizzard protected actions and host-owned transactions.

The floors below identify the first public capability. The examples require **17** for native settings and copy, **16** for Profiles and **15** for the other tasks. For an older pin check that revision's options, dependencies and interaction tests. After [browser approval](first-addon.md#review-before-coding), append the desired Lua block to the generated `Main.lua` unless instructed otherwise. The starter supplies `name`, `ns` and the locale table `L`. Use the addon’s visible content frame as `parent`. Construct once per parent, refresh on changes and hide with the parent. Handle `nil, reason` at the call site. Assertions below check fixed example inputs.

## Supplies

[Tracker contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/WIDGETS.md) · [Try inspection](../assets/review.html#supplies) · basic tracker since 6, compact rows since 9. Use minor 15 or later for idle keyboard release.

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

[Chart and table contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/STANDALONE.md) · [Try a day](../assets/review.html#days) · both since 7.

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

[Copy contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/BUTTONS.md) · [Try a snapshot](../assets/review.html#snapshot) · native snapshots require minor 17. The existing AceGUI path remains available for older callers.

```lua
local report
function ns.CopyReport()
    local lib, why = ns.LTTProvider(17, "NewCopyWindow")
    if not lib then return nil, why end
    if not report then
        report, why = lib.NewCopyWindow(nil, {native=true, selectTitle=L["Select all"]})
        if not report then return nil, why end
    end
    local safe = name .. "\n" .. L["Items checked"] .. " 24"
    return report.Show("diagnostics", L.Diagnostics, safe, L["Select and copy"])
end
```

Bind `ns.CopyReport` to the export action. Reuse the controller. `Close()` clears the snapshot, and `IsOpen()` reports its lifetime. Build an allowlist of safe fields first. The player selects and copies a fixed report, then Escape closes it. Remove the extra copy dialog. Never send it to chat automatically. If unavailable, keep the existing sanitized export or disable copying with a localized reason.

For **live history inside a window**, [#79](https://github.com/NullStatBonus/wow-libthatthat/issues/79) is covered by the [working history example](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/GALLERY-TEXT.md#live-history). Check `ns.LTTProvider(15, "NewMultiline")`, then `lib.NewMultiline(parent, {mode="history", get=readSafeText})` and `view.Refresh(width)`. The host retains, filters and redacts history. On 14 keep the snapshot or an existing native history view.

## Settings

[Registered settings contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/SETTINGS.md) · [Try profile persistence](../assets/review.html#settings) · standard Profiles page since 16. The [complete starter](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/samples/starter/Main.lua) uses `native=true` on 17 with rendered pages and the shared Profiles descriptor. Managed settings load LibStub, CallbackHandler and AceDB. The starter skips AceConfig, AceGUI and AceDBOptions.

The [standard Profiles page](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/PROFILES.md) is already wired in the starter. Find this block where the window is built. Keep its rendered pages, profile callbacks and diagnostics.

```lua
local provider,reason=ns.LTTProvider(16,"NewProfilesPage")
if provider then
    pages[#pages+1]=assert(provider.NewProfilesPage(ns.ProfileActions(db)))
else
    pages[#pages+1]={id="profiles",title=L.Profiles}
    reply(L.Profiles.." · "..reason)
end
```

**Try it and see it work.** Toggle a preference on **Home**, switch away to another profile and back, click **Reset Profile → Cancel**, then `/reload` and confirm your preference survived with zero writes on Cancel.

For a host that already describes its pages in AceConfig, use [the minor 17 bridge](#existing-addons-on-17). Preserve localized routes and the original writer. A failed page must never open the old settings window.

## Scan

[Progress contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/GALLERY.md#compact-progress) · [Try a scan](../assets/review.html#scan) · [#80](https://github.com/NullStatBonus/wow-libthatthat/issues/80) has a public API starting at 15.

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
| Work alongside a vendor | [`NewCompanionWindow(host, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/INTEGRATION.md#companion-windows) · 4. For an independent surface use [`NewWindow(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/WIDGETS.md) · 6 | Blizzard frame lifetime, eligibility and transactions |
| Browse grouped items as a tree, ledger or gallery | [`NewCollectionBrowser(parent, source)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/COLLECTIONS.md) · 6 | Stable keys, item data, filters and allowed commands |
| Scroll rows with different heights | [`NewList(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/GALLERY-LISTS.md) · 15. Uniform columns can use `NewDataTable` · 7 | Measure rows, order results and choose the ID to reveal |
| Edit one value or several related fields | [`NewControl(parent, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/STANDALONE.md) · 7 or [`NewForm(parent, items, changed)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/SHARED.md) · 10 | Localized labels, validation, persistence and permissions |
| Narrow results without reopening the menu | [`NewActionMenu(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/GALLERY-ACTIONS.md) · 6. Require 15 for `keepOpen` or deferred search on supported fields | Filter logic, selections and expensive queries |
| Review an item before acting | [`NewItemCue(parent, options)` and `NewConfirmation(parent)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/WIDGETS.md) · 6 | Item links, actual cost, confirmation rules and protected actions |
| See a transient event or permanent record | [`NewToastQueue(parent, width, capacity, options)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/SHARED.md) · 10, [`FormatChatLine(title, ...)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/COMMUNICATIONS.md) or [`NewLogger(host)`](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/LOGGING.md) · 12 | Channel, redaction, lifetime, storage and chat delivery |

See [all eleven 1.0.15 interactions](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/GALLERY.md) for position recovery, sorting, item drops, settings links and paste. For a missing shared capability, search existing issues, state the smallest reproduction and measurable pass condition, and keep a safe fallback. A proposed feature or prototype cannot satisfy a dependency.

## Existing addons on 17

Inspect the installed package, the winning library and the symbols together. On minor 17 use these task-specific paths. Older copies keep the last safe, supported path or explain the unavailable action. An unavailable approval always leaves the action blocked.

| Player intent | Compose | Keep in the host |
| --- | --- | --- |
| Reach the same preferences from anywhere | [NewSettingsLauncher](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/LAUNCHERS.md) opens the same NewSettingsWindow as the slash command. Keep Home first, Advanced if needed, Profiles, About last. | Category identities, localized titles, deep links and the standalone opener when categories are unavailable |
| Edit an existing registered group | [NewSettingsRegistry and NewFormPage](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/REGISTRY.md) bind the existing tree, including multiselect, inline groups and supported execute confirmations. New screens can use direct fields. | Replace the old `RegisterOptionsTable` call once. Preserve the app name, provider and setter. One notification per change. Pass stable scope and target keys. |
| Jump, expand or inspect a row | [NewTracker](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/TRACKERS.md) with stable IDs, `expand` and `secondary`. Use `fit=true` for a small HUD. | Page changes, data, permission and host movement. Remove edits to private scrollbars, pooled controls and keyboard handlers. |
| Read a dense vendor report | [NewCompanionWindow](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/REPORT-COMPANIONS.md) with NewList, NewProgress and NewStatus. Reuse the report in a standalone window. | Data, filters, sorting, transaction evidence and merchant availability |
| Authorize a specific operation | [NewConfirmation or a decision window](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/MERCHANT-REVIEW.md). A lasting exception gets a separate review. On `busy` defer visibly until the player asks again. | Revalidate target, terms and owner. Settle each submission once. Preserve secure input. |
| Understand warnings or failed presentation | [NewToastQueue, trainer and preview examples](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/DECISION-NOTICES.md), [NewItemCue overlays](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/DECISION-BAGS.md) and [safe retry](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/DECISION-RECOVERY.md). | Lifetime, sound, provider facts and redaction. Never print an entire report on failure. |

Keep the existing addon's loader and storage. To compare **new** managed projects, use `--preset ace3` for AceAddon or `--preset foundry` for Foundry. Optional `--events` demonstrates merchant-close cancellation. All three setups share feature files and use AceDB with CallbackHandler. [Startup reference](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/TOOLING.md#what-gets-installed).
