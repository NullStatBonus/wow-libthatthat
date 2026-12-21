# Eleven reusable interactions · minor 15

Use the smallest component that fits the player's task. The [review addon](../samples/Gallery.lua) uses synthetic data. Your addon decides which actions are allowed, which values to save and how to translate labels. Existing consumers can leave every new option unset. Resolve the active provider at the point of use and require minor 15 before using these features, including options on existing methods.

| Review | Player task | Public API |
| --- | --- | --- |
| 01 | Fill in a late name without repainting its neighbors | [NewDataTable or NewList · Invalidate](GALLERY-LISTS.md#update-a-visible-row) |
| 02 | Change several filters in one menu | [NewActionMenu or multi · keepOpen](GALLERY-ACTIONS.md#keep-a-filter-menu-open) |
| 03 | Read differently sized rows without losing the current entry | [NewList · Anchor and Reveal](GALLERY-LISTS.md#reveal-a-key-in-a-mixed-height-list) |
| 04 | Recover a misplaced window | [CapturePosition and FitPosition](#window-recovery) |
| 05 | Drop an eligible item onto a cue or search field | [NewItemCue or search · itemDrop](GALLERY-ACTIONS.md#opt-into-item-drops) |
| 06 | Sort a column with the mouse or keyboard | [NewDataTable · sortable and FocusHeader](GALLERY-LISTS.md#sort-a-fixed-height-table) |
| 07 | Find a setting and return to the same search | [NewSettingsWindow · NewSearch, Reveal and Back](#settings-links) |
| 08 | Defer costly filtering while typing | [searchDelay](GALLERY-ACTIONS.md) on search controls, trackers and collection browsers |
| 09 | Select live history in an existing view | [NewMultiline · history](GALLERY-TEXT.md) |
| 10 | Follow an operation with or without a known total | [NewProgress](#compact-progress) |
| 11 | Preview and validate a paste before committing | [NewMultiline · paste](GALLERY-TEXT.md#editable-paste) |

## Window recovery

After layout, capture a position relative to the same point on the parent. The default is `CENTER`. Any of the nine standard points works. Save only through the host's approved move or profile action. Refit after an effective scale, parent size or window size change.

```lua
local function candidate()
    return lib.CapturePosition(window, UIParent, "TOPLEFT")
end

local function restore(saved)
    local pos, why = lib.FitPosition(window, UIParent, saved)
    if not pos then return nil, why end
    window:ClearAllPoints()
    window:SetPoint(pos.point, UIParent, pos.point, pos.x, pos.y)
    return true
end
```

Captured `{point, x, y}` uses parent units. Fitted offsets use the moving frame's units for `SetPoint`. Keep the original capture for future displays. Oversized windows keep the top left reachable. Both helpers return `nil, reason` for unusable geometry or invalid positions. The host owns frame placement and protected-action checks.

## Settings links

Use [NewSettingsWindow](SETTINGS.md) with its existing Ace3 dependencies. Declare localized targets only for settings you want people to find. For an Ace page, the default path is the page's option path plus the target ID. Override it with a full `path` for a nested entry. For a custom page, `resolve(body, view)` returns its current LTT row or frame, or `nil, reason`. Never retain a pooled Ace control.

```lua
local search
local pages = {
    {id="home", title=L.Home, render=function(body, width, view, height)
        if not search then
            search = assert(view.NewSearch(body, {
                empty=L.NoResults, unavailable=showReason,
            }))
            search.frame:SetPoint("TOPLEFT")
        end
        assert(search.Refresh(width, height))
        return height
    end},
    {id="alerts", title=L.Alerts, targets={
        {id="rare", title=L.RareAlerts, aliases={L.Treasure},
         path={"alerts", "rare"}, disabled=rareAlertsDisabledReason},
    }},
}
local settings = assert(lib.NewSettingsWindow({app=app, title=L.Name, pages=pages}))
```

This example assumes an already registered Ace app. For custom pages see [review 07](../samples/Gallery.lua). Search uses literal substrings of the title, page and aliases. Optional `disabled()` returns a reason or nil. Optional `expand()` opens host-owned groups before rendering. Refresh the search after availability changes.

`settings.Reveal("alerts", "rare", restore)` opens, scrolls to and highlights the live control. It returns `true` or `nil, reason`. A search creates its own return action and restores the search if the destination cannot be resolved. Wire a Back command to `settings.Back()`. Escape reaching the window also goes back. For direct links supply your own optional `restore()` callback and handle unavailable destinations.

## Compact progress

```lua
local progress = assert(lib.NewProgress(parent))
progress.frame:SetPoint("TOPLEFT")
local height = assert(progress.Render(180, L.Starting, 0, nil))
assert(progress.Update(L.Scanned:format(17, 50), 17, 50))
progress.Clear()
```

`Render(width, text, current, total[, opacity])` takes at least 60 units and returns height. `Update` reuses the label and textures. Supply short localized text, a finite current count and a finite total or nil. The fill clamps to the track. A missing or nonpositive total or zero track opacity leaves only the label. The host publishes updates, handles cancellation and calls `Clear()` to hide the display. Call `Render` again to restart or resize.

For a fixed set of categories, use `progress.RenderSegments(width,caption,segments[,captionWidth])`. Each equal-width slot takes `{base={r,g,b}, parts={{fraction=0.5,color={r,g,b}}}, tip=label}`. Fractions within one slot sum to at most one. The base shows through the remainder. Repeat the call when values change. `Render` returns to a single track. The host supplies the caption, colors and meaning.

## Review both clients

With a compact `NewTracker` visible, type in chat and another editor before and after refreshing and reopening the tracker. An idle tracker has no key handler. Only deliberate `Focus(index[, secondary])` enables keyboard actions. Verify Enter activates once and Escape, refresh, hide and combat release focus.

Run `make test-ct` for the minimal build. To include Ace3 for the settings example, set the [Ace test environment](../CONTRIBUTING.md) and run `python3 -B tests/release_check.py --ace ../wow-keepthat/KeepThat/Libs`. This replaces `build/LTTReleaseCheck.zip` after both offline clients pass. The optional modules live only in that test package.

Extract the single folder into a test client's Interface/AddOns directory, reload and enter `/lttcheck15`. Use the selector to try all eleven examples on Classic Era and WoW Forever. Check native keyboard focus and tooltips, row recycling while scrolling, drag and drop with eligible and ineligible items, changed display scale, small windows, real clipboard input, multibyte selection and Escape. Remove the test addon and reload afterward. Its copy can become the active LibStub provider.
