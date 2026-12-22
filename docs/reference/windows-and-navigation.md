# API Reference: Windows & Navigation

All constructors use **dot calls** and return `controller` or `nil, reason`. Always resolve capabilities at use time via `ns.LTTProvider(minMinor, ...)`.

---

## `NewSettingsWindow(host)`
*Since minor 5 · `native = true` since minor 17 · `recovery` / `OnLeave` / `Guard` since minor 10 · `NewSearch` / `Reveal` / `Back` since minor 15*

Creates the cohesive dark-and-gold settings window with an emblem, title, live scope subtitle, left navigation rail (auto-switching to a compact dropdown below `580×410`), and Escape dismissal.

- **Key options (`host`)**:
  - `native = true`: Render LTT pages directly without AceGUI, AceConfig, or AceDBOptions.
  - `app`, `title`, `icon`, `addonTitle`: Addon identity and localized **Addon** section heading.
  - `scope`: `function()` returning the active scope string (e.g., current profile name).
  - `pages`: Dense array of page descriptors (`id = "home"` first, feature pages in order, then Addon section with optional `advanced`, `profiles`, and `about`).
  - `buttonStyle`: `"steel"` (default), `"outline"`, or `"gold"`.
  - `undo`, `guide`: Optional header actions (`{title, run, enabled}`).
  - `recovery`: `{retry, message(id, title, diagnostic), report(id, phase, diagnostic)}` to recover from failed page renders inside the same window.
- **Controller methods**: `Open(pageID)`, `Select(pageID)`, `Close()`, `Refresh()`, `IsShown()`, `OnLeave(fn, key)`, `Guard(fn)`, `NewSearch(parent, opts)`, `Reveal(pageID, targetID, restore)`, `Back()`, `close` (shared close button).

---

## `NewSettingsLauncher(window, options)`
*Since minor 17*

Registers a Game Settings → AddOns category panel that opens the same `NewSettingsWindow` instance used by your slash commands and deep links. If the Blizzard category API is unavailable, leaves your slash command working.

---

## `NewWindow(host)`
*Since minor 6 · `primary` / `FocusAction` / `BlurAction` since minor 14 · `decision = true` since minor 17*

Creates a standalone movable window with a title bar, standard Close button, scrollable body, optional status line, and fixed action footer.

- **Key options (`host`)**:
  - `title` *(required)*, `render(body, width, view)` *(required, returns full content height)*.
  - `parent`, `width`, `height`, `buttonStyle`.
  - `status`: `function()` returning one-line status text.
  - `actions`: Array of `{title, run(view), disabled(), primary = true, emphasis = "secondary"}` (at most one `primary = true`).
  - `closed`: Callback fired when dismissed.
  - `decision = true`: Reserves the shared single-question slot across LTT addons; `Open` returns `nil, "busy"` if another decision is active.
- **Controller methods**: `Open(optionalFocusEditBox)`, `Refresh()`, `Close()`, `FocusAction(index)`, `BlurAction()`.

---

## `NewCompanionWindow(host, options)`
*Since minor 4 · bounded scrolling since minor 6*

Docks an addon panel beside a Blizzard frame (such as `MerchantFrame`), inheriting visibility and scale, capping height to the host/screen, and coordinating side-by-side placement with other LTT companion windows.

- **Key options**: `title` *(required)*, `width` (≥320), `height` (≥120), `background` (default `0.96`), `scroll = true`, `scrollStep`, `detailHeight`, `status = true`, `tabs`, `onTab(id)`, `onPage(page)`, `settings = {title, run}`, `actions`, `buttonStyle`.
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

Creates a styled dark-and-gold container frame and returns its surface paint targets (`fill`, `edge`, `accent`) for use with `ApplySurface`. Optional `rgb` overrides the backdrop tint.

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
