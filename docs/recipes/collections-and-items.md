# Recipe: Collection Browser, Bag Overlays & Tooltips

> **Proven in *KeepThat*** · [Interactive Settings & Collection Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/settings.html) · [Collections Reference](../reference/lists-and-collections.md)

Use this pattern when players browse categorized items (crafting materials, collectibles, reagents), toggle per-item rules across multiple groups, see visual marks on bag slots, inspect details in `GameTooltip`, and receive non-intrusive loot toasts.

---

## Components composed

| Primitive | Min Minor | Role | Stays in Your Addon |
| --- | --- | --- | --- |
| `NewCollectionBrowser` / `NewCollectionPage` | 6 / 17 | Tree, Ledger, and Gallery views from one data source, plus movable inspector and `Suspend()` for drawers | Item catalog, profession trees, persistence, mark rules |
| `NewIconOverlay` | 10 / 11 | Independent tint, border, corner badge, and accessible description on bag/item icons | Bag scanning, slot ownership, combat deferral |
| `ItemTooltips` (`Register`, `Attach`) | 10 / 11 | Priority-ordered tooltip sections with Shift-only detail lines across load orders | Stock queries, item classification, caching |
| `NewToastQueue` | 10 | Timed toast stack with glide, fade, queue cap, and terminal lifecycle callbacks | Deduplication, loot triggers, saved style |
| `NewAppearanceEditor` | 6 / 8 | Turnkey RGB color, 4-channel opacity, scale, lock, and Move/Reset UI | Saved profile keys and live preview rendering |

---

## 1. One data source powering Tree, Ledger, and Gallery views

Items sharing the same numeric `itemID` across two professions automatically share marks while preserving distinct group paths.

```lua
local function buildMaterialsPage(lib)
    local source = {
        groups = function()
            return {
                {id = "smith", title = L.Blacksmithing, expanded = true, skill = 285},
                {id = "eng", title = L.Engineering, skill = 300},
            }
        end,
        children = function(group) return ns.Catalog.Rows(group.id) end,
        categories = {
            {id = "endgame", label = L.Endgame, rgb = {0.72, 0.45, 1.0}},
            {id = "leveling", label = L.Leveling, rgb = {0.35, 0.85, 0.45}},
        },
        getMark = ns.Catalog.ReadMark,
        setMark = ns.Catalog.WriteMark,
        detail = function(group, item) return ns.Catalog.Describe(group.id, item.itemID) end,
        run = ns.Catalog.RunAction,
        scope = function() return ns.db.profile end,
        strings = L.CollectionStrings,
        getMode = function() return ns.db.profile.viewMode end,
        setMode = function(mode) ns.db.profile.viewMode = mode end,
    }
    return {
        id = "materials",
        title = L.Materials,
        render = assert(lib.NewCollectionPage(source)),
    }
end
```

When opening a `NewDrawer` over the browser, call `local resume = view.collection.Suspend()` and pass `view.Guard(resume)` to `drawer.Open(...)` so Back/Escape restores the exact group, item, and search query.

---

## 2. Independent bag icon overlays

Attach `NewIconOverlay` to an item button or its icon texture. Always call `Clear()` when recycling slots and defer protected buttons until `PLAYER_REGEN_ENABLED`.

```lua
local overlays = {}

function ns.MarkBagSlot(button, itemID)
    local lib = ns.LTTProvider(10, "NewIconOverlay")
    if not lib then return end

    local mark = overlays[button]
    if not mark then
        mark = assert(lib.NewIconOverlay(button.icon or button))
        overlays[button] = mark
    end

    local rule = ns.GetItemRule(itemID)
    if not rule then
        mark.Clear()
        return
    end

    mark.Update({
        color = rule.rgb,
        opacity = ns.db.profile.tintOpacity,
        border = true,
        blend = "ADD",
        description = rule.label,
    })
end
```

---

## 3. Priority-ordered tooltip sections with Shift details

Lower priority numbers render first (for example, `10` for protection before `20` for market price), regardless of which addon loaded first.

```lua
local lib = ns.LTTProvider(10, "NewTooltipSections")
if lib and lib.ItemTooltips then
    ns.removeTip = lib.ItemTooltips.Register("MyAddon", "craft", 10, function(itemID, shift)
        local info = ns.GetCraftInfo(itemID)
        if not info then return nil end
        return {
            heading = L.KeepForCrafting,
            separator = true,
            icon = info.icon,
            rows = {
                {label = L.Profession, value = info.profession},
                {label = L.Owned, value = info.ownedText, shift = true},
            },
            status = info.bankUnknown and L.BankUnknown or nil,
        }
    end)
    ns.detachTip = lib.ItemTooltips.Attach(GameTooltip)
end
```

---

## 4. Timed loot toast queue

```lua
local queue = assert(lib.NewToastQueue(toastAnchor, 320, 3, {
    duration = 4,
    limit = 2,
    glide = 0.2,
    fade = 0.4,
    scope = function() return ns.db.profile end,
    appearance = function() return ns.ResolveToastStyle() end,
    notify = function(item, event)
        if event == "expire" or event == "cancel" or event == "discard" then
            ns.ReleaseDedupKey(item.dedupKey)
        end
    end,
}))
queue.Push({title = L.ArcaniteBar, subtitle = L.Blacksmithing, icon = 132096, dedupKey = 12360})
```

---

## Customization knobs

- **Collection view modes**: Omit `getMode`/`setMode` for session-only Tree/Ledger/Gallery switching, or bind them to SavedVariables.
- **Overlay blend modes**: Choose `"BLEND"`, `"ADD"`, or `"MOD"`, or disable full tint (`tint = false`) and show only a `corner = true` badge (`badge = "!"`).
- **Toast styling**: Return `scale`, `color`, `accent`, `titleFont`, `subtitleFont`, and normalized `background`/`text`/`icon` opacities from `appearance()`.

## Edge cases handled for you

- **Narrow windows**: Below `520px`, `NewCollectionBrowser` automatically switches from split-pane Tree+Details to a Back-navigated view.
- **Load-order independence**: `ItemTooltips` enforces deterministic section priority across independent addons.
- **Clean lifecycle**: Hiding a parent frame automatically cancels active `NewToastQueue` timers and clears attached `NewIconOverlay` visuals.
