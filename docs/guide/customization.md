# Customization Guide

LibThatThat gives you a cohesive dark-and-gold baseline out of the box—and lets you customize visual style, action hierarchy, per-channel transparency, icons, scale, and layout without reskinning Blizzard frames or affecting other addons.

---

## 1. Button styles (`buttonStyle`)

Choose a palette per window or per container without touching any other addon's LibStub instance. **Raised Steel (`"steel"`) is the default.**

| Value | Visual Treatment | Best For |
| --- | --- | --- |
| `"steel"` *(default)* | Cream label, raised slate face, bright upper edge | General addon windows, settings, reports |
| `"outline"` | Cream label, dark face, gold border | Minimalist or high-contrast dark surfaces |
| `"gold"` | Dark label, burnished gold face, pale rim | Emphasized gold-themed panels |

Pass `buttonStyle` on `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewControl`, `NewFieldRow`, or `NewCopyWindow`:

```lua
local style = "outline"
local report = assert(lib.NewWindow({
    title = L.Report,
    buttonStyle = style,
    render = renderReport,
    actions = {{title = L.Refresh, run = refreshReport}},
}))
```

To style controls inside your own custom frame, call `lib.SetButtonStyle(rootFrame, style)` before constructing children (never pass `UIParent` or a shared Blizzard frame). Pass `nil` to clear the override for future children.

---

## 2. Primary & secondary action hierarchy

Guide the player's eye without relying on button order or color alone:

- **One recommended next step (`primary = true`)**: On `NewWindow` footer actions, mark at most one reversible recommended action with `primary = true`. Leave destructive actions (`Clear`, `Reset`, purchases, confirmations) unaccented.
- **Recessed secondary actions (`emphasis = "secondary"`)**: Use on `NewControl` buttons, dropdowns, and multi-select triggers (`Filter`, `Pin`, `Cancel`) when a more important action sits nearby.
- **Alignment & indicators**: Set `align = "left" | "center" | "right"` and `indicator = false` (on dropdowns to hide the arrow and reclaim label width).

```lua
local filter = assert(lib.NewControl(parent, {
    kind = "dropdown",
    emphasis = "secondary",
    align = "right",
    indicator = true,
    title = L.Categories,
    choices = categories,
    get = currentCategory,
    set = chooseCategory,
    format = function(labels) return labels[1] or L.Categories end,
}))
```

See the [interactive style comparison](https://nullstatbonus.github.io/wow-libthatthat/foundation/style.html#check/compare) to compare Raised Steel, Recessed secondary actions, and focus rings across backgrounds.

---

## 3. Independent 4-channel opacity (including 0% HUDs)

Never call `frame:SetAlpha()` on a parent container—it dims text and icons together and makes 0% transparent HUDs impossible. LTT separates **fill**, **text**, **icon**, and optional **edge** (all normalized `0..1`):

### On LTT controllers (`since minor 17`)

```lua
-- Transparent backdrop, 85% text, full icons, 50% border rim
if control.SetOpacity then
    assert(control.SetOpacity(0, 0.85, 1, 0.5))
end
-- Release override
control.SetOpacity()
```

Supported on `NewControl`, `NewActionMenu`, `NewSummaryCard`, `NewProgress`, and `NewMultiline` (history mode).

### On custom frames & `NewPanel` (`ApplySurface`)

```lua
local ok, reason = lib.ApplySurface({
    fill = frame.fill,
    edge = frame.border,
    accent = frame.accent,
    text = frame.label,
    icon = frame.icon,
}, bgAlpha, textAlpha, iconAlpha, edgeAlpha)
```

At `0`, decoration (`fill`, `edge`, `accent`) hides completely while `text` and `icon` stay crisp and readable. Any role can also be a function `function(alpha, visibleDecoration)` for custom rendering.

---

## 4. Tracker disclosure icons & outlines

Customize `NewTracker` row chrome at construction or runtime:

- `expandIcon = "box"` *(default, boxed `+`/`-`)*, `"chevron"` *(rotating arrow)*, or `"folder"` *(closed/open gold folder)*.
- `secondary = {icon = "more" | "chevron", title = L.More}` — borderless side buttons by default; toggle borders with `outline = true` or `tracker.SetOutline(true/false)`.
- `rowHeight = 16` or `20` for compact HUDs (default `46` for rich rows with detail lines).
- `fit = true` to auto-size a HUD to its visible rows up to a maximum cap.

Compare all disclosure styles in the [tracker showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/tracker.html#ct/icons).

---

## 5. Customizing `NewAppearanceEditor`

`NewAppearanceEditor` gives players a turnkey color, opacity, scale, lock, and Move/Reset UI—and lets you turn off or reshape any field:

```lua
local editor = assert(lib.NewAppearanceEditor(parent, {
    get = readSetting,
    set = writeSetting,
    scope = currentProfile,
    fields = {
        color = false, -- omit color swatch (no picker required)
        icon = false,  -- omit icon opacity
        text = {min = 20, max = 100, disabled = hudDisabledReason},
        scale = {min = 50, max = 200, step = 5, unit = "%", exact = true},
    },
    move = false,          -- omit drag/move controls
    resetPosition = false, -- omit position reset
}))
```

---

## 6. Responsive layouts & custom widgets inside forms

- **Automatic narrow/wide adaptation**: `NewSettingsWindow` automatically switches its left sidebar rail to a compact dropdown picker below `580px` wide or `410px` tall. `NewFieldRow` stacks controls below labels below `400px`. `NewCollectionBrowser` switches from split-pane to Back-navigated views below `520px`.
- **Drop custom widgets into `NewForm`**: Mix standard fields with your own custom LTT compositions (charts, previews, legends) using `{visible = fn, create = factory}`:

```lua
local form = assert(lib.NewForm(body, {
    {heading = L.Thresholds},
    {kind = "money", arrows = true, title = L.MinProfit, get = getMin, set = setMin},
    {visible = showPreview, create = function(parent, reflow)
        local card = assert(lib.NewSummaryCard(parent, summaryOpts))
        return card.frame, function(width, disabledReason)
            return card.Render(width, amountText, detailText, sparkRows, 1)
        end
    end},
    {actions = {{title = L.TestAlert, run = runPreview}}},
}, view.Refresh))
```

- **Custom panel tint**: Pass `rgb = {r, g, b}` to `NewPanel` or `NewCollectionBrowser`, and `color = {r, g, b}` + `scale = 1.25` to `NewToastStack` / `NewToastQueue`.
- **Full localization**: Every visible string—titles, button labels, coin denominations, empty states, disabled reasons, and recovery messages—is supplied by your addon so translations of any length wrap cleanly without clipping.
