# Styling and keeping your addon's look

LibThatThat ships a dark charcoal and gold baseline on minor 20. Use styles or the per-widget options below to match your addon's visual identity without affecting other addons or Blizzard frames.

Never edit private child regions, internal textures, or pooled frames (such as `rows`, `buttons`, `edges`, or AceGUI pooled widgets). They are owned by LTT and can be recycled or replaced in future minors.

## Give your addon its own look

From minor 20, you can style your addon's colors, fonts, and textures with one table or a built-in theme id string (such as `style = "frostguard"`). Pass `style` to `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewActionMenu`, `NewConfirmation`, `NewLoading`, or native `NewCopyWindow`. AceGUI (non-native) `NewCopyWindow` ignores `style`; only the native copy window takes it. Pass `style` as the third argument to `NewPanel(parent, rgb, style)`. With a `style` and no `rgb`, `NewPanel` uses the style's surface color. For your own frame, call `lib.SetStyle(root, style)` before you create child controls. Call `lib.SetStyle(root, nil)` to clear it. `SetStyle` returns `true`, or `nil, "parent"` for a bad root (including `UIParent`). An invalid style or unknown theme id returns `nil, "style"` and creates no frame.

```lua
local lib, why = ns.LTTProvider(20, "NewWindow", "NewPanel", "SetStyle")
if not lib then return nil, why end

local myStyle = {
    surface = {0.03, 0.04, 0.07},
    edge = {0.3, 0.4, 0.6},
    heading = {0.8, 0.9, 1},
    command = {0.2, 0.35, 0.7},
    ["surface.panel.rule"] = {0.4, 0.6, 1},
    fonts = {title = "MyTitleFont"},
    media = {highlight = "Interface\\QuestFrame\\UI-QuestTitleHighlight"},
}

local win, err = lib.NewWindow({
    title = L["My Addon"],
    style = myStyle,
    render = renderBody,
})
if not win then return nil, err end

local panel, surface = lib.NewPanel(parent, nil, myStyle)
if not panel then return nil, surface end

local ok, styleErr = lib.SetStyle(rootFrame, myStyle)
if not ok then return nil, styleErr end
-- Create child LTT controls under rootFrame here.
lib.SetStyle(rootFrame, nil)
```

- **Table shape and alpha:** Keys are color groups or single role names from [design-contract.json](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.20/docs/design-contract.json). Color values are `{r, g, b}` or `{r, g, b, a}`, each from `0` to `1`. A fourth color value sets the opacity of fills and edges. LTT ignores it for keyboard focus. A button label is always opaque; LTT replaces a label color that has an opacity below 1.
- **Validation:** LTT returns `nil, "style"` when `style` is not a table or built-in theme id, when a color group has a bad color, or when `fonts` or `media` is not a table or gives a known group a bad value. A single role with a bad value, and every unknown name, is ignored.
- **Fonts and media:** `fonts` maps a font group (`title`, `heading`, `page-title`, `body`, `small`, `caption`, `placeholder`, `input`, `glyph`) or font role to a global font object name. A missing font object keeps the default font. `media` maps a media group (`highlight`, `thumb`, or `icon`) or a single media role to a texture path or file ID. The `icon` media group replaces every picture that LTT supplies (coin, settings icon, size grip, sort arrow, missing icon); a host icon still wins. Setting a single role (such as `"settings.media.coin"`) is usually the better choice.
- **Precedence:** Explicit host options (`rgb`, `popupRgb`, `titleColor`, `accent`, `buttonStyle`) win over a style. A single role wins over its group. No style means no visible change.
- **Copy and inheritance:** LTT copies the table, so later edits have no effect. The nearest styled parent wins as a whole; styles do not merge. Dropdowns, menus, and confirmations opened from a styled window follow it. A menu or confirmation created on `UIParent` needs its own `style` option, and a native copy window does not follow a window by itself; pass `style` to it.
- **Buttons and focus:** The `command` group sets the face, edge, and label color of all button styles together. LTT checks the label against both ends of the button gradient. When no label reads on both, it draws one flat color. A dropdown arrow that would vanish on the command color gets the label color. LTT replaces a focus color that is hard to see on the surface color, and replaces an outline that is hard to see next to the focus line. Disabled buttons keep their default look unless a style names a `command.disabled` role.
- **Group fill blending:** LTT blends `command` and `selection` group fills toward the surface color when text sits on them, so text stays readable. LTT uses a single role color exactly as given.
- **Light looks:** Dark text loses the game's black text shadow automatically. LTT draws its own input box when a style names `control`, `edge`, or an `input.box` role; otherwise input boxes and Blizzard scroll frames keep their dark look.
- **Check boxes and switches:** For check boxes (including multiselect settings), LTT draws its own box in the style's colors when a style names `control`, `edge`, `selection`, or a `checkbox` role; without one, check boxes keep Blizzard's art. Check boxes on Ace pages always keep Ace's art. On `NewFieldRow`, `NewForm` items, and `NewControl` with `kind = "check"`, set `look = "switch"` (default `"box"`) to draw a 40×20 sliding switch whose knob side shows the state.
- **Role-only and unstyled items:** Currency colors, chart series, tooltips, folder art, and the focus outline follow only their own roles, never a group. The save icon follows `success`, the cancel icon follows `error`, and the open state follows `selection`. Blizzard templates (native look) and the chat header color are not styled. `FormatChatLine` keeps its `color` option.
- **Timing and limits:** Colors on windows made with `themes.Style()` change live when the player picks a theme. Fonts and textures (`fonts`, `media`) of a theme change for controls made later, or after a reload. Explicit `rgb` and `popupRgb` of the addon stay. Colors the addon paints itself need the `applied` callback on `NewThemes`. Embedded copies from minor 20 share `lib.styles`; older copies ignore it and keep the default look.

## Let players pick a theme

Use `lib.NewThemes(options)` to offer the five built-in themes and any themes your addon brings. Choosing a theme changes every window made with `themes.Style()` at once, without `/reload`. Themes change colors; sizes stay the same. Themes from your addon stay in your addon and never show in another addon.

```lua
local lib, why = ns.LTTProvider(20, "NewThemes", "NewFormPage", "NewSettingsWindow")
if not lib then return nil, why end

MyAddonDB = MyAddonDB or {}

local themes, themeErr = lib.NewThemes({
    get = function() return MyAddonDB.theme end,
    set = function(id)
        MyAddonDB.theme = id
        return true
    end,
    themes = {
        {
            id = "my-slate",
            title = L["My Slate"],
            style = {
                surface = {0.06, 0.08, 0.11},
                edge = {0.35, 0.45, 0.60},
                heading = {0.85, 0.92, 1},
                command = {0.22, 0.38, 0.65},
            },
        },
    },
})
if not themes then return nil, themeErr end

local page = assert(lib.NewFormPage({
    id = "home",
    title = L["Appearance"],
    items = {
        themes.Field(),
    },
}))

local win, err = lib.NewSettingsWindow({
    native = true,
    app = addonName,
    title = L["My Addon"],
    style = themes.Style(),
    pages = {page},
})
if not win then return nil, err end
```

- **Applies at once:** Choosing a theme updates every window made with `themes.Style()` without `/reload`. Open windows lock for about half a second with an `"Applying theme"` popup (`strings.applying`), then unlock. Popups opened from those windows follow. The default help text on `Field()` is `"Changes the colors of this addon."`.
- **Pass `Style()` unchanged:** `themes.Style()` always returns a table (empty for LTT Classic). Pass it unchanged as `style`, or to `SetStyle`, so the window follows later choices. A copy, or a style with changes added, does not follow. Call `Style()` again for each window or pass the same table.
- **Profile changes (`Refresh`):** Call `themes.Refresh()` after the addon changes the saved choice itself, for example on a profile change. It returns `true` and does nothing when the saved theme already shows.
- **Host-painted colors (`applied`):** Pass optional `applied = function(style)` to `NewThemes` to recolor anything your addon draws itself after the windows change.
- **Do not mix with `rgb`:** Explicit `rgb`, `popupRgb`, `titleColor`, `accent`, and `buttonStyle` still win over a theme and stay when the theme changes. An addon that offers themes must not also set `rgb` on the same window.
- **Limits:** Colors change live. Fonts and textures (`fonts`, `media`) of a theme change for controls made later, or after a reload.
- **Unknown saved ids:** If a saved id is not in the list, LTT uses LTT Classic and leaves the saved id in place, so a theme that comes back works again.
- **Built-in themes and credits:** You can also pass a built-in id directly as `style` (for example, `style = "frostguard"`). Built-in ids are permanent from 1.0.20. All five palettes are MIT licensed:
  - `"hearthforge"` — Hearthforge ([Gruvbox](https://github.com/morhetz/gruvbox) Dark, MIT)
  - `"frostguard"` — Frostguard ([Nord](https://www.nordtheme.com), MIT)
  - `"wildgrove"` — Wildgrove ([Everforest](https://github.com/sainnhe/everforest) Dark, MIT)
  - `"arcane-spire"` — Arcane Spire ([Catppuccin](https://github.com/catppuccin/palette) Mocha, MIT)
  - `"tidecaller"` — Tidecaller ([Solarized](https://github.com/altercation/solarized) Dark, MIT)

## What you can style today

Without a style, per-widget options have the limits below.

| Element | Supported call today | Limit |
| --- | --- | --- |
| Panel fill | Pass `rgb = {r, g, b}` (`0..1`) to `NewPanel`, `NewWindow`, `NewSettingsWindow`, `NewCollectionBrowser` (`source.rgb`), `NewDrawer`, `NewCompanionWindow`, native `NewCopyWindow`, `NewMultiline`, `NewConfirmation(parent, {rgb = ...})`, or `NewActionMenu(parent, {rgb = ...})`; pass `popupRgb = {r, g, b}` to `NewWindow`, `NewSettingsWindow`, `NewControl`, or `NewFieldRow` (and form items) to color child menus and confirmations; pass `style.color` to `NewToastStack` / `NewToastQueue`. | Default is charcoal (`{0.055, 0.059, 0.067}`), or `{0.06, 0.08, 0.11}` on `NewCompanionWindow`. Surface `rgb` on drawers, companions, native copy windows, multiline boxes, menus, and confirmations, plus `popupRgb`, need minor 18 (`LTTProvider(18, ...)`). Setting only `rgb` on a window does not recolor its popups. Legacy (non-native) `NewCopyWindow` rejects `rgb`. |
| Edge | Call `surface.SetEdgeColor(r, g, b)` on `NewPanel`'s second return or `window.surface` (`NewWindow`, `NewSettingsWindow`); control edge alpha via `ApplySurface` or `SetOpacity(bg, text, icon, edge)`. | Fixed 1px solid lines (default gold `{0.53, 0.41, 0.24}`). No corner radius, texture border, or thickness option. `NewActionMenu`, `NewDrawer`, `NewConfirmation`, `NewCopyWindow`, and `NewMultiline` do not expose `SetEdgeColor`. |
| Dividers | `formLayout = {headings = "rule"}` on `NewSettingsWindow` / `NewForm` (`NewSectionHeading`), `rowSeparator = true` on `NewDataTable`, `item.separator = true` on `NewTracker`, and `surface.accent` on `NewWindow` / `NewSettingsWindow` via `ApplySurface`. | Calling `ApplySurface` on the whole `window.surface` with `background = 0` also hides the panel fill. Call `lib.ApplySurface({accent = window.surface.accent}, 0, 1, 1)` to hide only the divider and draw your own on the frame. |
| Text color | `titleColor` and `subtitleColor` (`{r, g, b}`) on `NewToastStack` / `NewToastQueue`. Inline WoW color escapes (`|cffRRGGBB...|r`) work inside strings your addon supplies. | No per-widget text-color option on windows, forms, controls, lists, tables, trackers, `NewMultiline`, or status banners. Do not put color codes into copyable text. |
| Title font | `titleFont` and `subtitleFont` on `NewToastStack` / `NewToastQueue`. On `NewWindow` / `NewSettingsWindow`, pass `text = 0` to `ApplySurface(window.surface, 1, 0, 1, 1)` and place your own `FontString` on `window.frame`. | Header geometry: `NewWindow` places the title at `x = 14, y = -14` (`GameFontNormal`), divider at `y = -40`, and body at `y = -50`. `NewSettingsWindow` places the icon at `x = 14, y = -12` (size `32`), title at `x = 56, y = -10`, scope subtitle at `x = 56, y = -33`, and divider at `y = -55`. Hiding the text role with `ApplySurface(window.surface, 1, 0, 1, 1)` hides the title, and on `NewSettingsWindow` it hides the scope subtitle too, so the host must show the profile scope itself if players need it. |
| Buttons | `buttonStyle = "steel"` (default), `"outline"`, or `"gold"` on `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewControl`, `NewFieldRow`, `NewCopyWindow`, or via `SetButtonStyle(root, style)`. Palettes (`0..1` RGB): `steel` has edge `{0.56, 0.61, 0.66}` grey, dark blue-grey fill, and ink `{1, 0.95, 0.86}`; `outline` has edge `{0.76, 0.60, 0.33}` bronze, near-black fill, and ink `{1, 0.92, 0.76}`; `gold` has edge `{0.93, 0.8, 0.53}`, gold fill, and dark ink `{0.16, 0.1, 0.025}`. On `NewControl` (`kind = "button"`), use `emphasis = "secondary"`, `"quiet"`, or `"plain"`, `accent = {r, g, b}`, `align`, `indicator`, and `SetOpacity(0, 1, 1, 0)`. | Only three built-in palettes; custom RGB button palettes fail with `"buttonStyle"`. `steel` is the only palette with no gold or bronze. |
| Footer actions | On `NewWindow` `actions`, set `primary = true` (at most one), `emphasis = "secondary"` (recessed), or `settings = true` (gear icon), plus `compactActions` and window `buttonStyle`. Footer actions of `NewWindow` (`options.actions`) are keyboard reachable through `FocusAction`. | No custom RGB color or font per footer button. Host-painted buttons in the body are not reachable through `FocusAction`. `NewCompanionWindow` actions (`NewActions`) follow `buttonStyle` only. |
| Close button | `closeStyle = "slate"` (default 24×24 dark box with `×`) or `"blizzard"` (`UIPanelCloseButton`) on `NewCloseButton`, `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewCopyWindow`, and `NewCollectionBrowser` inspector. | Only `"slate"` and `"blizzard"` exist. |
| Selection stripe | `accent = {r, g, b}` per item or `style` on `NewToastStack` / `NewToastQueue`; `accent` on `NewItemCue` badge text. | No per-widget color option for selection or status stripes. |
| Menus | `rgb = {r, g, b}` on `NewActionMenu(parent, options)` or inherited `popupRgb` from an enclosing owner (minor 18). `SetOpacity(bg, text, icon, edge)` on `NewActionMenu` and `NewControl` (`kind = "dropdown"` / `"multi"`, forwarded automatically to `menu`). Trigger supports `emphasis = "secondary"` or `"quiet"` (dropdown), `align`, and `indicator = false`. | Detached menu panel has no `SetEdgeColor`. `popupRgb` is read when the menu is created. On a `NewFieldRow` (`kind = "choice"`), `control` is a plain button without `SetOpacity` and only `menu` has `SetOpacity`; `NewControl` `{kind = "dropdown"}` has `SetOpacity`. |
| Tracker rows | `rowHeight` (≥16, default `46`), `fit = true`, `search = false`, `expandIcon = "box" \| "plain" \| "chevron" \| "folder"`, `secondary = {icon = "more" \| "chevron", ...}`, `outline` / `SetOutline(bool)`, `item.indent`, and `item.separator = true`. | `NewTracker` has no `SetOpacity` or `rgb`; mount it inside a tinted `NewPanel`. |
| Money captions | Localized labels via `strings = {gold, silver, copper, invalidGold, invalidCoins, reset}` on `kind = "money"`, plus `arrows = true` and `compact = true`. | Coin icons do not change. Strings containing `|cAARRGGBB...|r` codes are the host's own text (unverified in game). |
| Confirmation | `rgb = {r, g, b}` on `NewConfirmation(parent, options)` or inherited `popupRgb` from an enclosing owner (minor 18), plus localized strings and `reasonFirst = true`. For custom edge color or title font while sharing the single-slot question lock, compose `NewWindow({decision = true, rgb = ...})` with `window.surface.SetEdgeColor(...)`. See [Themed confirmation](recipes.md#themed-confirmation). | `NewConfirmation` has no `buttonStyle`, `closeStyle`, or font option and does not expose `surface` (it inherits `buttonStyle` only from a parent styled with `SetButtonStyle`). |
| Copy window | `rgb = {r, g, b}` (minor 18), `buttonStyle`, `closeStyle`, `compactActions`, and `selectTitle` on `NewCopyWindow(nil, {native = true, ...})`. For custom edge color or title font, compose `NewWindow({rgb = ...})` with `NewMultiline(body, {mode = "history", ...})` and `SetOpacity(0, 1, 1, 0)`. See [Themed copy window](recipes.md#themed-copy-window). | Legacy (non-native) `NewCopyWindow` rejects `rgb` with `nil, "rgb"` and ignores `style`. `NewCopyWindow` has no font option and does not expose `surface` or `frame`. Do not put color codes into copyable text. |
| Opacity | 4-channel `(background, text, icon, edge)` in `0..1` via `ApplySurface` (`NewPanel`, `window.surface`) and `SetOpacity(...)` on `NewControl`, `NewActionMenu`, `NewSummaryCard`, `NewProgress`, `NewList`, and `NewMultiline` (history mode). `NewCompanionWindow` has `background` / `SetBackground(alpha)`; `NewCollectionBrowser` has `source.background`; `NewChart.Render` and `NewProgress.Render` take `opacity`. | Do not call `SetAlpha` on a parent to hide backdrops (it dims text and icons too). `NewTracker`, `NewDataTable`, `NewConfirmation`, `NewCopyWindow`, and `NewMultiline` (`mode = "paste"`) have no `SetOpacity`. |
| Scale | `style.scale` (>0) on `NewToastStack` / `NewToastQueue`; `scale` field on `NewAppearanceEditor` (default `75..125%`); `CapturePosition` and `FitPosition` account for `GetEffectiveScale()`. | Other controllers take no `scale` option. Call `SetScale` on your own root frame (or `panel` / `window.frame`) and clamp with `CapturePosition` / `FitPosition`. |

## What cannot change yet

Blizzard templates (native look) and the chat header color are not styled by a style table. Theme fonts and textures (`fonts`, `media`) change only for controls made later, or after a reload; colors change live.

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
