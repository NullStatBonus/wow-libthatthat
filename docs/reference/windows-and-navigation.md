# API Reference: Windows & Navigation

All constructors use **dot calls** and return `controller` or `nil, reason`. Always resolve capabilities at use time via `ns.LTTProvider(minMinor, ...)`.

---

## `NewSettingsWindow(host)`
*Since minor 5 · `native = true` since minor 17 · `recovery` / `OnLeave` / `Guard` since minor 10 · `NewSearch` / `Reveal` / `Back` since minor 15*

Creates the cohesive dark-and-gold settings window with an emblem, title, live scope subtitle, left navigation rail (auto-switching to a compact dropdown below `580×410`), and Escape dismissal.

- **Key options (`host`)**:
  - `native = true`: Render LTT pages directly without AceGUI, AceConfig, or AceDBOptions.
  - `app`, `title`, `icon`, `addonTitle`: Addon identity and localized **Addon** section heading.
  - `parent`, `width`, `height`: Parent frame (default `UIParent`) and initial size (default `940×620`, clamped to min `340×270` and screen bounds).
  - `rgb`: Optional `{r, g, b}` (`0..1`) backdrop tint passed to `NewPanel` (default charcoal `{0.055, 0.059, 0.067}`).
  - `buttonStyle`: `"steel"` (default), `"outline"`, or `"gold"`.
  - `closeStyle`: `"slate"` (default 24×24 ×) or `"blizzard"` (`UIPanelCloseButton`).
  - `formLayout`: `{headings = "rule", actions = "flow", maxWidth = n}` (`maxWidth ≥ 120`), inherited by `NewFormPage`, Profiles, and nested `NewForm` instances.
  - `pageOrder`: Pass `"given"` to keep your page order and group labels without requiring a `home` page.
  - `personalProfiles`: Boolean (`true` enables friendlier personal profile display names on `NewProfilesPage`).
  - `scope`: `function()` returning the active scope string (e.g., current profile name).
  - `pages`: Dense array of page descriptors (`id = "home"` first unless `pageOrder = "given"`, feature pages in order, then Addon section with optional `advanced`, `profiles`, and `about`).
  - `undo`, `guide`: Optional header actions (`{title, run, enabled}`).
  - `recovery`: `{retry, message(id, title, diagnostic), report(id, phase, diagnostic)}` to recover from failed page renders inside the same window.
  - `fallback`: `function(id, reason)` for legacy non-native callers (Profiles is always excluded).
- **Controller fields & methods**: `frame`, `surface` (exposes `fill`, `edge`, `SetEdgeColor(r, g, b)`, `accent`, `text`, `icon`), `id`, `close`, `formLayout`, `Open(pageID)`, `Select(pageID)`, `Close()`, `Refresh()`, `HasPage(pageID)`, `ScrollToTop()`, `OnLeave(fn, key)`, `Guard(fn)`, `NewSearch(parent, opts)`, `Reveal(pageID, targetID, restore)`, `Back()`, `Retry()`. Check visibility with `window.frame:IsShown()`.

---

## `NewSettingsLauncher(window, options)`
*Since minor 17*

Registers a Game Settings → AddOns category panel that opens the same `NewSettingsWindow` instance used by your slash commands and deep links. If the Blizzard category API is unavailable, leaves your slash command working.

---

## `NewWindow(host)`
*Since minor 6 · `primary` / `FocusAction` / `BlurAction` since minor 14 · `decision = true` since minor 17*

Creates a standalone movable window with a title bar, standard Close button, scrollable body, optional status line, and fixed action footer.

- **Key options (`host`)**:
  - `title` *(required)*, `render(body, width, view, availableHeight)` *(required, returns full content height)*.
  - `parent`, `width` (default `940`, min `340`), `height` (default `620`, min `minHeight` or `270`), `minHeight` (`≥ 120`).
  - `rgb`: Optional `{r, g, b}` (`0..1`) backdrop tint passed to `NewPanel`.
  - `buttonStyle`: `"steel"` (default), `"outline"`, or `"gold"`.
  - `closeStyle`: `"slate"` (default 24×24 ×) or `"blizzard"` (`UIPanelCloseButton`).
  - `compactActions`: Boolean; default compact natural button widths (set `false` to stretch footer buttons across the row).
  - `status`: `function()` returning one-line status text.
  - `actions`: Array of `{title, run(view), disabled(), primary = true, emphasis = "secondary", settings = true}` (at most one `primary = true`; `settings = true` renders a 28×28 gear icon button and cannot combine with `primary` or `emphasis`).
  - `closed`: `function(view)` callback fired when dismissed.
  - `decision = true`: Reserves the shared single-question slot across LTT addons (`FULLSCREEN_DIALOG` strata); `Open` returns `nil, "busy"` if another decision is active.
- **Controller fields & methods**: `frame`, `surface` (with `SetEdgeColor(r, g, b)`), `scroll`, `body`, `status`, `buttons`, `close`, `Open(optionalFocusEditBox)`, `Refresh()`, `Close()`, `FocusAction(index)`, `BlurAction()`.

---

## `NewCompanionWindow(host, options)`
*Since minor 4 · bounded scrolling since minor 6*

Docks an addon panel beside a Blizzard frame (such as `MerchantFrame`), inheriting visibility and scale, capping height to the host/screen, and coordinating side-by-side placement with other LTT companion windows.

- **Key options**: `title` *(required)*, `width` (≥320), `height` (≥120), `background` (default `0.96`), `scroll = true`, `scrollStep`, `headerHeight`, `detailHeight`, `status = true`, `tabs`, `onTab(id)`, `onPage(page)`, `onClose()`, `settings = {title, run}`, `actions`, `buttonStyle`, `closeStyle`.
- **Controller fields/methods**: `frame`, `content`, `detail`, `status`, `tab`, `tabs`, `actions`, `close`, `Open()`, `Close()`, `Refresh()`, `Select(id)`, `SetContentHeight(h)`, `SetPages(current, total)`, `SetBackground(0..1)`.

---

## `NewDrawer(parent, options)`
*Since minor 7*

Slide-over overlay mounted on an existing `parent` so opening details preserves the underlying list's scroll offset, selection, and filters.

- **Options**: `back` (localized Back label), `render(body, width, key, view)` (returns content height), optional `closed(key)`.
- **Methods**: `Open(key, title, restoreFocus)`, `Refresh()`, `Close()`.

---

## `NewPanel(parent, rgb)`
*Since minor 5*

Creates a styled dark-and-gold container frame and returns `frame, surface` (`fill`, `edge`, `SetEdgeColor(r, g, b)`) for use with `ApplySurface`. Optional `rgb` (`{r, g, b}` in `0..1`) overrides the backdrop tint.

---

## `NewCloseButton(parent, options)`
*Since minor 17*

Places the shared standard Close button with localized Close hover hint on a custom addon header. Standard LTT windows already include one (`view.close`).

---

## `NewActions(parent, width, actions)`
*Since minor 3*

Renders a single row of equal-width action buttons with 8-unit gaps. Allow ≥88 units per button plus gaps. Each entry takes `{id, title, run}`.

---

## `NewFeaturePage(entries, pins, strings)`
*Since minor 5*

Builds a page descriptor listing integrations or feature links (with status and disabled reasons) and optional version pins. Used by `IntegrationPages`.

---

## `IntegrationPages(title, providers)`
*Since minor 6*

Generates an ordered Integrations overview page plus indented child pages from one `providers` array (`{id, title, description, status(), disabled(), render | path | legacy}`). Returns an empty list if `providers` is empty.

---

## `NewSettings(parent, width, pages)`
*Since minor 3 (legacy fixed helper)*

Lightweight tabbed settings container (`width ≥ 400`) exposing `content[id]`, `width`, and `Select(id)`. For new addons, prefer `NewSettingsWindow({native = true})`.
