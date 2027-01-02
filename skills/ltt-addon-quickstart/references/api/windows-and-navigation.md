# API Reference: Windows & Navigation

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string. Resolve exports at use time with `ns.LTTProvider(minMinor, ...)`.

---

## `NewSettingsWindow(host)`
*Since minor 5 · `native = true` since minor 17 · `recovery` / `OnLeave` / `Guard` since minor 10 · `NewSearch` / `Reveal` / `Back` since minor 15 · `popupRgb` since minor 18 · `style` since minor 20*

Creates the main settings window with a left navigation rail (switching to a dropdown below `580x410`), header actions, page body, and Escape dismissal.

- **Options (`host`)** (unknown keys are ignored; errors inside `buildWindow` are caught and returned as `nil, reason`):
  - `app` (`string`, required): Addon app name. Required for AceConfig lookup when `native` is falsy.
  - `title` (`string`, required): Window title text.
  - `pages` (`table[]`, required): Dense array of page descriptors with unique `id` and nonempty `title`. Optional page fields: `group` (`string`), `help` (`string`), `sub` (`boolean`, indents nav entry between first page and Addon section), `render(body, width, view, availableHeight)` (`function`, returns nonnegative height), `path` (`string[]`, AceConfig group path), `legacy` (`boolean`, delegates via `fallback`), `cards` (`{id, title, description}[]`, replaces Ace toggle rows with choice cards), `targets` (`{id, title, aliases?, resolve?, path?, disabled?, expand?}[]`, searchable reveal targets).
  - `native` (`boolean`, default `false`): When `true`, renders pages directly without AceGUI, AceConfig, or AceDBOptions; every page must provide `render` and omit `legacy`.
  - `pageOrder` (`"given"` | `nil`, default `nil`): Omit to order `home` first, feature pages next, then `advanced`, `profiles`, `about` under the Addon section (`home` required). Pass `"given"` to keep input order without requiring `home`.
  - `addonTitle` (`string`, default from `profiles`/`about`/`advanced` `.group` or `"Addon"`): Section heading for the Addon group.
  - `personalProfiles` (`boolean`, default `nil`): When `true`, `NewProfilesPage` shows friendlier personal profile display names.
  - `buttonStyle` (`"steel"` | `"outline"` | `"gold"`, default `"steel"`): Button palette inherited by child LTT controls.
  - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): Close button style (`24x24` `×`, `UIPanelCloseButton`, or the shared close glyph). `"glyph"` puts the close button `4` units from the top and right edge. The older styles stay at `11`. With `"glyph"`, LTT also draws glyphs in place of `×`, `<`, `>`, `+`, and `−` on its own buttons inside.
  - `formLayout` (`table`, default `{}`): Optional `{headings = "rule", actions = "flow", maxWidth = number >= 120}` inherited by `NewFormPage`, `NewProfilesPage`, and nested `NewForm` instances.
  - `recovery` (`table`, default `nil`; native mode enables default recovery `{}`): Optional `{retry = string, message = function(id, title, reason), report = function(id, phase, reason)}` for inline page-failure recovery.
  - `fallback` (`function(id, reason)`, default `nil`): Called for non-native legacy/failed pages (never called for Profiles routes).
  - `parent` (`frame`, default `UIParent`): Parent frame.
  - `width` (`number`, default `940`): Initial width, clamped to `[340, screenWidth - 32]`.
  - `height` (`number`, default `620`): Initial height, clamped to `[270, screenHeight - 32]`.
  - `rgb` (`{r, g, b}`, default `{0.055, 0.059, 0.067}`): Panel backdrop color (`0..1`). Setting only `rgb` does not recolor popups. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
  - `popupRgb` (`{r, g, b}`, default `nil`, since minor 18): Backdrop color (`0..1`) for `NewActionMenu` and `NewConfirmation` popups created inside this window, including library-owned ones. The nearest owner setting `popupRgb` wins; an explicit `rgb` on the popup wins over `popupRgb`. Read when the popup is created. An invalid `popupRgb` returns `nil, "popupRgb"` and creates no frame.
  - `style` (`table` | `string`, default `nil`, since minor 20): Style table of color groups, role names, `fonts`, and `media`, or a built-in theme id (such as `"frostguard"`), for this window and its popups. Explicit host options win over a style. An invalid `style` returns `nil, "style"` and creates no frame.
  - `icon` (`string` | `number`, default coin icon): Header emblem texture.
  - `scope` (`function()`, default `nil`): Returns live header subtitle text.
  - `undo`, `guide` (`table`, default `nil`): Optional header action buttons `{title, run, enabled?}`.
- **Returns & controller**: Returns `view` with fields `frame`, `surface` (`fill`, `edge`, `SetEdgeColor`, `icon`, `accent`, `text`), `id`, `close`, `pageOrder`, `firstPage`, `personalProfiles`, `formLayout`, and dynamic fields `picker`, `pane`, `status`, `highlight`, `collection`, `profiles`, `form`, `tabs`.
  - Methods: `Open(id?)`, `Select(id, phase?)`, `Close()`, `Refresh()`, `HasPage(id)`, `ScrollToTop()`, `OnLeave(fn, key?)` (throws if `fn` is not a function), `Guard(fn)`, `NewSearch(parent, options?)` (`options`: `{empty?, searchDelay?, unavailable?(reason)}`), `Reveal(id, key, restore?)`, `Back()`, `Retry()`.
- **Common reasons**: `settings`, `closeStyle`, `buttonStyle`, `rgb`, `popupRgb`, `style`, `pageOrder`, `personalProfiles`, `formLayout`, `home`, `addonTitle`, `guide`, `undo`, `recovery`, `fallback`, `native`, `Ace3`, `path`, `targets`, `target`, `alias`, `render`, `renderer`, `cards`, `unregistered app`, `busy`, `back`, `hidden`, `disabled`, `layout`, `search`, `page`, `NewProfilesPage required`.

---

## `NewSettingsLauncher(window, options)`
*Since minor 17*

Registers a Blizzard Game Settings → AddOns category (and optional subcategories) that opens an existing `NewSettingsWindow`.

- **Options (`options`)** (unknown keys are ignored):
  - `app` (`string`, required): Unique app key used to deduplicate published categories across reloads of the launcher.
  - `title` (`string`, required): Root category title in Game Settings.
  - `action` (`string`, required): Default button caption inside the Game Settings canvas.
  - `categories` (`table[]`, default `{{id = window.firstPage or "home", title = options.title}}`): Dense array of `{id, title, key?, action?}`. Every `id` must exist in `window.HasPage(id)`. `key` defaults to `id`; `action` overrides the button caption. Ordered using `window.pageOrder`; when `window.pageOrder` is nil, `home` must be first.
  - `open` (`function(pageID)`, default `window.Open`): Custom opener called when the player activates a category button.
- **Returns & controller**: Returns `view` with methods `Activate(key)`, `Focus(key)`, `Release()`.
- **Common reasons**: `launcher`, `categories`, `home`, `busy`, `publish`, `conflict`, `category`, `unavailable`, `combat`, `pending`.

---

## `NewWindow(host)`
*Since minor 6 · `primary` / `FocusAction` / `BlurAction` since minor 14 · `decision = true` since minor 17 · `popupRgb` since minor 18 · `style` since minor 20 · `controls` / `closeStyle = "glyph"` since minor 21 · `closed` reason since minor 22*

Creates a standalone movable, resizable window with a title bar, Close button, scrollable body, optional status line, and fixed action footer.

- **Options (`host`)** (unknown keys are ignored; non-number `width`/`height` throws at construction, and non-function `status`/`closed`/`actions[i].disabled` throws when invoked):
  - `title` (`string`, required): Window heading text.
  - `render` (`function(body, width, view, availableHeight)`, required): Lays out body children and returns total content height.
  - `actions` (`table[]`, default `nil`): Footer buttons `{title, run(view), disabled?, primary?, emphasis?, settings?}`. At most one `primary = true`. `emphasis` accepts `"secondary"` and cannot combine with `primary`. `settings = true` draws a `28x28` gear icon with hover tooltip `title` and cannot combine with `primary` or `emphasis`.
  - `buttonStyle` (`"steel"` | `"outline"` | `"gold"`, default `"steel"`): Button palette inherited by child controls.
  - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): Close button style. With `"glyph"`, LTT also draws glyphs in place of `×`, `<`, `>`, `+`, and `−` on its own buttons inside.
  - `controls` (`table`, default `nil`, since minor 21): Shared title bar controls `{settings?, lock?, more?, titles?}` placed left of Close via `NewTitleControls` (`settings` and `more` are functions; `lock` is `{get, set}`; `titles` is `{close?, settings?, lock?, unlock?, more?}`). Must not contain `close`, because the window adds its own. Sets `view.controls` and enables shared glyphs on LTT buttons inside. Without `controls`, nothing changes.
  - `compactActions` (`boolean`, default `true`): Uses natural button widths (`<= 228`); pass `false` to stretch buttons evenly across the footer row.
  - `decision` (`boolean`, default `false`): Reserves the single-question slot across all LTT addons (`FULLSCREEN_DIALOG` strata). `Open` returns `nil, "busy"` while another decision or confirmation is open, and `Refresh` catches render errors and returns `nil, "failed"`.
  - `minHeight` (`number`, default `270`, must be `>= 120`): Minimum window height; also grows the window if wrapped footer rows leave less than 86 units above them.
  - `status` (`function()`, default `nil`): Returns one-line status text shown above the footer.
  - `closed` (`function(view, why)`, default `nil`): Called when the window hides. Since minor 22, `why` is `"button"` (the Close button), `"escape"`, `"addon"` (`Close()` or `frame:Hide()`, also from a footer action), `"hidden"` (the interface, as with Alt-Z, or the parent went away), or `"failed"` (a decision could not draw). In a question, only `"button"` and `"escape"` mean No. `why` is `nil` for a window from an older copy.
  - `parent` (`frame`, default `UIParent`), `width` (`number`, default `940`, min `340`), `height` (`number`, default `620`).
  - `rgb` (`{r, g, b}`, default `{0.055, 0.059, 0.067}`): Panel backdrop color (`0..1`). Setting only `rgb` does not recolor popups. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
  - `popupRgb` (`{r, g, b}`, default `nil`, since minor 18): Backdrop color (`0..1`) for `NewActionMenu` and `NewConfirmation` popups created inside this window. The nearest owner setting `popupRgb` wins; an explicit `rgb` on the popup wins over `popupRgb`. Read when the popup is created. An invalid `popupRgb` returns `nil, "popupRgb"` and creates no frame.
  - `style` (`table` | `string`, default `nil`, since minor 20): Style table of color groups, role names, `fonts`, and `media`, or a built-in theme id (such as `"frostguard"`), for this window and its popups. Explicit host options win over a style. An invalid `style` returns `nil, "style"` and creates no frame.
- **Returns & controller**: Returns `view` with fields `frame`, `surface`, `scroll`, `body`, `status`, `buttons`, `close`, plus optional `controls` (when `host.controls` is set).
  - Methods: `Open(restoreFocus?)` (returns `true` or `nil, reason` when `decision = true`), `Refresh()`, `Close()`, `FocusAction(index)`, `BlurAction()`.
- **Common reasons**: `window`, `closeStyle`, `buttonStyle`, `controls`, `rgb`, `popupRgb`, `style`, `actions`, `compactActions`, `action`, `primary`, `settings`, `emphasis`, `decision`, `minHeight`, `focus`, `busy`, `hidden`, `failed`.

---

## `NewCompanionWindow(host, options)`
*Since minor 4 · bounded scrolling since minor 6 · `rgb` since minor 18 · `style` since minor 20 · `controls` / `closeStyle = "glyph"` since minor 21 · `neutral` & `surface` since minor 22*

Docks an addon panel beside a Blizzard frame (such as `MerchantFrame`), matching its visibility and scale and coordinating space with other LTT companions on the same host.

- **Options (`options`)** (unknown keys are ignored):
  - `title` (`string`, required): Panel heading text.
  - `width` (`number`, required, `>= 320`): Panel width.
  - `height` (`number`, required, `>= 120`): Maximum panel height (capped to host/screen height; content region must remain `>= 48`).
  - `background` (`number`, default `0.96`, `0..1`): Backdrop opacity.
  - `rgb` (`{r, g, b}`, default `{0.06, 0.08, 0.11}`, since minor 18): Panel backdrop color (`0..1`). Default look is unchanged when absent. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
  - `neutral` (`boolean`, default `false`, since minor 22): Set `true` for the fill of every other LTT window (`surface.panel.fill`) in place of the blue companion fill. `rgb` wins over it.
  - `style` (`table` | `string`, default `nil`, since minor 20): Style table of color groups, role names, `fonts`, and `media`, or a built-in theme id (such as `"frostguard"`), for this companion window. Explicit host options win over a style. An invalid `style` returns `nil, "style"` and creates no frame.
  - `buttonStyle` (`"steel"` | `"outline"` | `"gold"`, default `"steel"`): Inherited button palette.
  - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): Close button style. With `"glyph"`, LTT also draws glyphs in place of `×`, `<`, `>`, `+`, and `−` on its own buttons inside. A side window decides for itself about glyphs. It does not take them from the window next to it.
  - `controls` (`table`, default `nil`, since minor 21): Shared title bar controls `{settings?, lock?, more?, titles?}` placed left of Close via `NewTitleControls` (`settings` and `more` are functions; `lock` is `{get, set}`; `titles` is `{close?, settings?, lock?, unlock?, more?}`). Must not contain `close`, because the window adds its own. Sets `view.controls` (and `view.settings` when `controls.settings` is set) and enables shared glyphs on LTT buttons inside. The older `settings = {title, run}` option still works with `controls` and puts its button in the settings place. `controls.settings` wins when both are set. Without `controls`, nothing changes.
  - `scroll` (`boolean`, default `false`): Mounts a `ScrollFrame` inside the content area.
  - `scrollStep` (`number`, default `nil`, `>= 1`): Sets `scroll.scrollStep`; requires `scroll = true`.
  - `headerHeight` (`number`, default `nil`, `>= 1`): Reserves a fixed header frame above content.
  - `detailHeight` (`number`, default `nil`, `>= 1`): Reserves a fixed detail frame above footer status/actions.
  - `status` (`boolean`, default `false`): Adds a single-line status `FontString` in the footer.
  - `tabs` (`{id, title}[]`, default `nil`): Top tab buttons (inner width must fit `96 * #tabs - 8`). Requires `onTab`.
  - `onTab` (`function(id)`, required when `tabs` is set): Called when the player selects another tab.
  - `onPage` (`function(page)`, default `nil`): Adds `<` / `>` footer paging controls and calls `onPage` on page change.
  - `onClose` (`function()`, default `nil`): Called when the Close button hides the panel.
  - `settings` (`{title, run}`, default `nil`): Adds a `24x24` gear button left of Close. With `controls`, it puts the button in the settings place unless `controls.settings` is also set.
  - `actions` (`{id, title, run}[]`, default `nil`): Footer action bar built via `NewActions`.
- **Returns & controller**: Returns `view` with fields `frame`, `surface` (since minor 22: `fill`, `accent`, and `SetFill(r, g, b)` as in `NewPanel`), `width`, `height`, `title`, `titleWidth`, `close`, `cycle`, `content`, plus optional `controls`, `settings`, `tabs`, `tab`, `header`, `scroll`, `detail`, `status`, `previous`, `next`, `page`, `pages`, `actions`.
  - Methods: `Open()`, `Close()`, `Refresh()`, `SetBackground(alpha)`, `Select(id)` (when `tabs`), `SetContentHeight(h)` (when `scroll`), `SetPages(page, total)` (when `onPage`), `fit(limit)`.
- **Common reasons**: `window`, `closeStyle`, `buttonStyle`, `controls`, `scrollStep`, `background`, `rgb`, `style`, `settings`, `onClose`, `tabs`, `actions`, `header`, `detail`, `page`, `height`.

---

## `NewDrawer(parent, options)`
*Since minor 7 · `rgb` since minor 18*

Mounts a slide-over or split-pane detail surface on `parent` so opening details keeps the underlying list scroll position and filters intact.

- **Options (`options`)** (unknown keys are ignored; errors inside `render` propagate from `Open`, and non-function `closed` throws on hide):
  - `back` (`string`, required): Localized Back button label.
  - `render` (`function(body, width, id, view)`, required): Lays out drawer content and returns nonnegative height.
  - `closed` (`function(id)`, default `nil`): Called after the drawer hides with the closed `id`.
  - `sideWidth` (`number`, default `nil`, `>= 200`): Anchors the drawer on the right at `sideWidth` when `parent` is wide and tall enough; falls back to full overlay otherwise.
  - `minListWidth` (`number`, default `360`, `>= 100`): Minimum remaining list width needed to keep split mode (`parentWidth >= sideWidth + 8 + minListWidth`).
  - `minHeight` (`number`, default `300`, `>= 100`): Minimum `parent` height needed to keep split mode.
  - `rgb` (`{r, g, b}`, default `{0.055, 0.059, 0.067}`, since minor 18): Panel backdrop color (`0..1`). Default look is unchanged when absent. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
- **Returns & controller**: Returns `view` with fields `frame`, `scroll`, `body`, `back`.
  - Methods: `Open(id, title, restoreFocus?)`, `Refresh()`, `Close()`, `AvailableWidth()` (returns `listWidth, isSplit`).
- **Common reasons**: `drawer`, `size`, `rgb`, `busy`, `height`.

---

## `NewPanel(parent, rgb, style)`
*Since minor 5 · `style` since minor 20 · top-level stacking since minor 21 · `SetFill` since minor 22*

Creates a dark-and-gold bordered container frame paired with a surface target table for `ApplySurface`. Since minor 21, a panel whose `parent` is `UIParent` is drawn in one piece and comes forward when shown or clicked; a panel inside another frame is unchanged.

- **Arguments**: `parent` (required frame), `rgb` (optional `{r, g, b}` with values in `0..1`, default `{0.055, 0.059, 0.067}`), `style` (optional `table` | `string`, since minor 20; a style table or built-in theme id such as `"frostguard"`; with a `style` and no `rgb`, the panel uses the style's surface color).
- **Returns**: `frame, surface` where `surface` has `fill` (`Texture`), `edge(alpha, visible)`, `SetEdgeColor(r, g, b)` (returns `true` or `nil, "color"`), and since minor 22 `SetFill(r, g, b)` (same returns). `SetFill` changes the fill at any time and keeps it when the theme changes. `SetFill()` goes back to the theme color, also for a panel that started with `rgb`. An older copy has no `SetFill`, so check that it exists.
- **Common reasons**: `panel`, `color`, `style`.

---

## `SetOnePiece(frame)`
*Since minor 22*

Draws a root frame of the addon and everything in it in one piece, and brings it forward when it shows or when the player clicks it. Without this, the art of another addon on the same layer can show between its parts. A panel on `UIParent` and every LTT window already work this way. Use it for an unpainted root frame that holds a `NewPanel`.

- **Arguments**: `frame` (required, cannot be `UIParent`). A second call changes nothing.
- **Returns**: `true` or `nil, reason`.
- **Common reasons**: `frame`, `combat`.

---

## `NewCloseButton(parent, options)`
*Since minor 17 · `closeStyle = "glyph"` since minor 21*

Creates LTT's standard Close button anchored to `parent`'s top-right corner with a localized Close hover tooltip.

- **Options (`options`)** (unknown keys are ignored):
  - `onClose` (`function()`, required): Called on click.
  - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): `24x24` `×` button, `UIPanelCloseButton`, or the shared close glyph.
  - `inset` (`number`, default `4`): Offset in units from `TOPRIGHT` (`-inset, -inset`). Must be finite.
- **Returns**: The created WoW `Button` frame directly (`parent` cannot be `UIParent` and must support `GetFrameLevel` and `HookScript`).
- **Common reasons**: `close`.

---

## `NewGlyph(parent, name, size)`
*Since minor 21*

Draws a shared glyph inside a square frame. All glyphs except `"settings"` use lines. The `"settings"` gear uses the game's gear picture, which a theme can replace with `glyph.media.settings`. LTT ships no picture files. The host places `view.frame`. The glyph follows the theme role `glyph.any.line` until `SetColor` sets an own color.

- **Arguments**:
  - `parent` (`frame`, required): Frame that supports `CreateTexture`.
  - `name` (`string`, required): Permanent glyph name: `"settings"`, `"close"`, `"more"`, `"search"`, `"lock"`, `"unlock"`, `"plus"`, `"minus"`, `"folder"`, `"folder-open"`, `"chevron-left"`, `"chevron-right"`, `"chevron-up"`, `"chevron-down"`, `"help"`, or `"warning"` (since minor 22).
  - `size` (`number`, default `16`, `8..128`): Width and height in units.
- **Returns & controller**: `{frame, name, Set(name), SetColor(color)}`.
  - `Set(name)`: Changes the drawn glyph and updates `view.name`. Returns `true` or `nil, "glyph"`.
  - `SetColor(color)`: Sets an own `{r, g, b}` color (`0..1`), or passes `nil` to follow the theme again. Returns `true` or `nil, "color"`.
- **Common reasons**: `parent`, `glyph`, `size`, `color`.

---

## `NewGlyphButton(parent, options)`
*Since minor 21*

Creates a `24x24` button with a `16`-unit shared glyph and a hover tooltip. The host places the button.

- **Options (`options`)** (unknown keys are ignored):
  - `glyph` (`string`, required): Permanent glyph name (see `NewGlyph`).
  - `title` (`string`, required): Tooltip text shown on hover.
  - `run` (`function(button)`, required): Click handler; receives the button so a menu can open from it.
  - `quiet` (`boolean`, default `false`): Leaves out the button box, for trackers.
- **Returns**: The created WoW `Button` frame directly, with `glyph` (`NewGlyph` view) and `SetGlyph(name, title?)` (changes the glyph and optional tooltip; returns `true` or `nil, reason`).
- **Common reasons**: `parent`, `button`, `glyph`, `title`.

---

## `NewTitleControls(parent, options)`
*Since minor 21*

Places shared title bar controls on any frame of the host, such as a tracker. Only the requested controls show, ordered from the right edge as `close`, `settings`, `lock`, `more`. Each button is `24x24`, `4` units from the top, `4` from the right edge, and `4` apart, with no gap for missing controls.

- **Options (`options`)** (unknown keys are ignored; at least one of `close`, `settings`, `lock`, or `more` is required):
  - `close` (`function(button)`, default `nil`): Adds the close button.
  - `settings` (`function(button)`, default `nil`): Adds the settings gear button.
  - `lock` (`{get, set}`, default `nil`): Adds the lock button. Shows the current state (`lock` or `unlock`), and its tooltip says what a click does.
  - `more` (`function(button)`, default `nil`): Adds the more actions button.
  - `quiet` (`boolean`, default `false`): Leaves out the button boxes, for trackers.
  - `titles` (`{close?, settings?, lock?, unlock?, more?}`, default `nil`): Replaces the default game tooltips.
- **Returns & controller**: `{buttons, width, Refresh()}` where `buttons` holds `{close?, settings?, lock?, more?}` and `width` is the reserved width in units. Call `Refresh()` after the lock changes elsewhere.
- **Common reasons**: `parent`, `controls`, `close`, `settings`, `more`, `lock`, `titles`.

---

## `NewActions(parent, width, actions)`
*Since minor 3*

Renders a right-aligned horizontal row of action buttons with 8-unit gaps inside `width`.

- **Arguments**: `parent` (required frame), `width` (`number`, must be `>= 96` and `>= 96 * #actions - 8`), `actions` (nonempty array of `{id, title, run}`, unique `id`, nonempty `title`, function `run`).
- **Returns**: `{buttons = {[id] = button}, height = 28}`.
- **Common reasons**: `actions`, `action`.

---

## `NewFeaturePage(entries, pins, strings)`
*Since minor 5*

Builds a page `render` function displaying clickable feature/integration link cards and an optional `NewAbout` diagnostics block.

- **Arguments**:
  - `entries` (`table[]`, required): Array of `{id, title, description, run?, enabled?, status?}` (empty `{}` is allowed only when `pins` and `strings.copyTitle` + `strings.onCopy` are supplied).
  - `pins` (`table[]`, default `nil`): Library pins forwarded to `NewAbout`.
  - `strings` (`table`, default `nil`): Localized strings forwarded to `NewAbout`. Including `copyTitle` and `onCopy` switches to compact About+Copy layout; invalid `pins`/`strings` throw at first render because `NewAbout` is wrapped in `assert`.
- **Returns**: `render(body, width, view)` returning `height` (and `about.copyControl` as second value in compact copy mode).
- **Common reasons**: `copy`, `features`.

---

## `IntegrationPages(title, providers, options)`
*Since minor 6 · `options.direct` since minor 17*

Generates an optional Integrations overview page plus one child page per provider for `NewSettingsWindow`.

- **Arguments**:
  - `title` (`string`, required): Group heading and overview page title.
  - `providers` (`table[]`, required): Array of `{id, title, description, status?, disabled?, help?, render?, path?, legacy?}`. Returns `{}` when empty. Child page IDs become `"integrations/" .. provider.id`; `path` defaults to `{"integrations", provider.id}`.
  - `options` (`table`, default `nil`; unknown keys are ignored):
    - `direct` (`boolean`, required if `options` is passed, default `false`): When `true`, omits the overview page and leaves provider pages unindented while keeping `"integrations/" .. id` IDs.
- **Returns**: Dense array of page descriptors for `NewSettingsWindow`.
- **Common reasons**: `providers`.

---

## `NewSettings(parent, width, pages, order)`
*Since minor 3 (legacy fixed helper)*

Creates a fixed-width tabbed settings frame (`width >= 400`); prefer `NewSettingsWindow({native = true})` for new addons.

- **Arguments**:
  - `parent` (required frame), `width` (`number`, `>= 400`).
  - `pages` (`table[]`, required): Nonempty array of `{id, title, scope}` with unique `id` and nonempty `title` and `scope`.
  - `order` (`"given"` | `nil`, default `nil`): Pass `"given"` to keep input page order instead of moving `home`, `advanced`, `profiles`, `about` to reserved slots.
- **Returns & controller**: `{content = {[id] = frame}, width = width - 192, tree, Select(id)}`.
- **Common reasons**: `pageOrder`, `settings`, `page`.
