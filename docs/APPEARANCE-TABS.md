# Notices and Theme tabs

Every addon that joins shared notices adds both tabs to its Appearance page in the standard order: **Theme**, **Notices**, its own surface tabs, and **Sound** last. Follow the [Settings standard](SETTINGS-STANDARD.md) for page names, controls, and buttons.

The player sees one set of controls, a choice between **Only this addon** and **All compatible addons**, and a bar that says what changes. The choice shows only when the addon has its own group or its own theme.

On the **Theme** tab, clicking **All compatible addons** alone changes nothing. Changing theme, size, color, or opacity there makes every compatible addon use the shared theme and look at once. Each addon keeps its own saved theme. **Use its own theme** in an addon brings that theme back. Later changes in an addon that shares the theme leave it alone. The player can also choose **All compatible addons** in an addon that has its own theme. A change made there makes every addon follow again, including addons that went back.

## Step 1. Create the theme controller

Create one controller after the saved variables load:

```lua
local themes = assert(LTT.NewThemes({
    id = "MyAddon", addon = L["My Addon"],           -- stable id, name the player sees
    saved = db.global,                                 -- account-wide; LTT writes only saved.sharedTheme
    look = function() return db.profile.look end,      -- a table in the profile; add look = {} to the defaults
    get = function() return db.profile.theme end,
    set = function(id) db.profile.theme = id; return true end,
    applied = function(style) MyTracker.Paint(style) end, -- optional: color your own panels again
}))
```

Offer Black as a choice with `themes = {{id = "black", title = L["Black"], style = {["surface.panel.fill"] = {0, 0, 0}}}}`, but start new players and new profiles with `"classic"`. Keep `"black"` for a player who already sees it.

## Step 2. Pass the style to LTT windows

Pass `style = themes.Style()` to `NewSettingsWindow`, `NewWindow`, and other LTT windows. Remove `rgb` and `popupRgb` there, because an explicit `rgb` never follows a theme. For a panel made with LTT that has its own size and opacity settings, such as a tracker, pass `style = themes.Style({look = false})`. It follows the theme colors, but not the opacity and size of the Theme tab. When a window would not fit the screen at a large size, LTT reduces its frame size (never below its smallest size) so its content still grows to the chosen size. Its old frame size returns at a smaller setting. Call `themes.Refresh()` after a profile change.

## Step 3. Apply the look to your own panels

For panels that the addon draws itself, read `style.look` in `applied(style)`: `opacity`, `textOpacity`, and `iconOpacity` (`0` to `1`) and `scale` (`0.25` to `2.5`). `style.look` is `nil` when the player changed nothing, and a missing value means the default:

```lua
local look = style.look or {}
```

`applied` also runs for an addon with no LTT window open, after `Refresh`, when the look changed. LTT changes only its own windows. A status window or tracker with its own size and opacity settings keeps them in its own tab. If it is made with LTT, use `style = themes.Style({look = false})` as in Step 2.

## Step 4. Add the Theme and Notices tabs

```lua
local page = assert(LTT.NewTabbedPage({id = "appearance", title = L["Appearance"], tabs = {
    assert(themes.SettingsTab({strings = L})),
    assert(notices.SettingsTab({strings = L,
        before = {styleRow},                                          -- the addon's own rows above
        sample = function() ShowSample() end,                         -- the addon's own sample
        visible = function() return db.profile.style == "toast" end,  -- hide the shared settings for another style
        after = {extraRow},                                           -- the addon's own rows below
    })),
    myStatusWindowTab, mySoundTab,
}}))
```

`before` and `after` are `NewFormPage` items (fields, `heading`, `description`, `actions`, `create`). A bound item (`bind`) also needs `app` and `registry` in the options; its page texts go in `formStrings`. `sample` is `true` (default, LTT's own sample), `false` (no button), or a function (the addon's own sample, shown by the same **Show sample** button). The button is always after the `before` rows and above the shared settings, and it stays when `visible` hides the shared settings. `strings` maps the English text to a translation, so a table like `L` with English keys works.

An addon with its own page renderer uses one row instead:

```lua
local row = {create = function(parent, reflow) return assert(notices.NewSettings(parent, reflow, {strings = L})) end}
```

Use `themes.NewSettings(parent, reflow, {strings = L})` the same way.

## Step 5. Migrate the old toast look and place

Carry over the old look of the addon's own toast, together with the old place, once for each profile, after `SetScope`.

When the player changed **any** look value, pass the **whole** old look: every old value, including values still at the old default (for example `opacity = 1`). Any value left out comes from the look of all notices (background `1`, text and icons `1`, scale `1`), so the notice would change. Pass the old place with it too, else LTT picks a free place. Pass `nil` only when the player changed nothing.

```lua
local function MigrateNotices(raw)
    if not raw then return notices.Migrate(nil) end
    local changed = (raw.toastScale ~= nil and raw.toastScale ~= 100)
        or (raw.toastAlpha ~= nil and raw.toastAlpha ~= 100)
        or (raw.toastTextAlpha ~= nil and raw.toastTextAlpha ~= 100)
    local old = {}
    if raw.toastPosition or changed then
        local pos = raw.toastPosition or {point = "TOP", x = 0, y = -180} -- addon's old default place
        old.point, old.x, old.y = pos.point, pos.x, pos.y -- captured with CapturePosition(frame, UIParent, "TOP")
    end
    if raw.toastLocked == true then old.locked = true end
    if changed then
        old.scale = (raw.toastScale or 100) / 100
        old.opacity = (raw.toastAlpha or 100) / 100
        old.textOpacity = (raw.toastTextAlpha or 100) / 100
    end
    notices.Migrate(next(old) and old or nil)
end
```

Fields: `point`, `x`, `y` (all three or none), `locked` (works without a place), `scale` (`0.25` to `2.5`), `opacity`, `textOpacity`, `iconOpacity` (`0` to `1`), `color` (`{r, g, b}`), `rows` (`1` to `20`), `grow`. Pass `rows` only when the old toast showed another number than 3; an addon's own group shows 3 until it gets its own `rows` and never follows the shared stack's `rows`.

Convert percentages to `0` to `1` (or `0.25` to `2.5` for `scale`). Pass `nil` only when the player changed nothing. An old place or look from `Migrate` no longer gives the addon its own group. The addon joins the shared stack once. The old place and look wait, and return when the player turns on **Show in its own group**. A choice the player already made stays. Never delete the old saved values.

## Step 6. Remove duplicate controls

Remove the addon's own controls for toast size, opacity, color, and place. Keep the row that turns notices on or off, the choice of style, and sounds. Keep the old controls only as a fallback for an LTT without `notices.SettingsTab`.

For a surface with its own size and opacity, such as a tracker, panel, window, or companion window, use `lib.NewSurfaceLook` (since minor 22) to apply those settings and build the **Follow the theme** and look rows automatically through `surfaceLook.NewSettings(parent, reflow, options)`. On minor 21 or for a custom host-drawn surface, call `lib.NewLookSettings` directly:

```lua
assert(lib.NewLookSettings(parent, reflow, {
    get = function(name) return look[name] end,          -- 0 to 1; scale 0.25 to 2.5; color {r, g, b}; locked true or false
    set = function(name, value) look[name] = value; Paint(); return true end,
    fields = {"scale", "color", "opacity", "textOpacity", "iconOpacity", "locked"},
    strings = L, scope = function() return db.profile end,
    sample = ShowSample, move = StartMove, resetPosition = ResetPosition, defaults = DefaultLook,
}))
```

## Step 7. Keep what players already chose

The update must not change what a player sees, except the new standard shape of the notice. The saved theme id stays valid: keep the same `get`, `set`, and custom themes, such as `"black"`. An addon with the default look and no player choice follows the shared theme, also on a new profile or character. An own theme or look, also from an older version, stays. A change for all compatible addons switches every addon at once. Shared text opacity is at least `20%`. In `look.shared`, `nil` means no choice yet, `true` means sharing, and `false` means the player went back.

If the addon had its own window size or opacity settings that covered its LTT windows, move them once for each profile. Pass every old value that differs from LTT's own default (all `1`), including old addon defaults such as a background of `0.8`. Pass `nil` only when every old value is `1`:

```lua
-- Pass every old value that differs from 1, including old addon defaults (e.g. background 0.8); nil when all are 1.
themes.Migrate({opacity = 0.8, textOpacity = 0.9, iconOpacity = 0.9, scale = 1.1})
```

It returns `false, "migrated"` when this profile moved before. Call it after each profile change too. It also takes `color` and `iconOpacity`. `textOpacity` changes only text. If the old text setting also dimmed icons, pass the same value as `iconOpacity` too, so the windows look the same. If the addon draws its own panels with those settings, read `style.look` in `applied(style)`, or keep the old settings for that panel in its own tab. Never let two settings change the same thing.

### Profile changes with AceDB

Keep notice settings in step with AceDB profile callbacks. The theme look is in the profile table, so it follows by itself:

```lua
-- OnProfileChanged
notices.SetScope(db:GetCurrentProfile())
MigrateNotices(rawProfile)
themes.Migrate(oldThemeLook)
themes.Refresh()

-- OnProfileCopied(db, from)
notices.CopyScope(from)
MigrateNotices(rawProfile)

-- OnProfileReset
notices.ForgetScope()
notices.Migrate(nil)

-- OnProfileDeleted(db, name)
notices.ForgetScope(name)
```

Slash commands, keys, and imports that changed size, opacity, or color must keep working. Point them at the new place, with the same names and the same units as before:

```lua
local look = notices.Look()                 -- {scale, opacity, textOpacity, iconOpacity, color, rows, grow, locked, shared}
local ok, why = notices.SetLook({scale = 1.2, locked = true})
themes.SetLook({opacity = 0.7})
-- Clear a look choice back to its default with false (Lua drops nil keys from a table):
themes.SetLook({opacity = false, scale = false})
notices.SetLook({color = false})
```

Without a second argument they use the look that shows now. Pass `true` for all compatible addons, `false` for this addon only. Pass `false` as a field value to clear that choice back to its default (and to turn off `locked`); omitted keys stay unchanged because Lua cannot tell a missing key from `nil`. The same `false` rule applies to `NoticeSettings` (`SetLook`, `SetDisplay`, `SetCategory`, and `SetAddon`). `locked` (`true` or `false`) locks the place of the addon's own group. `Look().shared` is `true` while the addon shows in the shared stack; a chat command can use it to say that it changed the notices of all compatible addons.

Never delete or rename old saved values. With an older LTT, the old controls and the old values still work.

## Step 8. Test on both clients

Verify these checks on Classic Era and WoW Forever:

- Both tabs open.
- A change for only this addon changes no other addon.
- A change for all compatible addons changes them.
- Clicking **All compatible addons** on the Theme tab changes nothing by itself.
- A Theme tab change under **All compatible addons** updates every compatible addon at once.
- **Use its own theme** restores the addon's saved theme, and later shared changes from sharing addons leave it alone.
- Choosing **All compatible addons** in a non-sharing addon and changing a setting makes every addon follow again.
- Own rows show above and below the shared settings.
- The shared settings hide for another style.
- An addon with an old place or look joins the shared stack, and its old place and look return when the player turns on **Show in its own group**.
- A new profile or character with the default look follows the shared theme, and shared text opacity stays at least `20%`.
- An existing profile with a theme, size, and opacity looks the same after the update, on both clients.
- A reset stays after a reload.
- Old commands still work.
- An older LTT still shows the old controls.
- A profile switch shows the look of that profile.
- Both load orders work beside another LTT addon.
