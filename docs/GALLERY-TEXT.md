# Inline history and editable paste

On minor 17, [SetOpacity](BUTTONS.md#independent-opacity) independently controls the history panel, border, progress track and text. Editing and paste still follow their original contract.

Use `lib.NewMultiline(parent, options)` on minor 15 or later. Feature-check the method when supporting older providers. Use `NewCopyWindow` for a separate, one-time export. The inline control never writes to chat or the clipboard.

## Fill a popup

Native `NewCopyWindow(nil, {native=true})` fills its text area automatically. A short report uses all the space above the hint and actions. A long report scrolls with the window.

For a custom popup, the fourth argument to `NewWindow`'s render callback is the usable height after the window title, status and actions. Subtract any preceding rows and gaps once. Pass the remainder to the final field. This example assumes the host has already created and anchored the two controls.

```lua
local function render(body, width, view, available)
    local used = selector.Refresh(width) + 12
    local remaining = math.max(0, available - used)
    return used + paste.Refresh(width, nil, remaining)
end
```

`field.Refresh(width, disabledReason, remaining)` accepts a finite, nonnegative height in UI units. Unbounded history treats it as a minimum. Bounded history uses its own scrollbar. Paste reserves room for feedback and measured buttons, with a minimum 48-pixel editor. The outer window can scroll when space is tight. Omitting the height restores the configured size. Larger drafts stay intact when the window changes size.

The initial private build of minor 17 ignores the third argument. Check the [exact build](ADOPTION.md#reviewed-pins-and-rollback) and [compare the five layouts](foundation/popup-fit.html).

## Live history

Create one control per body. Append to the host's filtered, sanitized history and call `window.Refresh()`. The default height follows wrapped text, so the window owns scrolling. Set `height` to at least 48 for a fixed viewport with its own scrollbar.

```lua
local history
local window = assert(lib.NewWindow({
    title = L["Fishing journal"],
    render = function(body, width, view)
        if not history then
            history = assert(lib.NewMultiline(body, {
                mode = "history",
                get = function() return journal.VisibleText() end,
                textAlpha = function() return journal.TextOpacity() end,
                nextField = function(step) journal.MoveFocus(step) end,
                escape = view.Close,
            }))
            history.frame:SetPoint("TOPLEFT")
        end
        return history.Refresh(width)
    end,
    actions = {{
        title = L["Select all"],
        run = function() history.SelectAll() end,
    }},
}))
window.Open()
```

`get()` returns a string, including `""` for no results. Refresh skips replacing identical text, preserving cursor and selection. Changed text may change selection. Existing scroll position is clamped to the available range. The host owns retention, filtering, formatting and redaction. Typing restores the current report.

## Editable paste

Use a custom row in `NewForm`. The host supplies localized messages, the byte limit and two separate callbacks. Validation returns `true, previewText` or `false, reason`. Both strings must contain visible text. Keep validation free of side effects. Summarize conflicts and quantities using safe display text. Keep authority to parse, authorize, resolve conflicts and write data in the addon.

```lua
local paste
local form = assert(lib.NewForm(body, {{
    create = function(parent)
        paste = assert(lib.NewMultiline(parent, {
            mode = "paste",
            maxBytes = 4096,
            limitReason = L["Manifest exceeds 4096 bytes."],
            invalidReason = L["Check the manifest and try again."],
            submitTitle = L["Import list"],
            cancelTitle = L["Cancel"],
            validate = function(raw)
                local plan, reason = manifest.Check(raw)
                if not plan then return false, reason end
                return true, manifest.Describe(plan)
            end,
            commit = function(raw)
                return manifest.TryImport(raw)
            end,
        }))
        return paste
    end,
}}))
form.frame:SetPoint("TOPLEFT")
local measuredHeight = form.Refresh(width)
```

The editable area defaults to 112 units. `height` adjusts that area only, with a minimum of 48. The preview scrolls independently within 48 units. Buttons wrap on narrow forms.

- `SetDraft(raw)` replaces text without submitting. `Draft()` reads the raw string. Embedded NUL bytes are rejected. Oversized drafts remain intact for correction and skip host validation. Limits count UTF-8 bytes.
- `Submit()` rechecks availability and validation. Only a visible, enabled, nonempty, valid draft reaches `commit(raw)`. A successful call clears the draft. Return `false` to reject the operation and retain the draft. Exceptions report `invalidReason` without exposing error text. The host must handle atomicity and return explicit `false` on failure.
- `Cancel()` and Escape clear the draft and invoke optional `cancel()`. Hiding the control discards a draft silently. Clear or hide before changing profile or destination. Refresh preserves unfinished input.

## Shared behavior

Anchor `view.frame` and call `view.Refresh(width[, disabledReason])` with width at least 120. It returns measured total height or `nil, reason`. Optional `disabled()` returns a reason or nil. Optional `textAlpha()` returns a value from 0 to 1. `Focus()` and `SelectAll()` return true on success. Tab and Shift-Tab release focus and call optional `nextField(step)` with 1 or -1. Escape releases focus and calls optional `escape()` after any cancellation.

CheckThat exercises both modes on Era and Forever. In game, verify native paste of multibyte text at and over the cap, scrolling while editing, selection across unchanged refresh, mouse-wheel routing, Shift-Tab and Escape on both clients.
