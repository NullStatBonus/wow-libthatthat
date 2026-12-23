# Styling and keeping your addon's look

LibThatThat ships a dark charcoal and gold baseline on minor 19. Use the public options below to match your addon's visual identity without affecting other addons or Blizzard frames.

Never edit private child regions, internal textures, or pooled frames (such as `rows`, `buttons`, `edges`, or AceGUI pooled widgets). They are owned by LTT and can be recycled or replaced in future minors.

## What you can style today

| Element | Supported call today | Limit |
| --- | --- | --- |
| Panel fill | Pass `rgb = {r, g, b}` (`0..1`) to `NewPanel`, `NewWindow`, `NewSettingsWindow`, `NewCollectionBrowser` (`source.rgb`), `NewDrawer`, `NewCompanionWindow`, native `NewCopyWindow`, `NewMultiline`, `NewConfirmation(parent, {rgb = ...})`, or `NewActionMenu(parent, {rgb = ...})`; pass `popupRgb = {r, g, b}` to `NewWindow`, `NewSettingsWindow`, `NewControl`, or `NewFieldRow` (and form items) to color child menus and confirmations; pass `style.color` to `NewToastStack` / `NewToastQueue`. | Default is charcoal (`{0.055, 0.059, 0.067}`), or `{0.06, 0.08, 0.11}` on `NewCompanionWindow`. Surface `rgb` on drawers, companions, native copy windows, multiline boxes, menus, and confirmations, plus `popupRgb`, need minor 18 (`LTTProvider(18, ...)`). Setting only `rgb` on a window does not recolor its popups. Legacy (non-native) `NewCopyWindow` rejects `rgb`. |
| Edge | Call `surface.SetEdgeColor(r, g, b)` on `NewPanel`'s second return or `window.surface` (`NewWindow`, `NewSettingsWindow`); control edge alpha via `ApplySurface` or `SetOpacity(bg, text, icon, edge)`. | Fixed 1px solid lines (default gold `{0.53, 0.41, 0.24}`). No corner radius, texture border, or thickness option. `NewActionMenu`, `NewDrawer`, `NewConfirmation`, `NewCopyWindow`, and `NewMultiline` do not expose `SetEdgeColor`. |
| Dividers | `formLayout = {headings = "rule"}` on `NewSettingsWindow` / `NewForm` (`NewSectionHeading`), `rowSeparator = true` on `NewDataTable`, `item.separator = true` on `NewTracker`, and `surface.accent` on `NewWindow` / `NewSettingsWindow` via `ApplySurface`. | Divider colors are fixed. Calling `ApplySurface` on the whole `window.surface` with `background = 0` also hides the panel fill. Call `lib.ApplySurface({accent = window.surface.accent}, 0, 1, 1)` to hide only the divider and draw your own on the frame. |
| Text color | `titleColor` and `subtitleColor` (`{r, g, b}`) on `NewToastStack` / `NewToastQueue`. Inline WoW color escapes (`|cffRRGGBB...|r`) work inside strings your addon supplies. | No text-color option on windows, forms, controls, lists, tables, trackers, `NewMultiline`, or status banners. LTT-owned labels (such as `NewProfilesPage` and default money coin captions) and settings navigation text colors cannot be changed. Do not put color codes into copyable text. |
| Title font | `titleFont` and `subtitleFont` on `NewToastStack` / `NewToastQueue`. On `NewWindow` / `NewSettingsWindow`, pass `text = 0` to `ApplySurface(window.surface, 1, 0, 1, 1)` and place your own `FontString` on `window.frame`. | All other widgets hardcode Blizzard font objects (`GameFontNormal`, `GameFontNormalLarge`, `GameFontHighlight`, `GameFontHighlightSmall`, `ChatFontNormal`). Header geometry: `NewWindow` places the title at `x = 14, y = -14` (`GameFontNormal`), divider at `y = -40`, and body at `y = -50`. `NewSettingsWindow` places the icon at `x = 14, y = -12` (size `32`), title at `x = 56, y = -10`, scope subtitle at `x = 56, y = -33`, and divider at `y = -55`. Hiding the text role with `ApplySurface(window.surface, 1, 0, 1, 1)` hides the title, and on `NewSettingsWindow` it hides the scope subtitle too, so the host must show the profile scope itself if players need it. |
| Buttons | `buttonStyle = "steel"` (default), `"outline"`, or `"gold"` on `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewControl`, `NewFieldRow`, `NewCopyWindow`, or via `SetButtonStyle(root, style)`. Palettes (`0..1` RGB): `steel` has edge `{0.56, 0.61, 0.66}` grey, dark blue-grey fill, and ink `{1, 0.95, 0.86}`; `outline` has edge `{0.76, 0.60, 0.33}` bronze, near-black fill, and ink `{1, 0.92, 0.76}`; `gold` has edge `{0.93, 0.8, 0.53}`, gold fill, and dark ink `{0.16, 0.1, 0.025}`. On `NewControl` (`kind = "button"`), use `emphasis = "secondary"`, `"quiet"`, or `"plain"`, `accent = {r, g, b}`, `align`, `indicator`, and `SetOpacity(0, 1, 1, 0)`. | Only three built-in palettes; custom RGB button palettes fail with `"buttonStyle"`. `steel` is the only palette with no gold or bronze. Hover, pushed, disabled, and cyan focus-ring colors are fixed. |
| Footer actions | On `NewWindow` `actions`, set `primary = true` (at most one), `emphasis = "secondary"` (recessed), or `settings = true` (gear icon), plus `compactActions` and window `buttonStyle`. Footer actions of `NewWindow` (`options.actions`) are keyboard reachable through `FocusAction`. | An action with `primary = true` is always painted gold. No custom RGB color or font per footer button. Host-painted buttons in the body are not reachable through `FocusAction`. `NewCompanionWindow` actions (`NewActions`) follow `buttonStyle` only. |
| Close button | `closeStyle = "slate"` (default 24×24 dark box with `×`) or `"blizzard"` (`UIPanelCloseButton`) on `NewCloseButton`, `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewCopyWindow`, and `NewCollectionBrowser` inspector. | Only `"slate"` and `"blizzard"` exist; `"slate"` fill, bronze border, hover red, and glyph are fixed. |
| Selection stripe | `accent = {r, g, b}` per item or `style` on `NewToastStack` / `NewToastQueue`; `accent` on `NewItemCue` badge text. | The 3px gold selection stripe (`{0.95, 0.75, 0.35}`) on navigation, trackers, lists, tables, choice cards, menus, and companion tabs cannot change. `NewStatus` stripes use fixed severity colors. |
| Menus | `rgb = {r, g, b}` on `NewActionMenu(parent, options)` or inherited `popupRgb` from an enclosing owner (minor 18). `SetOpacity(bg, text, icon, edge)` on `NewActionMenu` and `NewControl` (`kind = "dropdown"` / `"multi"`, forwarded automatically to `menu`). Trigger supports `emphasis = "secondary"` or `"quiet"` (dropdown), `align`, and `indicator = false`. | Detached menu panel has no `SetEdgeColor`; border, row hover, and selection colors are fixed. `popupRgb` is read when the menu is created. On a `NewFieldRow` (`kind = "choice"`), `control` is a plain button without `SetOpacity` and only `menu` has `SetOpacity`; `NewControl` `{kind = "dropdown"}` has `SetOpacity`. |
| Tracker rows | `rowHeight` (≥16, default `46`), `fit = true`, `search = false`, `expandIcon = "box" \| "plain" \| "chevron" \| "folder"`, `secondary = {icon = "more" \| "chevron", ...}`, `outline` / `SetOutline(bool)`, `item.indent`, and `item.separator = true`. | Row fill, hover, gold selection stripe, and font (`GameFontHighlightSmall` in compact mode, `GameFontHighlight` otherwise) are fixed. `NewTracker` has no `SetOpacity` or `rgb`; mount it inside a tinted `NewPanel`. |
| Money captions | Localized labels via `strings = {gold, silver, copper, invalidGold, invalidCoins, reset}` on `kind = "money"`, plus `arrows = true` and `compact = true`. | Coin icons, default gold/silver/copper caption colors, box fill/focus border, and font (`GameFontHighlightSmall`) are fixed. Strings containing `|cAARRGGBB...|r` codes are the host's own text (unverified in game). |
| Confirmation | `rgb = {r, g, b}` on `NewConfirmation(parent, options)` or inherited `popupRgb` from an enclosing owner (minor 18), plus localized strings and `reasonFirst = true`. For custom edge color or title font while sharing the single-slot question lock, compose `NewWindow({decision = true, rgb = ...})` with `window.surface.SetEdgeColor(...)`. See [Themed confirmation](recipes.md#themed-confirmation). | `NewConfirmation` has no `buttonStyle`, `closeStyle`, or font option and does not expose `surface` (it inherits `buttonStyle` only from a parent styled with `SetButtonStyle`). |
| Copy window | `rgb = {r, g, b}` (minor 18), `buttonStyle`, `closeStyle`, `compactActions`, and `selectTitle` on `NewCopyWindow(nil, {native = true, ...})`. For custom edge color or title font, compose `NewWindow({rgb = ...})` with `NewMultiline(body, {mode = "history", ...})` and `SetOpacity(0, 1, 1, 0)`. See [Themed copy window](recipes.md#themed-copy-window). | Legacy (non-native) `NewCopyWindow` rejects `rgb` with `nil, "rgb"`. `NewCopyWindow` has no font option and does not expose `surface` or `frame`. `NewMultiline` text color cannot change, and color codes must not go into copyable text. |
| Opacity | 4-channel `(background, text, icon, edge)` in `0..1` via `ApplySurface` (`NewPanel`, `window.surface`) and `SetOpacity(...)` on `NewControl`, `NewActionMenu`, `NewSummaryCard`, `NewProgress`, `NewList`, and `NewMultiline` (history mode). `NewCompanionWindow` has `background` / `SetBackground(alpha)`; `NewCollectionBrowser` has `source.background`; `NewChart.Render` and `NewProgress.Render` take `opacity`. | Do not call `SetAlpha` on a parent to hide backdrops (it dims text and icons too). `NewTracker`, `NewDataTable`, `NewConfirmation`, `NewCopyWindow`, and `NewMultiline` (`mode = "paste"`) have no `SetOpacity`. |
| Scale | `style.scale` (>0) on `NewToastStack` / `NewToastQueue`; `scale` field on `NewAppearanceEditor` (default `75..125%`); `CapturePosition` and `FitPosition` account for `GetEffectiveScale()`. | Other controllers take no `scale` option. Call `SetScale` on your own root frame (or `panel` / `window.frame`) and clamp with `CapturePosition` / `FitPosition`. |

## What cannot change yet

Fonts outside toasts, text colors outside toasts and inline color escapes, settings navigation text colors, checkbox colors, custom RGB button palettes, the gold selection stripe, and money caption colors/icons cannot be configured through LTT options yet. Full theme support is planned in [issue #89](https://github.com/NullStatBonus/wow-libthatthat/issues/89).

## Black settings window, popups, and drawer (minor 18)

`popupRgb` and `rgb` on drawers, companion windows, native copy windows, multiline boxes, menus, and confirmations need minor 18 (`ns.LTTProvider(18, ...)`). Setting `popupRgb = {0, 0, 0}` on the settings window colors every menu and confirmation created inside it, including library-owned ones, while leaving other addons unchanged.

```lua
local lib, why = ns.LTTProvider(18, "NewSettingsWindow", "NewDrawer")
if not lib then return nil, why end

local settings, err = lib.NewSettingsWindow({
    native = true,
    app = name,
    title = L["Settings"],
    rgb = {0, 0, 0},
    popupRgb = {0, 0, 0},
    pages = pages,
})
if not settings then return nil, err end

local drawer, drawerErr = lib.NewDrawer(body, {
    back = L["Back"],
    rgb = {0, 0, 0},
    render = renderDetail,
})
if not drawer then return nil, drawerErr end
```

## Composition pattern

Use LTT for behavior (clicks, disabled state, focus, keyboard handling, scrolling, and the single-slot decision lock) inside a frame your addon paints:

1. **Tinted panel and custom title:** Build a container with `lib.NewPanel(parent, theme.panel)`, tint its border with `surface.SetEdgeColor(...)`, and create your own `FontString` with your addon's font. On a `NewWindow` or `NewSettingsWindow`, hide LTT's heading text with `lib.ApplySurface(window.surface, 1, 0, 1, 1)` and hide only the divider with `lib.ApplySurface({accent = window.surface.accent}, 0, 1, 1)` before placing your own title on `window.frame`. On `NewSettingsWindow`, hiding `text` hides the scope subtitle too, so render the profile scope yourself if players need it.
2. **Host-painted flat buttons:** Create a host `Frame` with your own background texture, mount `lib.NewControl(face, {kind = "button", ...})` inside it, call `control.SetOpacity(0, 1, 1, 0)` to turn off LTT's fill and edge while keeping the label and click/focus handling, and size `face` to `control.frame`. Footer actions of `NewWindow` (`options.actions`) are keyboard reachable through `FocusAction`, but host-painted buttons in the body are not. Calling `control.Focus()` gives such a button keyboard focus, but Tab does not move between separate controls; the addon handles that order. See [Themed panel](recipes.md#themed-panel) for a complete working example.
3. **Themed confirmations and copy windows:** When `NewConfirmation` or `NewCopyWindow` does not match your addon's palette, use [Themed confirmation](recipes.md#themed-confirmation) for a `NewWindow({decision = true, rgb = ...})` dialog or [Themed copy window](recipes.md#themed-copy-window) for a `NewWindow({rgb = ...})` with `NewMultiline(body, {mode = "history", ...})`.

See [Items, Surface, Color & Movement](api/items-surface-and-move.md) and [Windows & Navigation](api/windows-and-navigation.md) for exact signatures.
