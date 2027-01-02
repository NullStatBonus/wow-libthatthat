# Open the same settings window from Game Settings

[Settings windows](SETTINGS.md#rendered-pages) · [Interactive example](foundation/settings.html#kt/compare) · [Issue #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75)

Minor 17 provides a Blizzard category with one LTT action. Selecting the category displays the action. Clicking it opens the existing window. No Ace registration, second settings tree or saved data is required.

## One category

Create the window once. Keep your slash command registered independently so it works even when Game Settings is unavailable. This example assumes `window` is the controller from `lib.NewSettingsWindow` and `L` holds localized strings.

```lua
local function openSettings(id)
    return window.Open(id or "home")
end

-- Your slash handler calls openSettings("home").
local launcher, reason = lib.NewSettingsLauncher(window, {
    app = "TrailKit",
    title = L.Title,
    action = L.OpenSettings,
    open = openSettings,
})
if not launcher then report(reason) end
```

Set `app` to a stable, addon-specific name. The player sees `title` as the parent and `action` on the button. Omit `open` to call `window.Open(id)` directly. Supply it if your existing router also handles aliases, nested links or host checks. Dispatch exactly once. Keep slash parsing and advanced links such as `window.Reveal(pageID, targetID)` in the addon.

## Parent and children

To add subcategories, pass `categories` in the same options table **before the first registration**. Every entry must point to a non-legacy page in the same window. Use `window.HasPage(id)` to check a route. Your Profiles page still uses [the shared descriptor](PROFILES.md).

```lua
local launcher, reason = lib.NewSettingsLauncher(window, {
    app = "TrailKit",
    title = L.Title,
    action = L.OpenSettings,
    open = openSettings,
    categories = {
        {id="home",      key="TrailKit_parent", title=L.Home},
        {id="materials", key="TrailKit Browse", title=L.Materials, action=L.OpenMaterials},
        {id="profiles",  key="TrailKit_profiles", title=L.Profiles},
        {id="about",     key="TrailKit_about", title=L.About},
    },
})
```

- `id` selects the page. `key` identifies the launcher inside this app and defaults to `id`. Keep both unique. A key can preserve a previous app name without registering another options table.
- Each entry needs a localized `title`. Home is required. Its parent displays the top-level addon title. Children follow the supplied order, with Advanced, Profiles and About last when present.
- A child can override `action`. Keep a default action on the parent options. Update dynamic content inside your existing pages.

## Activation and cleanup

The launcher never takes keyboard focus on show. From a deliberate keyboard shortcut call `launcher.Focus(key)` on the displayed category. Enter or Space opens it. Escape releases focus. `launcher.Activate(key)` is the equivalent explicit activation for that visible category. Use your normal opener for slash commands.

Activation respects combat and asks Blizzard to close Game Settings. If Blizzard keeps it open to resolve pending changes, activation returns `nil, "pending"`. Resolve the native question, then activate again if needed. There is no queued replay. A host opener can return `nil, reason` on failure.

Repeat registration on the same window with the same category definitions to reuse the controller. A fresh host router replaces the previous one. Call `launcher.Release()` only when tearing down that controller’s host, never on ordinary window close. It clears the route and hides its buttons. Blizzard retains published categories until UI reload. A replacement window can reclaim the same definitions.

| Result | What to do |
| --- | --- |
| `combat` or `busy` | Retry after combat or the current operation. |
| `unavailable` | Keep the standalone opener. Check that the category APIs exist and the intended category is visible for activation. |
| `launcher`, `categories`, `home` or `category` | Check the controller, titles, action, array and page IDs. A bad route or repeated key also returns the offending page ID as the third value. |
| `conflict` | Another window owns the app or its definitions changed. Release the previous owner before replacing it. Changes to published category definitions require a UI reload. |
| `publish` | Registration failed. Preserve slash access. A failure before final publication can be retried. An error during final publication blocks duplicate attempts until UI reload. |

Verify on Classic Era and WoW Forever. Open a child, dismiss it, change profiles through your slash route and revisit the same child. Count one open per activation and no writes on selection. Verify combat and the native pending-changes prompt. The [automated tests](../tests/ct/test_launchers.lua) simulate Blizzard’s category boundary.

## Minimap button (LibDataBroker and LibDBIcon)

LTT does not bundle or manage minimap icons. If your addon ships `LibDataBroker-1.1` and `LibDBIcon-1.0`, wire the button directly to the same LTT window opener used by your slash command and Game Settings launcher:

```lua
local LDB = LibStub("LibDataBroker-1.1", true)
local LDBIcon = LibStub("LibDBIcon-1.0", true)

local function setupMinimap(db, openWindow)
    if not LDB or not LDBIcon then return end
    db.profile.minimap = db.profile.minimap or {hide = false}
    local launcher = LDB:NewDataObject("TrailKit", {
        type = "launcher",
        text = L.Title,
        icon = addonIcon,
        OnClick = function(_, button)
            if button == "RightButton" then
                openWindow("home")
            else
                openWindow()
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine(L.Title)
            tooltip:AddLine(L.MinimapClickHint, 1, 1, 1)
        end,
    })
    LDBIcon:Register("TrailKit", launcher, db.profile.minimap)
end
```

- Pass the same `addonIcon` you give to `NewSettingsWindow` and `RegisterNotices`.
- Follow the [Settings standard](SETTINGS-STANDARD.md#minimap-button): put a check box named **Show the minimap button** on **Home** whose getter returns `not db.profile.minimap.hide` and whose setter sets `db.profile.minimap.hide = not on` and calls `LDBIcon:Show("TrailKit")` or `LDBIcon:Hide("TrailKit")`.
- If `minimap` is stored per profile, call `LDBIcon:Refresh("TrailKit", db.profile.minimap)` after a profile switch.
