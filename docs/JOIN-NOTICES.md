# Joining Shared Notices

Shared notices put alerts from every joined addon into one fair stack so addons do not overlap on screen. Every notice uses the same 280 by 56 layout, shared scale, and shared opacity (an addon in its own group can have its own), while each addon keeps control of its own triggers, text, and sound choices. See [Notices and Theme tabs](APPEARANCE-TABS.md) to add the standard Theme and Notices tabs to your Appearance page. Notices are for the player; to pass events, values, or questions between addons without showing anything on screen, see [Messages Between Addons](MESSAGES.md).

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

Call `lib.RegisterNotices` once after your SavedVariables load. Pass a stable `id` (normally your addon folder name; `"LibThatThat"` is reserved for `RegisterNotices`, `ObserveNotices`, and `NoticeSettings`), a display `title`, an **account-wide** `saved` table (LTT writes only under `saved.notices`), a default `category`, and the active `scope` (such as your current profile name).

Standard categories: `"combat"`, `"group"`, `"loot"`, `"money"`, `"quests"`, `"world"`, `"skills"`, `"supplies"`, `"addons"`, `"other"`.

```lua
if LTT.RegisterNotices then
    notices = LTT.RegisterNotices("MyAddon", {
        title = "My Addon",
        icon = "Interface\\AddOns\\MyAddon\\Media\\icon",
        saved = MyAddonDB, -- account-wide SavedVariables table
        category = "loot",
        scope = db:GetCurrentProfile(),
    })
end
```

Every addon must pass its icon as `icon` to `RegisterNotices`. Register with the same icon as the settings window. Send `image` only for a picture of the item or place. Without `image`, the notice shows the icon of the `origin` addon when it is registered, else the icon of the source.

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

`Send` returns `true, "muted"` when a notice is muted. That is not a failure, so do not show your own toast instead; only `"disabled"` and `"full"` return `false`. Since minor 22, `Send` returns `true, nil, id, count` (or `true, "muted", id, 1` when muted).

### Outside text (`PlainText`)

`Send` displays `title` and `detail` as given, so color codes and item links in your addon's own text still work. Because the game reads `|` as the start of a code, pass any text from outside the addon — player names, chat, messages from other addons, or player input — through `LTT.PlainText` (since minor 22) before putting it into `title` or `detail`:

```lua
local safeName = LTT.PlainText and LTT.PlainText(senderName)
if safeName then
    notices.Send({
        type = "whisper_alert",
        title = "|cffffd100" .. safeName .. "|r",
        detail = itemLink, -- addon color codes and trusted game links stay untouched
    })
end
```

`PlainText` doubles every `|` and returns `nil, "protected"` for secret values or `nil, "text"` for non-strings. Wrap only the outside text, never a trusted game item link.

### Temporary, private, and observed notices

For demos, samples, and tests, set `temporary = true` on `Send` (or on `RegisterNotices` options for a whole source). The notice still shows and plays its sound, and addons that keep a history leave it out. A temporary source never has its own place. Its notices use their category display or the shared stack. Temporary notices show above open windows; real notices stay below them. For sensitive notices that listeners must not save, repeat, or send anywhere, set `private = true` on `Send` (or on `RegisterNotices`); it still shows and plays its sound, and LTT leaves it out of **Recent notices** (LTT cannot enforce this on other addons). Both private and temporary notices still reach listeners (`notify` and `ObserveNotices`), so listeners must check and respect those fields.

When observing notices with `ObserveNotices`, stored session events arrive on the next update, not inside the `ObserveNotices` call. Since minor 22, each record carries `at` (`time()` of the first send), `lastAt` (`time()` of the last send), and `gameTime` (`GetTime()` of the last send); `lastAt` and `gameTime` can be `nil` for a notice sent by an older copy. Compare `record.id` and `record.count` with the third and fourth results of `Send` to match every event to one send. A notice `id` and its `sequence` count only for this session; do not save them as a lasting identity. Limits such as 20 open notices per addon and 100 stored events can grow later.

**Timing alone does not prove that a notice is private.** A notice sent at the same time as player chat is not private for that reason alone. Always set `private = true` on sensitive notices and check `record.private` in listeners.

```lua
notices.Send({ type = "sample", title = "Sample notice", temporary = true })
```

## 4. Cancel, change scope, and toggle on or off

- `notices.Cancel(key)` cancels one keyed notice; `notices.Cancel()` cancels all notices for your addon.
- `notices.SetScope(profileName)` cancels active notices and loads settings for the new profile scope. Call it whenever the player switches profiles.
- `notices.CopyScope(from)` copies the notice settings of another scope to the active one (without settings there, the active scope starts new).
- `notices.ForgetScope(scope)` removes the settings of `scope`, or the active scope when omitted.
- `notices.SetEnabled(enabled)` turns your addon's notices on or off (turning them off cancels active notices).

## 5. Migrate old positions and looks on first login

Call `notices.Migrate(old)` once per profile scope on first login and after `SetScope`. Read your **raw** saved table before defaults apply:

- Pass `nil` only if the player never moved, locked, or changed any look value of the old toast (so it joins the shared stack).
- When the player changed **any** look value, pass the **whole** old look: every old value, including values still at the old default (for example `opacity = 1`). Any value left out comes from the look of all notices (background `1`, text and icons `1`, scale `1`), so the notice would change. Pass the old place with it too, else LTT picks a free place.
- Fields: `{point, x, y}` (all three or none, captured with `LTT.CapturePosition(frame, UIParent, "TOP")`), `locked` (needs no place), `scale` (`0.25` to `2.5`), `opacity`, `textOpacity`, `iconOpacity` (`0` to `1`), `color` (`{r, g, b}`), `rows` (`1` to `20`), and `grow` (`"up"` or `"down"`). Convert percentages first. Pass `rows` only when the old toast showed another number than 3; an addon's own group shows 3 until it gets its own `rows` and never follows the shared stack's `rows`.

An old place or look from `Migrate` no longer gives the addon its own group. The addon joins the shared stack once. The old place and look wait, and return when the player turns on **Show in its own group**. A choice the player already made stays. `Migrate` returns `false, "migrated"` when nothing is left to move. Never delete the old saved values. A locked place cannot be moved until the player turns off **Lock position** in the **Shared notices** window.

```lua
local function MigrateScope(rawProfile)
    if not notices then return end
    if not rawProfile then
        notices.Migrate(nil)
        return
    end
    local changed = (rawProfile.toastScale ~= nil and rawProfile.toastScale ~= 100)
        or (rawProfile.toastAlpha ~= nil and rawProfile.toastAlpha ~= 100)
        or (rawProfile.toastTextAlpha ~= nil and rawProfile.toastTextAlpha ~= 100)
    local old = {}
    local oldPos = rawProfile.toastPosition
    if oldPos or changed then
        local pos = oldPos or {point = "TOP", x = 0, y = -180} -- addon's old default place
        local f = CreateFrame("Frame", nil, UIParent)
        f:SetSize(280, 56)
        f:SetPoint(pos.point, UIParent, pos.point, pos.x, pos.y)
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
    if changed then
        old.scale = (rawProfile.toastScale or 100) / 100
        old.opacity = (rawProfile.toastAlpha or 100) / 100
        old.textOpacity = (rawProfile.toastTextAlpha or 100) / 100
    end
    if next(old) == nil then
        notices.Migrate(nil)
    else
        notices.Migrate(old)
    end
end
```

### Profile changes with AceDB

Keep notice settings in step with AceDB profile callbacks. If you also use `NewThemes`, the theme look is in the profile table, so it follows by itself:

```lua
-- OnProfileChanged
notices.SetScope(db:GetCurrentProfile())
MigrateScope(rawProfile)
themes.Refresh() -- if using NewThemes

-- OnProfileCopied(db, from)
notices.CopyScope(from)
MigrateScope(rawProfile)

-- OnProfileReset
notices.ForgetScope()
notices.Migrate(nil)

-- OnProfileDeleted(db, name)
notices.ForgetScope(name)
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
