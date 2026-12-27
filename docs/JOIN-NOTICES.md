# Joining Shared Notices

Shared notices put alerts from every joined addon into one fair stack so addons do not overlap on screen. Every notice uses the same 280 by 56 layout, shared scale, and shared opacity (an addon in its own group can have its own), while each addon keeps control of its own triggers, text, and sound choices. See [Notices and Theme tabs](APPEARANCE-TABS.md) to add the standard Theme and Notices tabs to your Appearance page.

## 1. Check that shared notices exist

An older copy of `LibThatThat-1.0` may load if another addon embeds a lower minor. Check `lib.RegisterNotices` before joining, and keep your old toast fallback when it is missing.

```lua
local LTT = LibStub("LibThatThat-1.0")
local notices = nil

local function ShowOldToast(title, detail, sound)
    -- Your existing NewToastQueue / NewToastStack code stays here.
end
```

## 2. Register once

Call `lib.RegisterNotices` once after your SavedVariables load. Pass a stable `id` (normally your addon folder name), a display `title`, an **account-wide** `saved` table (LTT writes only under `saved.notices`), a default `category`, and the active `scope` (such as your current profile name).

Standard categories: `"combat"`, `"group"`, `"loot"`, `"money"`, `"quests"`, `"world"`, `"skills"`, `"supplies"`, `"addons"`, `"other"`.

```lua
if LTT.RegisterNotices then
    notices = LTT.RegisterNotices("MyAddon", {
        title = "My Addon",
        saved = MyAddonDB, -- account-wide SavedVariables table
        category = "loot",
        scope = db:GetCurrentProfile(),
    })
end
```

If `saved.notices` was written by a newer library or hidden by the game, `RegisterNotices` returns `notices, "version"` or `notices, "protected"`. The handle still works for sending notices, and LTT writes nothing to `saved.notices` (for `"version"`, its `muted` and `maximum` choices in `shared.addons` and `shared.categories` still count unless a newer player change exists).

## 3. Send notices

Pass a stable, untranslated `type` and a player-facing `title`. Add `key` to update an active notice in place, `urgency` (`"very_low"`, `"low"`, `"normal"`, `"high"`, or `"emergency"`), and `sound` (`{id = soundKitID, channel = "Master"}` or `{file = pathOrFileID, channel = "SFX"}`; omit `sound` for silence).

```lua
local function NotifyDrop(itemID, itemName)
    if not notices then
        return ShowOldToast(itemName, "Added to your collection")
    end
    notices.Send({
        type = "item_collected",
        key = "item-" .. itemID,
        title = itemName,
        detail = "Added to your collection",
        urgency = "normal",
        sound = { id = SOUNDKIT.AUCTION_WINDOW_OPEN, channel = "Master" },
    })
end
```

`Send` returns `true, "muted"` when a notice is muted. That is not a failure, so do not show your own toast instead; only `"disabled"` and `"full"` return `false`.

For demos, samples, and tests, set `temporary = true` on `Send` (or on `RegisterNotices` options for a whole source). The notice still shows and plays its sound, and addons that keep a history leave it out. A temporary source never has its own place. Its notices use their category display or the shared stack. Temporary notices show above open windows; real notices stay below them. For sensitive notices that listeners must not save, repeat, or send anywhere, set `private = true` on `Send` (or on `RegisterNotices`); it still shows and plays its sound, and LTT leaves it out of **Recent notices** (LTT cannot enforce this on other addons).

```lua
notices.Send({ type = "sample", title = "Sample notice", temporary = true })
```

## 4. Cancel, change scope, and toggle on or off

- `notices.Cancel(key)` cancels one keyed notice; `notices.Cancel()` cancels all notices for your addon.
- `notices.SetScope(profileName)` cancels active notices and loads settings for the new profile scope. Call it whenever the player switches profiles.
- `notices.SetEnabled(enabled)` turns your addon's notices on or off (turning them off cancels active notices).

## 5. Migrate old positions and looks on first login

Call `notices.Migrate(old)` once per profile scope on first login and after `SetScope`. Read your **raw** saved table before defaults apply:

- Pass `nil` if the player never moved, locked, or styled the old toast (so it joins the shared stack).
- Otherwise, pass only what the player changed: `{point, x, y}` (all three or none, captured with `LTT.CapturePosition(frame, UIParent, "TOP")`), `locked` (needs no place), `scale` (`0.5` to `2`), `opacity`, `textOpacity`, `iconOpacity` (`0` to `1`), `color` (`{r, g, b}`), `rows` (`1` to `20`), and `grow` (`"up"` or `"down"`). Convert percentages first.

An addon with an old look starts in its own group, so its look changes no other addon. When a test build already moved the place, the look still arrives once and the addon gets its own group, unless the player chose the shared stack. `Migrate` returns `false, "migrated"` when nothing is left to move, and a choice the player already made for shared notices always wins. Never delete the old saved values. A locked place cannot be moved until the player turns off **Lock its place** in the **Shared notices** window.

```lua
local function MigrateScope(rawProfile)
    if not notices then return end
    if not rawProfile then
        notices.Migrate(nil)
        return
    end
    local old = {}
    local oldPos = rawProfile.toastPosition
    if oldPos then
        local f = CreateFrame("Frame", nil, UIParent)
        f:SetSize(280, 56)
        f:SetPoint(oldPos.point, UIParent, oldPos.point, oldPos.x, oldPos.y)
        local spot = LTT.CapturePosition(f, UIParent, "TOP")
        f:Hide()
        if spot then
            old.point = spot.point
            old.x = spot.x
            old.y = spot.y
        end
    end
    if rawProfile.toastLocked == true then
        old.locked = true
    end
    if rawProfile.toastScale and rawProfile.toastScale ~= 100 then
        old.scale = rawProfile.toastScale / 100
    end
    if rawProfile.toastAlpha and rawProfile.toastAlpha ~= 100 then
        old.opacity = rawProfile.toastAlpha / 100
    end
    if rawProfile.toastTextAlpha and rawProfile.toastTextAlpha ~= 100 then
        old.textOpacity = rawProfile.toastTextAlpha / 100
    end
    if next(old) == nil then
        notices.Migrate(nil)
    else
        notices.Migrate(old)
    end
end
```

## 6. Add a button to open Shared notices

Add one button in your addon's options that opens the shared **Shared notices** window (an addon that sends no notices can call `settings.OpenSettings()` on a `NoticeSettings` handle):

```lua
local noticeSettings = {
    actions = {
        {
            title = "Shared notices",
            run = function() notices.OpenSettings() end,
        },
    },
}
```

## What not to do

- **Do not draw your own toast stack** for joined notices.
- **Remove size, opacity, color, and position settings only after adding the Notices tab.** See [Notices and Theme tabs](APPEARANCE-TABS.md). Keep them only as a fallback when `notices.SettingsTab` is missing.
- **Do not pass a per-character table** to `saved`; `saved` must be account-wide so shared settings sync across addons.
- **Do not guess or invent a fallback sound** when the player chose silence; omit `sound` instead.

See [Decisions, Alerts & Tutorials](../skills/ltt-addon-quickstart/references/api/decisions-and-alerts.md#registernoticesid-options) for the full API reference.
