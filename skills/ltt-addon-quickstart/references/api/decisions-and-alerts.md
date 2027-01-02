# API Reference: Decisions, Alerts & Tutorials

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewConfirmation(parent, options)`
*Since minor 6 · cross-addon single-slot lock, pinned `total` & `reasonFirst` since minor 17 · `options.rgb` & optional `reason` since minor 18 · `options.style` since minor 20 · `closed` since minor 22*

Creates a modal high-stakes confirmation dialog sharing the single-question slot across all LTT addons, highlighting Cancel and re-checking eligibility before confirm.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `parent` (required frame).
  - `options` (`table`, optional, since minor 18):
    - `rgb` (`{r, g, b}`, default inherits nearest owner's `popupRgb`, else `{0.055, 0.059, 0.067}`): Backdrop color (`0..1`). Wins over any ancestor `popupRgb`. Read when the confirmation is created. Default look is unchanged when absent. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
    - `style` (`table` | `string`, default inherits from `parent`, since minor 20): Style table or built-in theme id (such as `"frostguard"`) for this confirmation. Use this when `parent` is `UIParent`. An explicit `rgb` wins over `style`. An invalid `style` returns `nil, "style"` and creates no frame.
- **Request fields (`Open(request)`)** (unknown keys are ignored; errors inside `confirm()` propagate after hide):
  - `title` (`string`, required): Dialog title.
  - `label` (`string`, required): Prefix shown in the status line whenever that line is visible. Still required when `reason` is omitted.
  - `reason` (`string`, optional when `summary` is given, since minor 18): Warning text shown in the status line. With no `reason`, the status line stays hidden while Confirm is available. Required when `summary` is omitted (`reasonFirst = true`).
  - `confirmTitle` (`string`, required): Confirm button label.
  - `confirm` (`function()`, required): Runs once after re-checking `canConfirm` on click.
  - `summary` (`string`, required unless `reasonFirst = true`): Detailed description text.
  - `reasonFirst` (`boolean`, default `false`): Places the warning banner above `summary` and allows `summary` to be omitted.
  - `total` (`string`, default `nil`): Optional pinned summary/cost line above the footer buttons.
  - `cancelTitle` (`string`, default `CANCEL`): Cancel button label.
  - `cancel` (`function()`, default `nil`): Called if dismissed via Cancel, Escape, `Close()`, or hide. With `closed`, only the player's Cancel and Escape call it.
  - `closed` (`function(why)`, default `nil`, since minor 22): Called in place of `cancel` when the question ended without an answer. `why` is `"hidden"` (the interface, as with Alt-Z, or the parent went away), `"addon"` (`Close()`), or `"failed"` (`Refresh` failed). An older copy ignores it and calls `cancel`.
  - `canConfirm` (`function()`, default always ready): Returns `true` or `false, why`. When `false, why`, the status line shows `label · why` in error tone and Confirm is disabled.
- **Returns & controller**: `{frame, status, scroll, total, cancel, confirm, Open(request), Refresh(), Close()}`.
- **Common reasons**: `parent`, `options`, `rgb`, `style`, `busy`, `hidden`, `request`, `size`, `cancelled`, `failed`, plus invalid request field names (`reasonFirst`, `title`, `summary`, `label`, `reason`, `confirmTitle`, `total`, `cancelTitle`).

---

## `NewToastQueue(parent, width, capacity, options)`
*Since minor 10*

Manages a timed queue of toasts on top of `NewToastStack` with entry glide, fade-out, waiting limit, scope cancellation, and lifecycle callbacks.

- **Options (`options`)** (unknown keys are ignored; `Refresh(w)` asserts `stack.SetWidth` and `stack.Render`, so bad `w` or invalid `appearance()` values throw instead of returning `nil, reason`):
  - `duration` (`number`, required, `>= 0.01`): Display lifetime in seconds per toast.
  - `limit` (`number`, default `0`, integer `>= 0`): Maximum queued waiting items when live slots are full; overflow emits `"discard"` and returns `false`.
  - `glide` (`number`, default `0`, `>= 0`): Entry horizontal glide duration in seconds.
  - `fade` (`number`, default `0`, `>= 0`): Fade-out duration in seconds before expiry.
  - `scope` (`function()`, default `nil`): Scope token; changes cancel all live and queued toasts.
  - `appearance` (`function()`, default `{}`): Returns `{background?, text?, icon?, color?, scale?, accent?, titleFont?, subtitleFont?, titleColor?, subtitleColor?}`.
  - `notify` (`function(item, event)`, default `nil`): Receives `"queue"`, `"show"`, `"expire"`, `"cancel"`, or `"discard"`.
- **Toast item (`Push(item)`)**: `{text or title (required nonempty string), subtitle?, icon? (string or number >= 1), accent? ({r, g, b})}`.
- **Returns & controller**: `{stack, clock, Push(item), Refresh(width?), Cancel()}` (`Refresh` returns stack height).
- **Common reasons**: `queue`, `item`.

---

## `RegisterNotices(id, options)`
*Since minor 21 · `lastAt`, `gameTime`, and `Send` `id`/`count` returns since minor 22*

Registers a notice source on the shared notice bus with a unique, stable string `id` (normally the addon folder name). The `id` `"LibThatThat"` is reserved (`RegisterNotices("LibThatThat", options)` returns `nil, "registered"`). Events go out on the next update. LTT draws each notice at 280 by 56, with up to 3 notices at once in the shared stack (`saved.notices.shared.rows`), an addon's own group, or a category display until that group gets its own `rows` (whole number 1 to 20, fewer when the screen has no room; a group never follows the shared stack's `rows`). When fewer rows fit, the least urgent and newest shown notices go back to waiting and return without a sound or a second `"shown"` event. The most urgent notice is always at the saved place, and the other notices follow from it in the direction the stack grows (at the bottom when growing up, at the top when growing down). `saved.notices.shared.grow` (and `grow` in a display entry, falling back to the shared value) can be `"up"` or `"down"`; otherwise LTT grows the stack up in the lower half of the screen and down in the upper half with the same urgency placement. Only a stack that would leave the screen moves from the saved place. By default every category shows in the one shared stack. `NoticeSettings` lets an addon give a category its own display, mute it, set its maximum level, and move displays. A notice that has already appeared returns to the same display while that display exists, even if its category moved. A notice with `sound` plays it. Minor 21 is not published yet.

- **Options (`options`)** (unknown keys are ignored):
  - `title` (`string`, required): Display name for the source.
  - `saved` (`table`, required): The addon's account-wide saved table.
  - `icon` (`string` | `number`, default `nil`): Optional source icon path or file ID.
  - `scope` (`string`, default `"default"`): Active scope name for this source.
  - `category` (`string`, default `"other"`): Optional default category for this source. Known categories: `"combat"`, `"group"`, `"loot"`, `"money"`, `"quests"`, `"world"`, `"skills"`, `"supplies"`, `"addons"`, `"other"`. Missing means `"other"`. An unknown name is kept in the record, never rejected, and follows `"other"` for each choice (`display`, `muted`, `maximum`) it does not have itself.
  - `valid` (`function(record)`, default `nil`): Called after combat before a held notice shows or returns. Return `true` to keep it. A protected answer or an error counts as no (errors go to `geterrorhandler` and other callbacks still run). If `valid` sends newer content for the same key, LTT keeps the newer content.
  - `notify` (`function(event, record)`, default `nil`): Receives events for this source (`"shown"`, `"updated"`, `"waited"`, `"skipped"`, `"muted"`, `"cancelled"`, or `"expired"`). Each `record` includes `category`, `origin` (id), and `originTitle`; `source` stays the addon that called `Send`. A notice `id` and its `sequence` count only for this session; do not save them as a lasting identity. Private and temporary notices also reach listeners; respect those fields. Everyone hears the same batch of events in one update. Events caused by a callback go out on the next update. Errors go to `geterrorhandler` and other callbacks still run.
  - `temporary` (`boolean`, default `false`): Marks every notice from this source as temporary, for demos, samples, and tests. `Send` with `temporary = false` cannot undo it. Every record sent to `notify`, `valid`, and `ObserveNotices` has `temporary = true` (`nil` for a real notice). A temporary source never has its own place. Its notices use their category display or the shared stack, and LTT ignores any saved detached choice without deleting it. Temporary notices show above open windows; real notices stay below them.
  - `private` (`boolean`, default `false`): Marks every notice from this source as private. `Send` with `private = false` cannot undo it. Notices still show and play their sound as usual, every record has `private = true` (`nil` otherwise), LTT leaves them out of Recent notices, and listeners must not save, repeat, or send them anywhere (LTT cannot enforce this on other addons).
- **Notice (`Send(notice)`)** (unknown keys are ignored):
  - `type` (`string`, required): Stable, untranslated notice kind. A keyed repeat with a different `type` returns `nil, "type"`.
  - `title` (`string`, required): Notice title.
  - `key` (`string` | `number`, default `nil`): Updates an active notice in place instead of adding a new one. A repeat does not change the remaining time.
  - `detail` (`string`, default `nil`): Optional detail text.
  - `image` (`string` | `number`, default `nil`): Optional image path or file ID. Send `image` only for a picture of the item or place. Without `image`, the notice shows the icon of the `origin` addon when it is registered, else the icon of the source. Register with the same icon as the settings window.
  - `category` (`string`, default source `category` or `"other"`): Optional category override for this notice. Missing means the source default (or `"other"`). An unknown name is kept in the record, never rejected, and follows `"other"` for each choice it does not have itself.
  - `origin` (`{id (string), title (string)}`, default `nil`): Optional addon that the notice is sent for. `origin.id` should be the `id` that addon uses with `RegisterNotices`; `source` stays the addon that called `Send`. The notice also obeys the mute and maximum the player chose for `origin.id`, and the lowest maximum counts.
  - `urgency` (`"very_low"` | `"low"` | `"normal"` | `"high"` | `"emergency"`, default `"normal"`): Urgency level. A shown `low` or `very_low` notice steps aside when combat starts, keeps its remaining time, and returns after combat without a sound or a second `"shown"` event. A shown notice lowered to `"very_low"` by a repeat expires if other notices share its place.
  - `duration` (`number`, default by urgency: `2` for `"very_low"`, `2.5` for `"low"`, `2.95` for `"normal"`, `3.35` for `"high"`, `3.7` for `"emergency"`, `> 0`, capped at `15`): Reading time in seconds (starting values for testing). After the reading time, every notice fades out for `0.4` seconds; the fade is added to the reading time and never shortens it.
  - `sound` (`{id? (number), file? (string | number), channel? (string, default "Master")}`, default `nil`): Optional sound table (`id` or `file` required; `file` is a path or a file ID; if both are set, both must be valid). A notice with `sound` plays it when shown.
  - `temporary` (`boolean`, default `false`): Marks this notice as temporary, for demos, samples, and tests. It still shows and plays its sound as usual, and every record sent to `notify`, `valid`, and `ObserveNotices` has `temporary = true` (`nil` for a real notice). A keyed repeat that changes the flag returns `nil, "temporary"`. Temporary notices show above open windows; real notices stay below them.
  - `private` (`boolean`, default `false`): Marks this notice as private. It still shows and plays its sound as usual, every record has `private = true` (`nil` otherwise), LTT leaves it out of Recent notices, and listeners must not save, repeat, or send it anywhere (LTT cannot enforce this on other addons). A keyed repeat that changes the flag returns `nil, "private"`.
- **Profile scopes (`SetScope(scope?)`, `CopyScope(from)`, `ForgetScope(scope?)`)**:
  - `SetScope(scope?)`: Cancels active notices and switches to `scope` (or `"default"` when omitted). Returns `true`, or `nil` with `"released"`, `"protected"`, or `"scope"`.
  - `CopyScope(from)`: Copies the notice settings of another scope (`from`) to the active one (without settings there, the active scope starts new). Returns `true`, or `nil` with `"released"`, `"protected"`, `"scope"`, or `"version"`.
  - `ForgetScope(scope?)`: Removes the settings of a scope (the active scope when omitted). Returns `true`, or `nil` with `"released"`, `"protected"`, `"scope"`, or `"version"`.
- **First-login migration (`Migrate(old)`)**: Moves the place and old look of an addon's notices into the shared notice settings, once for each scope. Pass `nil` when the player changed nothing, or a table with the old place and look (when any look value changed, pass every old look value and the old place): `point`, `x`, `y` (all three or none, in screen units as `CapturePosition(frame, UIParent, "TOP")` returns), `locked`, `scale` (`0.25..2.5`), `opacity`, `textOpacity`, `iconOpacity` (`0..1`), `color` (`{r, g, b}`), `rows` (`1..20`, needed only when the old toast showed another number than 3), and `grow` (`"up"` | `"down"`). An old place or look from `Migrate` no longer gives the addon its own group. The addon joins the shared stack once. The old place and look wait, and return when the player turns on **Show in its own group**. A choice the player already made stays. Returns `true`, `false, "migrated"` when nothing was left to move, or `nil` plus `"released"`, `"version"`, `"protected"`, `"place"` (`old` is not a table), or the first bad field (`"point"`, `"x"`, `"y"`, `"locked"`, `"rows"`, `"grow"`, `"scale"`, `"opacity"`, `"textOpacity"`, `"iconOpacity"`, `"color"`).
- **Settings window (`OpenSettings()`)**: Any joined addon opens one shared window titled `Shared notices` and returns `true`, or `nil, "released"` if the source was released. The window shows how many notices show (`1` to `20`), direction (`up`, `down`, or by position), size (`25%` to `250%`), background color, background opacity (`0%` to `100%`), text opacity (`0%` to `100%`), icon opacity (`0%` to `100%`), `Move`, and `Reset position`; a `Put everything in one stack` button only when separate displays exist or a writable addon is in its own place; for each registered addon its highest level, mute, own place, `Lock position`, `Move`, and `Reset position` (temporary sources show only highest level and mute, without `Show in its own place`); and the last 10 non-private notices of this session, including muted ones and ones that were not shown. A locked place cannot be moved until the player turns off `Lock position` in the `Shared notices` window. It has no category choices. Moving an addon and dropping it on the shared stack joins it again and keeps its remembered own place. Closing the window does not cancel a move; changing scope, releasing the source, or combat cancels it without saving. A newer library copy closes the window.
- **Look (`Look(all?)` & `SetLook(fields, all?)`)**:
  - `Look(all?)`: Returns `{scale, opacity, textOpacity, iconOpacity, color, rows, grow, locked, shared}` or `nil, "released"`. Without `all`, reads the look that shows now; `all = true` reads all compatible addons, `false` this addon only. `locked` (`boolean`) is whether the place of the addon's own group is locked. `shared` (`boolean`, read-only) is `true` while the addon shows in the shared stack.
  - `SetLook(fields, all?)`: Updates look fields (`scale` (`0.25..2.5`), `opacity`, `textOpacity`, `iconOpacity`, `color`, `rows`, `grow`, where `false` clears a field; and `locked` as `true` or `false` to lock or unlock the place of the addon's own group). Without `all`, updates the look that shows now; `all = true` updates all compatible addons, `false` this addon only. Returns `true` or `nil, reason` (`released`, `protected`, `version`, `fields`, or the name of a bad field: `scale`, `opacity`, `textOpacity`, `iconOpacity`, `color`, `rows`, `grow`, `locked`).
- **Embedded settings (`NewSettings(parent, reflow?, options?)` & `SettingsTab(options?)`)**:
  - `NewSettings(parent, reflow?, {strings?, sample?})`: Builds the standard notice settings as one form row for custom page renderers. `sample` (`boolean` | `function()`, default `true`) is `true` for LTT's own sample, `false` for no button, or a function for the addon's own sample shown by the same `"Show sample"` button. Returns `{frame, Refresh(width)}` or `nil, reason` (`released`, `parent`, `reflow`, `options`, `strings`, `sample`).
  - `SettingsTab({id?, title?, before?, after?, visible?, scope?, strings?, sample?, app?, registry?, formStrings?})`: Returns a tab for `NewTabbedPage` with the addon's own `before`/`after` `NewFormPage` rows around the shared notice settings (`sample` is `true` by default for LTT's own sample, `false` for no button, or a function for the addon's own sample; the `"Show sample"` button always sits after the `before` rows and above the shared settings, and stays when `visible` hides the shared settings), or `nil, reason`.
- **Returns & controller**: `{Send(notice), Cancel(key?), SetScope(scope?), CopyScope(from), ForgetScope(scope?), SetEnabled(enabled), Migrate(old), Look(all?), SetLook(fields, all?), OpenSettings(), NewSettings(parent, reflow?, options?), SettingsTab(options?), Release()}` (`RegisterNotices` returns `controller, "version"` when `saved.notices` was written by a newer library — writing nothing and ignoring other settings, though `muted` and `maximum` in `shared.addons` and `shared.categories` still compare and copy to writable copies when newer — or `controller, "protected"` when the game hides `saved.notices` or its version, using defaults and writing nothing; `Send` returns `true`, and since minor 22 `true, nil, id, count`; `true, "muted"` (then also `id, count`) when muted — not a failure, so do not show a fallback message — `false, "disabled"` when off, `false, "full"` when the addon already has 20 active notices and no lower-priority notice can be dropped [a more important notice replaces the least important waiting one, reporting `"skipped"` or `"expired"` if already shown, and only an `"emergency"` can also end a shown one; limits such as 20 open notices of one addon and 100 stored events can grow later], or `nil, reason` on error; `Migrate` returns `true`, `false, "migrated"`, or `nil, reason`; `Look` returns the look table or `nil, "released"`; `Cancel`, `SetScope`, `CopyScope`, `ForgetScope`, `SetEnabled`, `SetLook`, and `OpenSettings` return `true` or `nil, reason`; `Release` returns `true` and is safe to call twice).
- **Outside text**: `Send` shows `title` and `detail` as they are, so colors and item links in the addon's own text work. Pass names, chat and messages from players or other addons through `PlainText` (since minor 22) first, or a `|` in them can show broken text.
- **Times and matching** (since minor 22): Each record has `at` (`time()` of the first send), `lastAt` (`time()` of the last send) and `gameTime` (`GetTime()` of the last send). `id` and `count` together name one send: compare `record.id` and `record.count` with the third and fourth result of `Send`. A repeat with the same `key` keeps `id` and raises `count`; after a notice ended, the same `key` gets a new `id`. `lastAt` and `gameTime` can be `nil` for a notice that an older copy sent. A notice sent at the same time as a chat message is not private for that reason: timing alone proves nothing, so use `private`.
- **Common reasons**: `id`, `title`, `saved`, `icon`, `scope`, `category`, `valid`, `notify`, `registered`, `protected`, `released`, `version`, `type`, `key`, `detail`, `image`, `origin`, `urgency`, `duration`, `sound`, `temporary`, `private`, `disabled`, `muted`, `full`, `migrated`, `place`, `point`, `x`, `y`, `locked`, `fields`, `rows`, `grow`, `scale`, `opacity`, `textOpacity`, `iconOpacity`, `color`, `parent`, `reflow`, `options`, `strings`, `sample`, `before`, `after`, `visible`.

---

## `ObserveNotices(id, callback)`
*Since minor 21*

Registers a session history listener on the shared notice bus. The `id` `"LibThatThat"` is reserved (`ObserveNotices("LibThatThat", callback)` returns `nil, "registered"`). A new listener hears stored session events oldest first, only up to the last delivered event, on the next update (not inside `ObserveNotices`), so the caller has its handle first. Newer events reach it with everyone else on the next update. Limits such as 100 stored events can grow later. LTT draws each notice at 280 by 56, with up to 3 notices at once in the shared stack (`saved.notices.shared.rows`), an addon's own group, or a category display until that group gets its own `rows` (1 to 20, fewer when the screen has no room; a group never follows the shared stack's `rows`), growing down from the saved place or up in the lower half of the screen. Minor 21 is not published yet.

- **Arguments**:
  - `id` (`string`, required): Unique, stable listener name (`"LibThatThat"` is reserved).
  - `callback` (`function(event, record)`, required): Receives each event name and a copy of the notice record (including `category`, `origin` (id), `originTitle`, `temporary = true` or `nil`, and `private = true` or `nil`, also for stored events; `source` stays the addon that called `Send`). Errors go to `geterrorhandler` and other callbacks still run.
- **Listener rules**:
  - Accept unknown event names and unknown record fields.
  - Do not depend on the order in which listeners are called.
  - Stored events arrive on the next update, not inside the `ObserveNotices` call.
  - A notice `id` and its `sequence` count only for this session; do not save them as a lasting identity.
  - Private and temporary notices also reach listeners; respect those fields and do not save records with `temporary` or `private` set (and do not repeat or send `private` records anywhere).
  - Each `record` is a copy, so changes to it reach nobody else.
  - For a history, show `at` and `lastAt`, and match events by `id` and `count`. See Times and matching in `RegisterNotices`.
- **Returns & controller**: `{Release()}` (`Release` returns `true` and is safe to call twice).
- **Common reasons**: `id`, `callback`, `registered`, `protected`.

---

## `NoticeSettings(id, options)`
*Since minor 21*

Registers a settings handle on the shared notice bus with a unique, stable string `id`. The `id` `"LibThatThat"` is reserved for LTT's `Shared notices` window opened by `OpenSettings()`; `NoticeSettings("LibThatThat", options)` returns `nil, "registered"`. The handle reads and updates shared look settings, separate displays, category rules, and registered addon choices, and starts interactive move previews. Per-addon `category`, `muted`, and `maximum` are stored account-wide in `saved.notices.shared.addons[id]` (applying in every scope and syncing across addons); only `detached`, the own place, `locked`, and `migrated` stay per scope in `saved.notices.scopes[scope]`. A new display without a saved place gets one clear of the shared stack, other displays, and detached addons (trying the screen edges too) when the screen has room, and saves it; a detached addon without its own place also starts clear. New settings take effect at once for shown and waiting notices, including changes synced from another addon's saved copy. A mute ends active notices: listeners hear `"muted"` if a notice never showed, or `"cancelled"` if it already showed. A `"waited"` event can come before `"muted"`. A new maximum changes their level. `SetLook`, `SetDisplay`, `SetCategory`, and `SetAddon` change only the fields they are given (`false` clears a field back to its default, or means off for `muted` and `detached`; `nil` fields stay as they are; a copy from `Get()` is still accepted; unknown saved fields are kept). Player changes write a new stamp to every registered source and settings handle, with mutes and maximums tracked separately in `shared.rules` (updated by `SetCategory` and `SetAddon`, left alone by `SetLook`, `SetDisplay`, `Move`, and `Reset`, and falling back to the main stamp when absent). LTT reads the saved version again before each write, because an addon can load another profile. Minor 21 is not published yet.

- **Options (`options`)** (unknown keys are ignored):
  - `saved` (`table`, required): The addon's account-wide saved table.
  - `changed` (`function()`, default `nil`): Called once on the next update after any settings change, including changes synced from another addon's saved copy. It is also called on the next update when an addon registers, is released, or changes scope. If a callback changes settings during an update, `changed()` runs on the next update. Errors go to `geterrorhandler` and other callbacks still run.
- **Snapshot (`Get()`)**: Returns one flat copy with `point`, `x`, `y`, `rows`, `scale`, `opacity`, `textOpacity`, and `iconOpacity` filled with defaults (`"TOP"`, `0`, `-140`, `3`, `1`, `1`, `1`, and `iconOpacity` following `textOpacity` until set), `grow` and `color` present only when chosen by the player, `displays`, `categories`, `order` (array of standard category IDs), `sources` (`{[id] = {title, icon, scope, defaultCategory, readOnly, temporary, category, muted, maximum, detached, locked, rows?, grow?, scale?, opacity?, textOpacity?, iconOpacity?, color?}}`, where `readOnly` means only `detached`, `locked`, own-group place, and own-group look fields cannot change; `temporary` is `true` for a temporary source with `detached = nil`, else `nil`), and `readOnly` (`boolean`). Addon settings pages should hide their own-place control when `temporary` is `true`. Saved display and category values that a setter would refuse are left out.
- **Write, move, and reset methods**:
  - `SetLook(fields)`: Changes only the given shared look fields (`false` clears a field; `nil` keeps it): `point`, `x`, `y`, `rows` (integer `1..20`), `grow` (`"up"` | `"down"`), `scale` (`0.25..2.5`), `opacity` (`0..1`), `textOpacity` (`0..1`), `iconOpacity` (`0..1`; icons follow the text until set), `color` (`{r, g, b}` in `0..1`). Giving only some of `point`, `x`, `y` keeps the other saved ones and fills any missing one from the default place.
  - `SetDisplay(displayId, fields?)`: Creates or updates only the given fields of display `displayId` (`title` and `locked` plus the `SetLook` fields; `false` clears a field), or removes the whole display when `fields` is `nil`. A display shows 3 notices at once until it gets its own `rows` (1 to 20) and never follows the shared stack's `rows`. Giving only some of `point`, `x`, `y` keeps the other saved ones and fills any missing one from a free place; `{point = false, x = false, y = false}` gives the display a new free place.
  - `SetCategory(category, fields?)`: Updates only the given fields of category `category` (`display`, `muted`, `maximum`; `false` clears `display`/`maximum` or turns off `muted`), or clears the whole entry when `fields` is `nil`.
  - `SetAddon(sourceId, fields)`: Updates only the given fields on a registered source (`category`, `muted`, `maximum` account-wide; `detached`, `locked` (`true` or `false`), `point`, `x`, `y` (all three, or all three `false` for a new free place), `rows`, `grow`, `scale` (`0.25..2.5`), `opacity`, `textOpacity`, `iconOpacity`, and `color` for the addon's own group in its active scope; `false` clears a field or turns off `muted`/`detached`/`locked`). An addon in its own group shows 3 notices at once until it gets its own `rows` (1 to 20) and never follows the shared stack's `rows`. A move of a locked place returns `nil, "locked"` and changes nothing; incomplete `point`, `x`, `y` values return `nil, "point"`. Updating only `category`, `muted`, or `maximum` works even when the source's saved settings are read-only; passing `detached`, `locked`, `point`/`x`/`y`, or own-group look fields there returns `nil, "version"` or `nil, "protected"` and changes nothing. Passing `detached = true` for a temporary source returns `nil, "temporary"` and keeps any saved detached choice.
  - `Move(displayId?)`: Shows one draggable sample notice that marks the first notice for the shared stack (`nil`) or `displayId`. Done and Cancel buttons sit next to it, and its text says whether other notices stack up or down from there. Done saves the place measured from `"TOP"` or `"BOTTOM"`, whichever is nearer. `Move` on a locked display returns `nil, "locked"`. Combat, removing the display, releasing the handle, or a newer library copy cancels the move without saving.
  - `MoveAddon(sourceId)`: Starts a move of that addon's own group and returns `true`, or `nil` plus `"addon"`, `"shared"` (the addon is in the shared stack), `"locked"`, `"combat"`, `"busy"`, `"protected"`, `"version"`, or `"released"`.
  - `SampleAddon(sourceId)`: Shows LTT's sample where the notices of that addon go and returns what `Send` returns, or `nil` plus `"addon"`, `"muted"`, `"protected"`, or `"released"`.
  - `Reset()`: Removes displays, clears each category's `display` choice, and rejoins registered detached addons. Keeps mutes, maximums, the shared look, and each addon's own place.
  - `OpenSettings()`: Opens the same `Shared notices` window as a source's `OpenSettings()` and returns `true`, or `nil, "released"` if the handle was released. An addon that sends no notices can use it.
  - `Release()`: Ends the handle and cancels any move it started without saving. Safe to call twice.
- **Returns & controller**: `{Get(), SetLook(fields), SetDisplay(displayId, fields?), SetCategory(category, fields?), SetAddon(sourceId, fields), Move(displayId?), MoveAddon(sourceId), SampleAddon(sourceId), Reset(), OpenSettings(), Release()}` (`NoticeSettings` returns `handle, "version"` when `saved.notices` was written by a newer library — ignoring other settings while still comparing `muted` and `maximum` in `shared.addons` and `shared.categories` and copying them to writable copies when newer — or `handle, "protected"` when the game hides `saved.notices` or its version, leaving the handle read-only so write methods, `Move`, `MoveAddon`, and `Reset` return `nil, "version"` or `nil, "protected"`; `Get` returns the snapshot or `nil, "released"`; write methods, `Move`, `MoveAddon`, `Reset`, and `OpenSettings` return `true` or `nil, reason`; `SampleAddon` returns what `Send` returns or `nil, reason`; `Release` returns `true`).
- **Common reasons**: `id`, `saved`, `changed`, `registered`, `protected`, `released`, `version`, `display`, `category`, `addon`, `fields`, `combat`, `busy`, `locked`, `shared`, `muted`, `temporary`, plus invalid field names (`title`, `point`, `x`, `y`, `rows`, `grow`, `scale`, `opacity`, `textOpacity`, `iconOpacity`, `color`, `muted`, `maximum`, `detached`).

---

## `RegisterMessages(id)`
*Since minor 21*

Registers an addon on the shared message bus between addons. Notices are for the player; messages are for other addons and show nothing on screen. They are two separate buses. An addon sends, shares, and answers only under its own `id`, so two addons cannot clash. Older library copies do not have it, so check `lib.RegisterMessages` first. Messages arrive in the same frame, in one order for all listeners, including in combat. A message sent by a listener waits for its turn. Every addon gets its own copy of plain data. Minor 21 is not published yet.

- **Arguments**:
  - `id` (`string`, required): Addon folder name. `"*"` returns `nil, "id"`; `"LibThatThat"` or an already registered `id` returns `nil, "registered"`.
- **Methods**:
  - `Send(topic, value?)`: Sends an event (`kind = "event"`). Only addons listening now hear it. Returns `true`, `false, "full"` (more than 1000 waiting messages), or `nil, reason` (`"released"`, `"protected"`, `"topic"`, `"value"`, or `"depth"` after 16 chained messages).
  - `Share(topic, value?)`: Shares a value (`kind = "state"`) that stays true until the next `Share`. An addon that loads later can read it with `Read`. `Share(topic, nil)` clears it. Returns `true`, `false, "full"`, or `nil, reason` (`"released"`, `"protected"`, `"topic"`, `"value"`, or `"depth"`).
  - `Read(from, topic)`: Returns a copy of the value `from` shares now, or `nil, "none"` (or `nil` plus `"released"`, `"protected"`, `"topic"`, `"from"`).
  - `Listen(from, topic, callback)`: Registers `callback(value, info)` where `info` is `{topic, from, kind = "event" | "state"}`. `from = "*"` listens to every other addon. It hears only what comes after it joined, so read the current value with `Read` after `Listen`. Errors go to `geterrorhandler` and other listeners still run. Returns `{Release()}` (`Release` returns `true` and is safe to call twice), or `nil, reason`.
  - `Answer(topic, callback)`: Registers `callback(question, info)` (`info = {topic, from, kind = "question"}`) that returns one value at once (returning `nil` means no answer to this question and reports `"none"`). One answer per topic per addon, else `nil, "registered"`. Returns `{Release()}` (`Release` returns `true` and is safe to call twice), or `nil, reason`.
  - `Ask(from, topic, question?)`: Asks `from` and returns `true, answer` at once, or `nil` plus `"none"` (its `Answer` callback returned `nil` — no answer to this question), `"nobody"` (missing, not loaded yet, or no answer for this topic), `"error"` (its callback failed; errors also go to `geterrorhandler`), `"depth"` (8 questions inside each other), `"value"`, `"protected"`, `"released"`, `"topic"`, or `"from"`. No answer never means `"no"`.
  - `AskAll(topic, question?)`: Asks every other addon that answers `topic`. Returns two tables keyed by addon `id`: `answers` and `failed` (`failed` holds `"none"` when an `Answer` callback returns `nil`, or `"error"`, `"depth"`, `"value"`, or `"protected"`, and never `"nobody"`), or `nil, reason` (`"released"`, `"protected"`, `"topic"`, `"value"`).
  - `Release()`: Ends everything for this addon. Its shared values are cleared and listeners hear `nil`. Returns `true` and is safe to call twice.
- **Values, limits & rules**:
  - Values are plain data: `nil`, strings, numbers, booleans, and tables of these (no functions, frames, metatables, table keys, loops, or protected values). Tables support at least 8 levels and 1000 entries.
  - Limits (16 chained messages, 1000 waiting messages, 8 nested questions, 8 table levels, 1000 entries) can grow later, never shrink.
  - Document each topic and its fields, only add fields (a break needs a new topic name), accept unknown fields, do not rely on listener order, keep callbacks quick, check combat before touching protected frames, choose a safe default when nobody answers, send no unapproved player data, and treat `id`s as names rather than proof of identity.
- **Returns & controller**: `{Send(topic, value?), Share(topic, value?), Read(from, topic), Listen(from, topic, callback), Answer(topic, callback), Ask(from, topic, question?), AskAll(topic, question?), Release()}`.
- **Common reasons**: `id`, `registered`, `protected`, `released`, `topic`, `from`, `value`, `callback`, `none`, `nobody`, `error`, `depth`, `full`.

---

## `NewToastStack(parent, width, capacity)`
*Since minor 3 · `color` & `scale` since minor 6*

Creates a stateless stacked toast renderer (`width >= 120`, integer `capacity >= 1`) suited for live queues, settings previews, and `NewMove` placeholders.

- **Arguments**: `parent` (required frame), `width` (`number >= 120`), `capacity` (integer `>= 1`).
- **Render arguments (`Render(items, background, text, icon, style?)`)**:
  - `items`: Array (length `<= capacity`) of `{text or title, subtitle?, icon?, accent?}`. Pass `{}` to clear.
  - `background`, `text`, `icon`: Normalized opacities in `0..1`.
  - `style`: Optional `{scale? (>= 0.001, width/scale >= 60), color? ({r, g, b}), accent? ({r, g, b}), titleFont?, subtitleFont?, titleColor? ({r, g, b}), subtitleColor? ({r, g, b})}`.
- **Returns & controller**: `{rows, height, SetWidth(width), Render(items, background, text, icon, style?)}`.
- **Common reasons**: `stack`, `width`, `style`, `item`.

---

## `NewSoundPicker(parent, options)`
*Since minor 10*

Creates a sound cue and optional audio-channel selector with an explicit Play test button and inline disabled/muted/failure feedback.

- **Options (`options`)** (unknown keys are ignored):
  - `get` (`function(key)`, required): Reads `"sound"` and (when `channels` is set) `"channel"`.
  - `set` (`function(key, id)`, required): Writes `"sound"` or `"channel"`.
  - `play` (`function(soundID, channel)`, required): Plays the selected sound; return `false, localizedReason` on playback failure.
  - `sounds` (`table[]` | `function()`, default `{}`): Array or getter returning `{id, title, silent?, disabledReason?}[]`.
  - `channels` (`table[]`, default `nil`): Optional `{id, title, disabledReason?}[]` for a volume-channel dropdown.
  - `channel` (`string`, default `nil`): Fixed channel passed to `play` and `muted` when `channels` is omitted.
  - `muted` (`function(channel)`, default `nil`): Returns a reason string when the channel is muted.
  - `disabled` (`function()`, default `nil`): Returns a reason string or `true` when sound selection is disabled.
  - `scope` (`function()`, default `nil`): Scope token guarding Play and dropdown clicks.
  - `reflow` (`function()`, default `nil`): Called after state or height changes.
  - `strings` (`table`, default English fallbacks): Optional localized keys `{sound, channel, play, empty, missing, silent, missingChannel, failed, disabled}`.
- **Returns & controller**: `{frame, sound, channel?, button, play, reason, Refresh(width?)}` (`Refresh` requires `width >= 64` and returns height).
- **Common reasons**: `sound`, `width`.

---

## `NewNotificationPreview(parent, options)`
*Since minor 6 · `appearance(sample)` since minor 10 · `showAudio` / `previewTitle` / `previewWidth` / `actions` since minor 17*

Creates an alert settings panel combining a live `NewToastStack` sample preview, optional sample switcher, optional `NewSoundPicker`, and preview/custom action buttons.

- **Options (`options`)** (unknown keys are ignored):
  - `samples` (`table[]`, required): Nonempty array of toast items `{id, title, text?, subtitle?, icon?, accent?}`. Shows a sample dropdown when `#samples > 1`.
  - `sounds` (`table[]` | `function()`, required): Sound list or getter passed to `NewSoundPicker` (when table, must be empty or valid entries).
  - `get` (`function(key)`, required): Reads `"enabled"`, `"sound"`, and (if `channels`) `"channel"`.
  - `set` (`function(key, value)`, required): Writes `"enabled"`, `"sound"`, or `"channel"`.
  - `play` (`function(soundID, channel)`, required): Sound test callback forwarded to `NewSoundPicker`.
  - `preview` (`function(sample)`, required): Called when the Preview button is clicked.
  - `showAudio` (`boolean`, default `true`): Pass `false` to omit the enable checkbox and `NewSoundPicker`.
  - `channels` (`table[]`, default `nil`) & `channel` (`string`, default `nil`) & `muted` (`function(channel)`, default `nil`): Forwarded to `NewSoundPicker`.
  - `appearance` (`function(sample)`, default `{}`): Returns toast style table `{background?, text?, icon?, scale?, color?, accent?, titleFont?, subtitleFont?, titleColor?, subtitleColor?}`.
  - `previewTitle` (`string`, default `nil`): Wraps the toast preview in a framed preview stage with this caption.
  - `previewWidth` (`number`, default full width, `>= 120`): Caps preview toast width (scaled by `style.scale`).
  - `actions` (`table[]`, default `nil`): Additional action buttons `{title, run, disabled?}` placed alongside the Preview button.
  - `reflow` (`function()`, default `nil`): Called when child audio rows change height.
  - `scope` (`function()`, default `nil`): Scope token forwarded to rows, sound picker, and buttons.
  - `strings` (`table`, default English fallbacks): Localized labels `{sample, enabled, muted, preview}` plus `NewSoundPicker` strings.
- **Returns & controller**: `{frame, rows, stack, preview, actions, audio?, play?, Refresh(width?)}` (`Refresh` returns height).
- **Common reasons**: `notifications`, `actions`, `style`, `width`, `stack`, `item`.

---

## `NewActionMenu(parent, options)`
*Since minor 6 · `keepOpen` since minor 15 · `SetOpacity` since minor 17 · `options.rgb` since minor 18 · `options.style` since minor 20*

Creates a screen-clamped, scrollable popup menu mounted on `UIParent` (`FULLSCREEN_DIALOG` strata) with arrow-key, Enter/Space, and Escape navigation outside combat.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `parent` (required frame; hiding `parent` closes the menu).
  - `options` (`table`, optional, since minor 18):
    - `rgb` (`{r, g, b}`, default inherits nearest owner's `popupRgb`, else `{0.055, 0.059, 0.067}`): Backdrop color (`0..1`). Wins over any ancestor `popupRgb`. Read when the menu is created. Default look is unchanged when absent. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
    - `style` (`table` | `string`, default inherits from `parent`, since minor 20): Style table or built-in theme id (such as `"frostguard"`) for this menu. Use this when `parent` is `UIParent`. An explicit `rgb` wins over `style`. An invalid `style` returns `nil, "style"` and creates no frame.
- **Open arguments (`Open(anchor, entries, callback, width?, keepOpen?, restore?)`)**:
  - `anchor` (visible frame), `entries` (nonempty array of `{id, title, section?, mark? ("radio" | "check"), checked? (boolean | function(id)), disabledReason? (string | boolean | function(id))}`), `callback` (`function(id)`), `width` (`number >= 1`, clamped to `[160, screenWidth - 12]`, default `220`), `keepOpen` (`boolean`, keeps menu open and re-renders after click), `restore` (`function()`, called on Escape).
- **Returns & controller**: `{frame, buttons, scroll, Open(...), Close(), SetOpacity(background, text, icon, edge)}`.
- **Common reasons**: `parent`, `options`, `rgb`, `style`, `hidden`, `restore`, `menu`, `section`, `opacity`.

---

## `NewTutorial(parent, width, steps, strings, onStep, onClose, options)`
*Since minor 4 · `options` and the tip in front of its window since minor 22*

Creates an anchored step-by-step tutorial callout with a mouse-transparent highlight outline around each step's target frame.

- **Arguments & `strings`**:
  - `parent` (required frame), `width` (`number >= 300`).
  - `steps` (`table[]`, required, nonempty): `{id (unique), target (frame/region with GetPoint), title, text, side? ("LEFT" | "RIGHT" | "TOP" | "BOTTOM", default "BOTTOM"), action? (boolean; hides Next until host calls Advance(id))}`.
  - `strings` (`table`, required; unknown keys ignored): Required nonempty labels `back`, `skip`, `next`, `finish`.
  - `onStep` (`function(stepID, index)`, default `nil`), `onClose` (`function(completed, stepID)`, default `nil`).
  - `options` (`table`, optional; unknown keys ignored): `endOnHide` (`boolean`, default `false`) ends the tour, as `Skip()` does, when `parent` or the target of the current step hides. `onClose` runs once.
- **Layer**: The tip stays in front of the window that holds the target and behind questions.
- **Returns & controller**: `{frame, buttons = {skip, back, next}, Start(), Back(), Next(), Skip(), Advance(id)}`.
- **Common reasons**: `tutorial`, `step`, plus missing `strings` key names (`back`, `skip`, `next`, `finish`).
