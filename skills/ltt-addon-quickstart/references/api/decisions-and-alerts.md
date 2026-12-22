# API Reference: Decisions, Alerts & Tutorials

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewConfirmation(parent)`
*Since minor 6 · cross-addon single-slot lock & pinned `total` since minor 17*

High-stakes confirmation dialog with scrollable title/summary/reason text above a fixed footer. Highlights safe Cancel and never binds Enter directly to confirming an irreversible action.

- **`Open(request)` fields**:
  - Required: `title`, `label`, `summary`, `reason`, `confirmTitle`, `confirm()`.
  - Optional: `total` (pinned cost line above buttons), `cancelTitle`, `cancel()`, `canConfirm()` (returns `true` or `false, reason`).
- **Safety guarantees**: Returns `nil, "busy"` if another LTT confirmation or `decision = true` window is open across any addon. `Refresh()` and the confirm click both re-check `canConfirm()`. Escape (outside combat), `Close()`, and hide cancel cleanly.

---

## `NewToastQueue(parent, width, capacity, options)`
*Since minor 10*

Managed toast queue with entry glide, display duration, fade-out, waiting limit, and lifecycle events (`queue`, `show`, `expire`, `cancel`, `discard`).

- **Options**: `duration`, `limit`, `glide`, `fade`, `scope()`, `appearance()` (returns `{scale, color, accent, titleFont, subtitleFont, titleColor, subtitleColor, background, text, icon}`), `notify(item, event)`.
- **Methods**: `Push(item)` (`{title, subtitle, text, icon, accent}` — returns `false` and emits `discard` if full), `Refresh()`, `Cancel()`. Hiding `parent` cancels automatically and detaches `OnUpdate`.

---

## `NewToastStack(parent, width, capacity)`
*Since minor 3 · `color` & `scale` since minor 6*

Low-level stateless toast stack renderer (`width ≥ 120`, 28-unit icons, 8-unit gaps). Ideal for settings previews and `NewMove` placeholders.

- **Method**: `Render(items, bgAlpha, textAlpha, iconAlpha, style)` where `style` accepts `{color = {r, g, b}, scale = multiplier}`. Pass `{}` to clear.

---

## `NewSoundPicker(parent, options)`
*Since minor 10*

Reusable sound cue and audio channel selector with an explicit **Play** test button and missing/muted feedback.

- **Options**: `sounds` (array or function of `{id, title, silent, disabledReason}`), `channels` (array) or fixed `channel = "SFX"`, `get`, `set`, `scope()`, `disabled()`, `muted()`, `play(soundID, channel)`, `strings = {sound, play, missing}`.
- **Controller**: `Refresh(width)`, plus `sound`, `channel`, and `button` (`NewControl` focus helpers).

---

## `NewNotificationPreview(parent, options)`
*Since minor 6 · `appearance(sample)` since minor 10*

Combined alert settings panel with enable toggle, sound picker, sample selector, explicit Play, and synthetic toast preview trigger.

- **Options**: `samples = {{id, title, text, icon, accent}}`, `sounds`, `get`, `set`, `play(soundID)`, `preview(sample)`, optional `appearance(sample)`, `strings`, `scope()`.
- **Method**: `Refresh(width)` (returns height).

---

## `NewActionMenu(parent)`
*Since minor 6 · `keepOpen` since minor 15 · `SetOpacity` since minor 17*

Screen-clamped, scrollable context menu with arrow-key, Enter, and Escape support outside combat.

- **Methods**: `Open(anchor, entries, callback, width)` (`entries = {{id, title, disabledReason}}`), `Close()`, `SetOpacity(fill, text, icon, edge)`.

---

## `NewTutorial(parent, width, steps, strings, onStep, onClose)`
*Since minor 4*

Anchored step-by-step walkthrough (`width ≥ 300`) with localized `strings = {back, skip, next, finish}`.

- **Step fields**: `id`, `target` (frame/region), `title`, `text`, optional `side = "TOP" | "RIGHT" | "BOTTOM" | "LEFT"`, optional `action = true` (hides Next until host calls `Advance(id)`).
- **Methods**: `Start()`, `Back()`, `Next()`, `Skip()`, `Advance(id)`.
