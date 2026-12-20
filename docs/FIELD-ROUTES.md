# Submit a field from Enter or a button

In minor 17, give an editable `NewForm` or `NewFormPage` item a unique, nonblank `fieldKey`. Resolve the field at the time of the action. Headings, localization and row order can change freely.

```lua
local form
local function find()
    local field = form.Field("supplies")
    if field and field.Commit() then field.Blur() end
end
form = assert(LTT.NewForm(parent, {
    {fieldKey="supplies", kind="text", title=L["Item name or link"],
     scope=currentCharacter, get=function() return "" end,
     set=function(query) findVendors(query) end},
    {actions={{title=L["Find"], run=find}}},
}))
form.Refresh(width)
```

Enter and Find use the same validation and setter. A clean draft returns `false, "clean"`. Save can close a note after Tab without writing twice. An accepted draft returns true and refreshes from the getter. The empty getter clears Find after a lookup. Use the saved value for a persistent setting. Re-entering that value skips the write. Return `false, localizedReason` from `validate(value)` or `set(value)` to keep an invalid text draft editable with feedback.

## Route a Shift-click

The addon installs its native hook once, handles client differences and validates item links. For the active settings window, the hook can call this function synchronously.

```lua
local function insertItem(link)
    if not isItemLink(link) then return false end
    local form = window.form
    local field = form and form.Field("item")
    return field and field.InsertLink(link) or false
end
```

`InsertLink` replaces the entire **focused** single-line text draft. It rejects blank, non-string and control-character input. It never focuses, parses an item or submits the draft. Keep item validation on commit too, since typing can bypass the hook. LTT installs no chat hooks and leaves Blizzard chat alone.

## Focus and owner changes

- `form.Field(key)` returns the visible editable field or nil. Use the same methods directly on an editable `NewFieldRow` or `NewControl`. Only text entries expose `InsertLink`.
- `Focus()` is deliberate. `Blur()` releases only this field's focus, preserving the draft. Call `CancelSearch()` separately to cancel a pending delayed search.
- Escape restores the saved value and releases focus before optional `escape()`. Tab commits a changed draft before advancing. A rejected draft stays put. The host owns secure actions and verdict shortcuts.
- Return a stable owner token from `scope()`. Change it on profile, character or run replacement and refresh the form. An old draft loses focus and cannot write to the new owner. Resolve the field again after rebinding. Guard deferred work with `window.Guard` and the captured owner token.
- Settings pages release automatically. For a reusable standalone form call `form.Release()` on departure, then `form.Refresh(width)` before reuse. Release drops pending drafts and focus without invoking setters.

For Don't Do That's preview, the host tracks its live notice. Skip the preview while that token is active. A field callback never checks a queue row or replaces the live notice. Confirm native Shift-click, chat focus and protected actions in both game clients.
