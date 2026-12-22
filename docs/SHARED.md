# Shared presentation · 1.0.10

Use the generated provider check at the point of use. Each example assumes a host-owned parent frame, translated strings and host callbacks. The [disposable review addon](../samples/SharedCheck.lua) has runnable examples. See [minor 11](ITEM-PARITY.md) for configurable tint depth and opt-in stationary Shift refresh.

```lua
local ui, reason = ns.LTTProvider(10, "NewForm", "NewSoundPicker")
if not ui then return nil, reason end
```

Check only the methods you need. For options on existing methods require minor 10 too. Older providers can retain existing Ace definitions, custom picker callbacks, single-text stacks and host layouts. Omit unsupported optional decorations and tooltip sections. Never open a second settings window in response to a page error. Keep existing localization, saved keys, default values, profile ownership, protected interactions and event policy. Refresh visible components after a profile change. No global registration is required at startup.

## #31 · Recover a settings page

Pass this option to `NewSettingsWindow`. KeepThat #83 still needs its numeric getter fixed. This replaces opening the old Ace dialog after a renderer fails.

```lua
host.recovery = {
    message = function(id, title) return L.loadFailed:format(title) end,
    retry = L.retry,
    report = function(id, phase, err) diagnostics(id, phase, err) end,
}
local settings, why = ui.NewSettingsWindow(host)
```

Custom render errors and exceptions escaping embedded Ace construction or layout stay in the original shell. Phases include open, select, refresh, resize, retry, recovery and shell. Ace can intercept its own errors before they reach this boundary. The report receives the original object. Keep it out of player copy. Retry and navigation run on current data. Refresh and resize never retry a failed renderer. If the localized recovery message itself fails, navigation and Close remain available. Without the option the old fallback contract applies. Shell construction failure returns nil and a reason. Report it and disable that entry until its dependencies are available.

Use `view.Guard(callback)` for pending replies. Register `view.OnLeave(cleanup, "preview")` before starting partial work. A stable key replaces an earlier registration on reflow. Cancel host timers and movement, clear focus and release host widgets there. LTT releases the Ace pane, drops pending refreshes and hides the reusable custom page. Cache custom controls on the page and refresh them from the current profile.

## #32 · Replace manual page offsets

Create the form once inside a custom page. Existing Ace pages can stay in place. Supply ordered headings, fields, action groups and independent widgets. A widget factory receives `(parent, reflow, nextField)` and returns one table `{frame = ..., Refresh = function(width, disabledReason) ... end}`. `NewForm` keeps only the first return value; `Refresh` returns the nonnegative measured height (returning `0` hides `frame`). The widget enforces its own disabled state. Use visible functions on the heading and rows of a conditional section. Hidden rows consume no spacing.

```lua
local function render(body, width, view)
    if not body.form then
        body.form = ui.NewForm(body, {
            {heading=L.price},
            {kind="money", arrows=true, title=L.minimum, get=price, set=savePrice},
            {kind="choice", title=L.rule, choices=rules, get=rule, set=saveRule},
            {visible=needsExplanation, create=explanation},
            {actions={{title=L.preview, run=preview, disabled=blockedReason}}},
        }, view.Refresh)
        body.form.frame:SetPoint("TOPLEFT")
    end
    return body.form.Refresh(width)
end
```

Call Refresh again after a conditional edit, translation change, profile switch or scale change. Pass scope getters for scoped drafts. Tab advances between visible edit fields. Width changes and validation remeasure existing rows. See the Forms tab for KeepThat Appearance and SellThat price examples.

## #33 · Native RGB picker

Use `pick=true` in NewFieldRow, NewControl or NewAppearanceEditor. Remove KeepThat’s extra Ace color dialog or SellThat’s direct frame setup. Leave an existing Ace or custom pick function in place for older embeds. Use `previewColor(rgb, done)` to paint transient RGB only. Clear the draft when done. The setter receives only an accepted change. Opacity stays separate.

For a custom swatch, `local opened, cancel = ui.PickColor(rgb, accept, previewColor)` returns false and a reason if unavailable or busy. Call cancel on hide, disable or scope change. LTT tracks its own session across hosts. Both client APIs signal OK by invoking the final swatch after Hide. A bare Hide cancels on the next tick. Existing custom callbacks can still return true for live writes and send the original color on rollback.

## #34 · Sound and channel

```lua
local sound = ui.NewSoundPicker(parent, {
    sounds=listCues, channels=routes, get=read, set=write, scope=profile,
    disabled=alertsDisabledReason, muted=channelMutedReason, play=playOnce,
    strings={sound=L.cue, channel=L.volumeChannel, play=L.play, missing=L.packMissing},
    reflow=refreshParent,
})
local height = sound.Refresh(width)
```

Use stable string IDs and titles, optional silent or disabledReason per cue. Supply an array or a function returning it. read and write use sound and channel keys. Substitute `channel="SFX"` for channels to fix the route. Only Play calls playOnce(id, channel). Return false and localized copy on failure. Refresh after pack or profile changes. The missing ID stays saved. sound.sound, sound.channel and sound.button expose NewControl focus helpers. NewNotificationPreview uses the same picker. The host owns audio and mute checks.

In minor 17, a silent cue disables Play and the channel selector while preserving the saved route. Pass a `reflow` callback when other controls follow the picker. LTT calls it after a user changes a selection or tries playback. A failure message survives reflow until the next attempt or a change in cue, route or scope. A regular `Refresh` never plays audio.

Use the picker alone for Sound. On a combined preview page, `NewNotificationPreview` hides Example for a single sample. With multiple samples pass the chosen sample to the same renderer as the live alert. Match the selected display style and keep auditions independent of history and cooldowns.

## #35 · Toast display and lifetime

```lua
local queue = ui.NewToastQueue(anchor, 320, 3, {
    duration=4, limit=2, glide=.2, fade=.4, scope=profile,
    appearance=style, notify=function(item, event) observe(item, event) end,
})
queue.Push({title=L.bar, subtitle=L.profession, icon=134459})
```

Duration, fade and entry glide use seconds. Limit counts waiting items. A full queue emits discard and returns false. Other events are queue, show, expire and cancel. Release host deduplication keys on terminal events. Refresh on appearance or scope changes. Cancel clears visible and waiting rows and detaches OnUpdate. Hiding the parent cancels too.

Return scale, color (background RGB), accent, titleFont, subtitleFont, titleColor, subtitleColor and normalized background, text and icon opacity from style. The existing text field wins over title. A preview sample can keep its selector title and use text as the display title. Use a separate NewToastStack for each preview and NewMove sample. Pass the same width, item and style to Render({item}, style.background, style.text, style.icon, style). Only the host saves an accepted anchor. Cancel movement on profile changes and reset just the position. See the Toasts tab for drag, commit and cancel.

## #36 · Independent decorations

```lua
local mark = ui.NewIconOverlay(bagButton.icon)
mark.Update({color={1,.8,0}, opacity=.15, border=true})
local warning = ui.NewIconOverlay(addonIcon)
warning.Update({color={1,0,0}, opacity=1, tint=false, corner=true,
    badge="!", description=L.warning})
```

Pass a button or its texture. Use BLEND, ADD or MOD. Read description for accessible host text. Call Clear before recycling, hiding an individual texture or emptying a slot. Hiding the drawing parent clears attached marks. Call Release when unbinding. Reattach after changing target. Each owner has separate pooled regions. For protected buttons defer attach and update until PLAYER_REGEN_ENABLED and recheck the current item first. No bag discovery or secure action changes are included.

## #37 · Item tooltip sections

```lua
local tips = ui.ItemTooltips
local remove = tips.Register("KeepThat", "craft", 10, function(id, shift, reply)
    if not tracked(id) then return end
    return {heading=L.craft, separator=true, icon=134459, rows={
        {label=L.owned, value=ownedText(id)},
        {label=L.remaining, value=remainingText(id), shift=true},
    }, status=reason(id)}
end)
local detach = tips.Attach(GameTooltip)
```

Attach each comparison tooltip separately. Call remove and detach on disable. One shared hook per target dispatches through the active table. Lowest priority number first, then owner and section ID. Re-registering a key supersedes the old provider. Return nil for no section. A deferred provider can call reply(section) once. Hiding, clearing, changing items and removal invalidate old responses.

The original Attach path prefers TooltipDataProcessor and falls back to OnTooltipSetItem. Unsupported attachment returns nil and a reason. Native lines are append-only. Shift changes, late data after other lines have been added and provider changes wait for the next native rebuild. Cache late data in the host. Never clear or reanchor the player's tooltip. For immediate preview updates use a separate NewTooltipSections(), populate it and call Render(preview, itemID, shift, redraw). The preview supplies AddLine and AddDoubleLine. Only a host-owned preview may clear its own content and call the draw function supplied to redraw.

## Native verification

Install the CI review addon on Classic Era and Forever with an Ace3 host enabled. Run /lttcheck with the matching 1.0.10 sample. Exercise all seven tabs, including keyboard Cancel, channel playback, queue expiry, movement and profile switching. /lttcheck9 keeps the earlier smoke suite. The synthetic overlays and tooltip preview do not verify real bag providers, third-party skins or comparison tooltip hooks. Verify those integrations separately in the consumer sessions. No addon settings or inventories are changed by the sample.
