## API

Signatures from issues #110 and #135:

```text
source, reason = lib.RegisterNotices(id, {title, icon?, category?, saved, scope?, valid?, notify?, temporary?, private?})
ok, reason = source.Send({type, key?, title, detail?, image?, urgency?, duration?, sound?, category?, origin?, temporary?, private?})
source.Cancel(key?)
source.SetScope(scope)
source.SetEnabled(enabled)
source.Migrate(old)
source.OpenSettings()
source.Release()

listener, reason = lib.ObserveNotices(id, callback)
listener.Release()

settings, reason = lib.NoticeSettings(id, {saved, changed?})
settings.Get()
settings.SetLook(fields)
settings.SetDisplay(displayId, fields?)
settings.SetCategory(category, fields?)
settings.SetAddon(sourceId, fields)
settings.Move(displayId?)
settings.Reset()
settings.OpenSettings()
settings.Release()
```

Every return value and failure reason (items marked `(proposed)` are not named in issue #110 or #135):

| Call | Value | Reason | Meaning |
| --- | --- | --- | --- |
| `lib.RegisterNotices` | `source` | `nil` | Source registered and active. |
| `lib.RegisterNotices` | `source` | `"version"` (proposed) | Registered, but `saved.notices` comes from a newer schema, so LTT writes nothing and ignores other settings, while still comparing `muted` and `maximum` in `shared.addons` and `shared.categories` with `shared.rules` and copying them to every writable copy when newer. |
| `lib.RegisterNotices` | `source` | `"protected"` | Registered in read-only mode because the game hides `saved.notices` or its version, so LTT uses defaults for the session and writes nothing. |
| `lib.RegisterNotices` | `nil` | `"id"` (proposed) | `id` is missing or not a string. |
| `lib.RegisterNotices` | `nil` | `"saved"` (proposed) | `saved` is missing or not a table. |
| `lib.RegisterNotices` | `nil` | `"title"` (proposed) | `title` is missing or not a string. |
| `lib.RegisterNotices` | `nil` | `"icon"`, `"category"`, `"scope"`, `"valid"`, `"notify"`, `"temporary"`, `"private"` (proposed) | Optional field is present with an invalid type or blank string. Unknown `category` names are not rejected. |
| `lib.RegisterNotices` | `nil` | `"registered"` | A live source with that `id` already exists, or `id` is the reserved `"LibThatThat"`. |
| `source.Send` | `true` | `nil` | Notice accepted for scheduling or updated in place. |
| `source.Send` | `true` | `"muted"` | Source, `origin` addon, or category is muted by the player; nothing shows or plays, LTT records a `"muted"` event, and returning `true` keeps callers from showing a fallback message. |
| `source.Send` | `false` | `"disabled"` (proposed) | Source is currently off. |
| `source.Send` | `false` | `"full"` (proposed) | Source already holds 20 active notices and no lower-priority notice could be dropped (a lower-priority waiting notice is dropped first, or a shown one only for an `"emergency"`). |
| `source.Send` | `nil` | `"released"` | Handle was released. |
| `source.Send` | `nil` | `"type"` | `type` is missing or invalid, or a keyed repeat used a different `type`. |
| `source.Send` | `nil` | `"title"` (proposed) | `title` is missing or not a string. |
| `source.Send` | `nil` | `"urgency"` (proposed) | `urgency` is not one of the five known levels. |
| `source.Send` | `nil` | `"key"`, `"detail"`, `"image"`, `"duration"`, `"sound"`, `"category"`, `"origin"`, `"temporary"`, `"private"` (proposed) | Optional field is present with an invalid type or value, or a keyed repeat changed `temporary` or `private`. Unknown `category` names are not rejected. |
| `source.Send` | `nil` | `"protected"` | One or more notice values are marked as protected by the game (including `category`, `sound`, and `origin` `id` and `title`). |
| `source.Cancel` | `true` | `nil` | Matching notice or all notices for the source cancelled. |
| `source.Cancel` | `nil` | `"released"` | Handle was released. |
| `source.SetScope` | `true` | `nil` | Active notices cancelled and new scope loaded. |
| `source.SetScope` | `nil` | `"released"` | Handle was released. |
| `source.SetEnabled` | `true` | `nil` | Source enabled state updated (cancels active notices when set to `false`). |
| `source.SetEnabled` | `nil` | `"released"` | Handle was released. |
| `source.Migrate` | `true` | `nil` | Scope marked migrated; old place (`{point, x, y, locked?}`) saved if provided and no player choice exists. |
| `source.Migrate` | `false` | `"migrated"` | This scope was already migrated. |
| `source.Migrate` | `nil` | `"released"` | Handle was released. |
| `source.Migrate` | `nil` | `"version"` | `saved.notices` comes from a newer library. |
| `source.Migrate` | `nil` | `"protected"` | `old`, a field of `old`, or `saved.notices` (or its version) is marked as protected by the game. |
| `source.Migrate` | `nil` | `"place"` | `old` is not `nil` and not a table. |
| `source.Migrate` | `nil` | field name | Name of the first bad field in `old` (`"point"`, `"x"`, `"y"`, or `"locked"`). |
| `source.OpenSettings` | `true` | `nil` | Shared notice control panel opened. |
| `source.OpenSettings` | `nil` | `"released"` | Handle was released. |
| `source.Release` | `true` | `nil` | Source released and writes stopped; safe to call twice. |
| `lib.ObserveNotices` | `listener` | `nil` | Listener registered; stored session events arrive on the next update. |
| `lib.ObserveNotices` | `nil` | `"id"` (proposed) | `id` is missing or not a string. |
| `lib.ObserveNotices` | `nil` | `"callback"` (proposed) | `callback` is missing or not a function. |
| `lib.ObserveNotices` | `nil` | `"registered"` | A live listener with that `id` already exists, or `id` is the reserved `"LibThatThat"`. |
| `listener.Release` | `true` | `nil` | Listener removed; safe to call twice. |
| `lib.NoticeSettings` | `settings` | `nil` | Settings handle registered and active. |
| `lib.NoticeSettings` | `settings` | `"version"` | Registered in read-only mode because `saved.notices` comes from a newer schema (`readOnly` is `true`). |
| `lib.NoticeSettings` | `settings` | `"protected"` | Registered in read-only mode because the game hides `saved.notices` or its version (`readOnly` is `true`). |
| `lib.NoticeSettings` | `nil` | `"protected"` | `id`, `options`, `saved`, or `changed` is marked as protected by the game. |
| `lib.NoticeSettings` | `nil` | `"id"` | `id` is missing or not a string. |
| `lib.NoticeSettings` | `nil` | `"saved"` | `saved` is missing or not a table. |
| `lib.NoticeSettings` | `nil` | `"changed"` | Optional `changed` field is present and not a function. |
| `lib.NoticeSettings` | `nil` | `"registered"` | A live settings handle with that `id` already exists, or `id` is the reserved `"LibThatThat"`. |
| `settings.Get` | `table` | `nil` | Flat copy: `point`, `x`, `y`, `rows`, `scale`, `opacity` with defaults (`TOP`, `0`, `-140`, `3`, `1`, `1`), `grow` and `color` only when chosen by the player, `displays`, `categories`, `order`, `sources` and `readOnly`. |
| `settings.Get` | `nil` | `"released"` | Handle was released. |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Reset` | `true` | `nil` | Setting updated and synced to registered sources and settings handles. |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Reset` | `nil` | `"version"` | `readOnly` is `true` because a newer library wrote the settings (or, for `SetAddon` with `detached`, that source's saved table is from a newer library). |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Reset` | `nil` | `"released"` | Handle was released. |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Reset` | `nil` | `"protected"` | `readOnly` is `true` because the game hides the saved version, or target ID, `fields`, a field value, or (for `SetAddon` with `detached`) `source.saved.notices` is marked as protected by the game. |
| `settings.SetDisplay`, `SetCategory`, `SetAddon` | `nil` | `"display"`, `"category"`, `"addon"` | Target ID is invalid (or, for `SetAddon`, that source is not registered). |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon` | `nil` | `"fields"` | `fields` is not a table (or `nil` for `SetLook` or `SetAddon`). |
| `settings.SetLook`, `SetDisplay`, `SetCategory`, `SetAddon` | `nil` | field name | Name of the first invalid field in `fields`. |
| `settings.SetAddon` | `nil` | `"temporary"` | `detached = true` was passed for a temporary source. |
| `settings.Move` | `true` | `nil` | Move preview started with one draggable sample notice and Done / Cancel buttons. |
| `settings.Move` | `nil` | `"combat"` | Move cannot start during combat. |
| `settings.Move` | `nil` | `"display"` | Named `displayId` is invalid or does not exist. |
| `settings.Move` | `nil` | `"busy"` | Another move is already active. |
| `settings.Move` | `nil` | `"protected"` | `displayId` is protected, or `readOnly` is `true` because the game hides the saved version. |
| `settings.Move` | `nil` | `"version"` | `readOnly` is `true` because a newer library wrote the settings. |
| `settings.Move` | `nil` | `"released"` | Handle was released. |
| `settings.OpenSettings` | `true` | `nil` | Shared notice control panel opened. |
| `settings.OpenSettings` | `nil` | `"released"` | Handle was released. |
| `settings.Release` | `true` | `nil` | Handle ended and any move it started is cancelled without saving; safe to call twice. |

### Maximum level, mute and notice record

- **Maximum level**: A player's maximum level for a source, its `origin` addon (`origin.id` matching `RegisterNotices`), or its category lowers a notice and never hides it. The lowest maximum wins, so notices sent on behalf of another addon follow what the player chose for that addon. A notice above the winning maximum counts as that level for order, combat waiting, look and sound. A maximum never raises a notice. The default is no maximum.
- **Mute**: Mute is a separate account-wide player choice for each addon (`shared.addons[id].muted`) and each category (`shared.categories[category].muted`). Mute by the source, the `origin` addon, or the category mutes the notice. When muted, nothing shows and nothing plays, LTT records a `"muted"` event, and `source.Send` returns `true, "muted"` — because muting is a player choice rather than a failure, so addons must not show a fallback message.
- **Queue eviction at 20 active notices**: When a source already holds 20 active notices, a more important notice replaces the least important waiting one (reporting `"skipped"`, or `"expired"` if it already showed), and only an `emergency` can also end a shown one; otherwise `Send` returns `false, "full"`. This keeps important alerts from being dropped behind a burst of lower-priority notices.
- **Record fields and private notices**: Each notice record stores the lowered level in `urgency`, the addon's own level in `requested`, the resolved `category` (an unknown category stays in the record as sent), and `temporary` / `private` (`true` or `nil`). When `Send` passes `origin = {id, title}`, the record also stores `origin` and `originTitle`, while `source` stays the addon that called `Send`. `private = true` on `RegisterNotices` (which `Send` with `private = false` cannot undo) or on `Send` lets sensitive notices show and play sound normally while keeping them out of Recent notices and signaling listeners not to save, repeat, or send them anywhere (LTT cannot enforce this on other addons).
- **Callback errors and listener rules**: Errors in `notify`, `valid`, `changed`, or an `ObserveNotices` callback go to `geterrorhandler()` so addon bugs stay visible to players without stopping other callbacks or the bus; a failing `valid` callback counts as no. Listeners must accept unknown event names and record fields, not rely on listener call order, expect stored events to arrive on the next update (not inside `ObserveNotices`), not save a notice `id` or `sequence` as a lasting identity, respect `temporary` and `private` (do not save them, and do not repeat or send `private` records), and treat each record as a private copy.

### Timing and layout

- **Reading time**: Default reading time depends on urgency: `very_low` 2 seconds, `low` 2.5, `normal` 2.95, `high` 3.35, and `emergency` 3.7. Each level adds less time than the level before it. The addon may still pass `duration`, capped at 15 seconds. These times are starting values for the owner to test.
- **Fade-out**: After the reading time, every notice fades out for 0.4 seconds. The fade is added to the reading time and never shortens it.
- **Repeats**: A repeat does not change the remaining time.
- **Rows**: `saved.notices.shared.rows`, and `rows` in a display entry, is a whole number from 1 to 20 for how many notices show at once. The default is 3, a display without `rows` uses the shared value, and LTT shows fewer when the screen has no room. A detached addon still shows one. When fewer rows fit, the least urgent and newest shown notices go back to waiting and return without a sound or a second `"shown"` event.
- **Placement and growth**: The most urgent notice is always at the saved place, and the other notices follow from it in the direction the stack grows. When the stack grows up, the most urgent notice is at the bottom; when it grows down, it is at the top. `saved.notices.shared.grow`, and `grow` in a display entry, can be `"up"` or `"down"`. A display without `grow` uses the shared value. Without it, or with any other value, LTT picks the direction (up in the lower half of the screen, down in the upper half) and keeps the same urgency order from the saved place. Only a stack that would leave the screen moves from the saved place, and only as far as needed to stay on the screen.

### Sound

The addon passes the player's chosen sound with each notice:

```text
sound = {id = soundKitID, channel = "Master"}
sound = {file = path, channel = "SFX"}
```

No `sound` field means silence. LTT plays at most one sound per update across all displays and never substitutes another sound. Hosts keep resolving their own saved sound choices.

### Emergency bursts

Order, urgency, combat waiting and emergency rules apply inside each display. Only a new emergency replaces a notice, only in its first update, and never one that first appeared in that same update. A waiting notice that a repeat raises to emergency counts as new. It gets one chance to replace a notice, in its first update as an emergency. A notice that already appeared, stepped aside and later becomes an emergency waits for a free place. Four emergencies in one update show three at the default 3 rows, and the fourth waits.

### Combat

Combat waiting applies inside each display. A `low` or `very_low` notice on screen steps aside when the game reports combat start, even when combat ends before the next update. It waits, keeps its remaining time, and is checked again after combat. When it returns, it follows the normal order, including fairness between sources, with no sound or second `shown` event. Only a notice that an emergency replaced goes before others of its level.

## Categories

The standard category order is `combat`, `group`, `loot`, `money`, `quests`, `world`, `skills`, `supplies`, `addons`, then `other`.

- The category comes from the player's choice for the addon (`saved.notices.shared.addons[id].category`), then `Send`, then `RegisterNotices`, then `other`. Storing it in `shared.addons` keeps the player's addon category consistent across profiles.
- An unknown category stays in the record as sent. It follows `other` for each choice (`display`, `muted`, `maximum`) that it does not have itself. `Send` does not reject a notice for an unknown category; a protected value still returns `nil, "protected"`.
- An addon that the player detached keeps its own place (`"own:<source id>"`) and still shows one notice at a time. Category mute and maximum still apply to it.
- Otherwise, a notice goes to the display named in its category's saved entry (`"display:<display id>"`). A separate display holds up to its configured `rows` (1 to 20, falling back to `shared.rows`, default 3; fewer when the screen has no room) like the shared stack.
- A missing display falls back to `"shared"` (the shared stack).
- A repeat with the same key stays in the display where the notice started.
- A notice that has already appeared returns to the same display while that display exists, even if its category moved.
- Mute by the addon choice or the category mutes the notice. The lower maximum wins.
- Without MissedThat, players see no category choices. Saved displays keep working, and the LTT control panel shows a `Put everything in one stack` button only when separate displays exist or an addon is in its own place.

## Settings handle

```lua
settings, reason = lib.NoticeSettings(id, {saved, changed?})
```

| Call | Result |
| --- | --- |
| `Get()` | One flat copy: `point`, `x`, `y`, `rows`, `scale`, `opacity` with defaults (`TOP`, `0`, `-140`, `3`, `1`, `1`), `grow` and `color` only when the player chose them, `displays`, `categories`, `order` (category IDs), `sources` (`{[id] = {title, icon, scope, defaultCategory, readOnly, temporary, category, muted, maximum, detached}}`) and `readOnly` |
| `SetLook(fields)` | Changes shared `point`, `x`, `y`, `rows`, `grow`, `scale` (`0.25` to `2.5`), `opacity` and `color` |
| `SetDisplay(displayId, fields or nil)` | Creates, changes (`title` plus the `SetLook` fields) or removes a display |
| `SetCategory(category, fields or nil)` | Changes (`display`, `muted`, `maximum`) or clears a category |
| `SetAddon(sourceId, fields)` | Changes `category`, `muted`, `maximum` (account-wide), and `detached`, `locked`, `point`/`x`/`y` (all three, or all three `false` for a new free place), `rows`, `grow`, `scale`, `opacity`, `textOpacity`, `iconOpacity`, and `color` for a registered source's own group. Returns `nil, "locked"` when moving a locked place, `nil, "point"` for incomplete coordinates, and `nil, "temporary"` for `detached = true` on a temporary source |
| `Move(displayId or nil)` | Shows one draggable sample notice at the place of the first notice, with Done and Cancel buttons next to it. `nil` means the shared stack. Does not use `NewMove`, because the bus has one simple move at a time |
| `MoveAddon(sourceId)` | Starts a move of that addon's own group and returns `true`, or `nil` plus `"addon"`, `"shared"`, `"locked"`, `"combat"`, `"busy"`, `"protected"`, `"version"` or `"released"` |
| `SampleAddon(sourceId)` | Shows LTT's sample where the notices of that addon go and returns what `Send` returns, or `nil` plus `"addon"`, `"muted"`, `"protected"` or `"released"` |
| `Reset()` | Removes displays and each category's display choice, and rejoins detached addons that are registered now. Keeps mutes, maximums, the shared look and each addon's own place |
| `OpenSettings()` | Opens the same `Shared notices` window as `source.OpenSettings()` (returns `true` or `nil, "released"`), so addons that send no notices can open it too |
| `Release()` | Ends the handle and cancels any move that it started without saving |

- `SetLook`, `SetDisplay`, `SetCategory`, and `SetAddon` change only the fields they are given (`false` clears a field back to its default, or means off for `muted` and `detached`; `nil` fields stay as they are; a copy from `Get()` is still accepted; unknown saved fields are kept), so single-field edits do not clobber other fields. Passing `nil` for `fields` to `SetDisplay(id)` or `SetCategory(id)` still removes or clears the whole entry. With only some of `point`, `x`, `y`, `SetLook` and `SetDisplay` keep the other saved ones and fill any missing one from the default place (shared stack) or a free place (display).
- The caller chooses `displayId`, a stable string.
- A new display without a place gets one clear of the shared stack, other displays and detached addons, trying the screen edges too, when the screen has room, and it is saved. A detached addon without its own place also starts clear.
- New settings take effect at once for shown and waiting notices, including changes synced from another addon's saved copy. A mute ends active notices: listeners hear `"muted"` if a notice never showed, or `"cancelled"` if it already showed. A `"waited"` event can come before `"muted"`. A new maximum changes their level.
- The sample notice marks the first notice and says whether other notices stack up or down from there. The player drags it to move the stack. Done saves the place, measured from `"TOP"` or `"BOTTOM"` of the screen, whichever is nearer. Combat, removing the display, releasing the handle or a newer library copy cancels the move without saving.
- A display uses the shared `rows`, `grow`, `scale`, `opacity` and `color` unless it has its own.
- `changed()` runs once on the next update after any settings change, including changes from another addon's saved copy. If a callback changes settings during an update, `changed()` runs on the next update.
- When a newer library wrote the settings or the game hides the saved version, `readOnly` is `true`, `NoticeSettings` returns `handle, "version"` or `handle, "protected"`, and every change on that handle returns `nil, "version"` or `nil, "protected"`. On a writable handle, `sources[id].readOnly` means only own-group fields (`detached`, `locked`, `point`/`x`/`y`, and own-group look fields) cannot change: `SetAddon` with only `category`, `muted`, or `maximum` works because those live in `shared.addons`, while passing own-group fields returns `nil, "version"` or `nil, "protected"` and changes nothing.
- A source registered with `temporary = true` never has its own place. Its notices follow their category display or the shared stack. `Get().sources[id].temporary` is `true` (`nil` otherwise) and its `detached` is `nil`. LTT ignores a saved detached choice without deleting it, and applies it again if the addon registers without `temporary`. `SetAddon` with `detached = true` returns `nil, "temporary"`. Addon settings pages should hide their own-place control when `temporary` is `true`.
- The settings handle ID `"LibThatThat"` is reserved for LTT's `Shared notices` window opened by `OpenSettings()`; `NoticeSettings("LibThatThat", ...)` returns `nil, "registered"`.
- Failure reasons: `"released"`, `"version"`, `"protected"`, `"display"` / `"category"` / `"addon"` for a bad ID (or an unregistered source), `"fields"` when `fields` is not a table, `"temporary"` for `SetAddon` with `detached = true` on a temporary source, or the name of the first bad field. `Move` also returns `"combat"`, `"display"` and `"busy"`.

## Control panel (`source.OpenSettings` / `settings.OpenSettings`)

- Any joined addon or `NoticeSettings` handle opens one shared `NewWindow` titled `Shared notices`, built with `NewForm` (not `NewAppearanceEditor`). It returns `true`, or `nil, "released"` if the handle was released.
- Shared controls: how many show (`1` to `20`), direction (`Up or down, by position`, `Up`, `Down`), size (`25%` to `250%`), background color, background opacity (`0%` to `100%`), text opacity (`0%` to `100%`), icon opacity (`0%` to `100%`), `Move`, `Reset position`, and `Put everything in one stack` (visible only when separate displays exist or a writable addon is in its own place). It has no category choices.
- Per registered addon: highest level, `Mute`, `Show in its own place`, `Lock position` (visible when in its own place), `Move` (visible when in its own place), and `Reset position` (visible when in its own place). A temporary source shows only highest level and `Mute`, with no `Show in its own place` checkbox. A locked place cannot be moved until the player turns off `Lock position` in the `Shared notices` window. Moving an addon uses the bus's own simple draggable sample preview (not `NewMove`); dropping it on the shared stack joins it again and keeps its remembered own place.
- Recent notices: the last 10 non-private notices of this session, including muted ones and ones that were not shown.
- Its internal handle uses the reserved ID `"LibThatThat"` and stays alive when the window closes, so closing the window does not cancel a move. Changing scope, releasing the source, or combat cancels an active move without saving. A newer library copy closes the window (`lib.notices.panel`).

## Shared state

The bus lives on `lib.notices = lib.notices or {}`. The field names below are **proposed** because shared state names become permanent once released under the minor 19 compatibility contract.

| Field | Proposed shape | Purpose |
| --- | --- | --- |
| `impl` | table of functions | Functions of the newest copy, called by every handle, frame script and timer. |
| `frame` | Frame | Single shared event and `OnUpdate` frame for scheduling and combat state. |
| `root` | Frame | Frame that holds the drawn notices. Default place is top center, 140 below the top edge. A newer copy hides it and draws its own. |
| `sources` | `{[id] = registration}` | Live registered notice sources. |
| `shown` | `{[place] = list}` | Notices currently displayed at each place (`"shared"`, `"display:<display id>"` or `"own:<source id>"`). Each `"display:<display id>"` holds up to its configured `rows` (1 to 20, falling back to `shared.rows`, default 3; fewer when the screen has no room) like the shared stack; each detached `"own:<source id>"` holds one. |
| `waiting` | list | Queued, replaced and combat-held notices. |
| `served` | `{[place] = {[level] = sourceId}}` | Last source served for each place (`"shared"`, `"display:<display id>"` or `"own:<source id>"`) and urgency level. |
| `events` | list of the last 100 records | Session event buffer for late listeners. |
| `pending` | list | Events not yet delivered to live listeners and source callbacks. |
| `listeners` | `{[id] = listener}` | Live history listeners. |
| `handles` | `{[id] = handle}` | Live notice settings handles. |
| `move` | table or `nil` | The one unfinished move preview, or `nil`. |
| `panel` | window view or `nil` | The open `Shared notices` window view, or `nil`. A newer copy closes it and clears the field. |
| `settings` | table | Winning shared settings copy for the session. |
| `dirty` | boolean | Something changed since the last drawing. |
| `nextNotice` | integer | Rising session ID for notices. |
| `nextEvent` | integer | Rising `sequence` number for session events. |
| `nextArrival` | integer | Rising arrival counter for fair ordering. |
| `delivered` | integer | Sequence number of the last event sent to listeners. |

A handle holds only its registration table (and its released state) and dispatches every call through `bus.impl`. Old copies keep reading these fields, so later versions only add fields and never remove or rename them. Events caused by a listener or `notify` callback go out on the next update, so a callback cannot loop. Events caused by a `valid` callback go out in the same update, in order. Listeners hear one event at a time. Live listeners get every event, even when more than 100 arrive in one update. Only the stored history in `events` is limited to 100. A new listener hears stored events only up to `delivered`, on the next update (not inside `ObserveNotices`), so the caller has its handle first. Newer events reach it with everyone else on the next update, and a listener that joins during delivery hears the rest of that batch with everyone else.

## Saved settings

Each addon passes an account-wide `saved` table. All settings are account-wide, and `version` stays `1`. LTT writes only under `saved.notices`:

```lua
saved.notices = {
  version = 1,
  shared = {
    point, x, y, rows, grow, scale, opacity, color, changed, revision, writer,
    rules = {changed, revision, writer},
    displays = {[displayId] = {title, point, x, y, rows, grow, scale, opacity, color}},
    categories = {[category] = {display, muted, maximum}},
    addons = {[sourceId] = {category, muted, maximum}},
  },
  scopes = {[scope] = {own = {point, x, y}, detached, locked, migrated}},
}
```

Per-addon `category`, `muted`, and `maximum` live in `shared.addons[id]` so player rules apply in every profile and sync across addons, while per-profile placement (`detached`, `own`, `locked`, `migrated`) stays in `scopes`.

Winner rule:
1. A stamp must have a finite `changed`, a finite `revision` and a non-empty `writer`, or that copy never wins. Joining the bus does not create a stamp. Only a player change does.
2. Highest `changed` wins.
3. If `changed` is equal, highest `revision` wins.
4. If `revision` is also equal, highest `writer` (handle `id`) wins.

Rules:
- `revision` is one more than the winning `revision` (not the highest `revision` seen). `writer` is the handle `id`.
- Mutes and maximums have their own stamp, `shared.rules = {changed, revision, writer}`, and win or lose apart from the rest (look, displays, categories' `display`, addon `category`). Without `shared.rules`, the main stamp counts for both.
- LTT compares copies on every registration, including late ones, and copies the winning `shared` table (keeping its stamp) and winning mutes and maximums (keeping `shared.rules`) to every registered source and settings handle. It never merges the rest of `shared`, so a removed display cannot return from an old copy.
- A player change creates a new main stamp (`changed` never goes down, `revision` is one more than the winning revision, `writer` is the handle `id`) and writes to every registered source and settings handle at once. `SetCategory` and `SetAddon` (`category`, `muted`, `maximum`) stamp `shared.rules` too; `SetLook`, `SetDisplay`, `Move` and `Reset` leave `shared.rules` alone.
- A display uses the shared `rows`, `grow`, `scale`, `opacity` and `color` unless it has its own.
- `Release` stops writes to that source's table.
- LTT keeps unknown fields, reads the saved `version` again before each write (because an addon can load another profile), and never writes over a newer `version` — ignoring its other settings, while still comparing `muted` and `maximum` in its `shared.addons` and `shared.categories` with `shared.rules` and copying them to every writable copy when newer (so an older copy does not silently drop player mutes or limits).
- LTT saves the place the player chose, never the place after fitting it to the screen.
- If the game hides a saved setting, LTT uses the default for it and keeps going.

### Worked example 1: Equal changed values
- Addon A (`id = "AttuneEndgame"`) registers with `changed = 1700000100, revision = 4, writer = "AttuneEndgame"`.
- Addon B (`id = "KeepThat"`) registers with `changed = 1700000100, revision = 4, writer = "KeepThat"`.
- Both `changed` and `revision` tie. `"KeepThat" > "AttuneEndgame"`, so Addon B's copy wins regardless of load order.
- LTT copies Addon B's `shared` table, keeping `changed = 1700000100, revision = 4, writer = "KeepThat"`, into Addon A's `saved.notices.shared`.
- If instead Addon A had `revision = 5`, Addon A would win on `revision` before `writer` is checked.

### Worked example 2: Disabled addon returns with an old copy
- Addon A and Addon B both hold `changed = 1700000100, revision = 3, writer = "KeepThat"`.
- The player disables Addon B and moves the shared stack. Addon A writes `changed = 1700000500, revision = 4, writer = "AttuneEndgame"`.
- Later the player re-enables Addon B. On login, Addon B registers first with revision 3; LTT starts with revision 3.
- Addon A then registers with revision 4. LTT compares the two copies, picks Addon A's revision 4 as the winner, updates `lib.notices.settings`, and overwrites Addon B's `saved.notices.shared` with revision 4 (keeping its stamp).
- If Addon A registers first and Addon B registers second, the same comparison picks Addon A and updates Addon B on registration.

## Migration

Rule for all addons: read raw saved values before applying defaults. Place a frame exactly as the addon does today, then use `CapturePosition(frame, UIParent, "TOP")` to store screen units and call `source.Migrate(old)` once per scope (`old` is `nil` when not moved or locked, else `{point, x, y, locked?}`). A choice the player already made wins. `source.Migrate` returns `true`, `false, "migrated"` when this scope is done, or `nil` plus `"released"`, `"version"`, `"protected"`, `"place"`, or the first bad field (`"point"`, `"x"`, `"y"`, `"locked"`).

Consequence of shared look: old per-addon scale and opacity no longer apply to joined or detached standard notices, because the shared look (or a separate display's own look) replaces them. LTT leaves the old values saved so an addon can go back.

### KeepThat
Storage: AceDB profile. Fields: `toast` (default `false`), `toastPosition` `{point, x, y}` (default `TOP 0 -140`), `toastLocked` (default `false`), `toastScale` (default `1`), `toastSound` (default `"auction"`), `toastSoundChannel` (default `"Master"`). AceDB omits values equal to their default, so a missing or default position means not moved. `toastLocked = true` means detached and locked, even at the default place.

| Case | Raw saved input | Expected result |
| --- | --- | --- |
| Not moved | `toast = true`, `toastPosition = nil` (or `TOP 0 -140`), `toastLocked = nil` | Enabled, joins shared stack (`detached = false`, `locked = false`), sound `"auction"` on `"Master"`. |
| Moved | `toast = true`, `toastPosition = {point = "CENTER", x = 120, y = -80}`, `toastLocked = nil` | Enabled, `detached = true`, `locked = false`, `own` captured from `CENTER 120 -80`, Rejoin available. |
| Locked at default | `toast = true`, `toastPosition = nil`, `toastLocked = true` | Enabled, `detached = true`, `locked = true`, `own` captured from `TOP 0 -140`. |
| Turned off | `toast = nil` or `toast = false` | Stays off (`SetEnabled(false)`). |
| Silent sound | `toast = true`, `toastSound = "none"` (or silent value) | Enabled, joins or stays detached per position/lock, keeps silence with no substitute sound. |

### Don't Do That
Storage: AceDB profile. Fields: `alerts` (default `true`), `alert.banner` (default `true`), `alert.style` (`"toast"` or `"warning"`; profiles older than that choice were set to `"warning"` once), `alert.sound` (default `"raidwarning"`), `alert.channel` (default `"Master"`), `toast.point` `{point, relPoint, x, y}` (absent until moved, default `TOP 0 -288`), `toast.scale`, `toast.bgAlpha`, `toast.textAlpha`. Sound with banner off stays with the addon.

| Case | Raw saved input | Expected result |
| --- | --- | --- |
| Not moved | `alerts = nil`, `alert.banner = nil`, `alert.style = "toast"` (or new install default), `toast.point = nil` | Enabled, joins shared stack (`detached = false`), sound `"raidwarning"` on `"Master"`. |
| Moved | `alerts = true`, `alert.banner = true`, `alert.style = "toast"`, `toast.point = {point = "TOP", relPoint = "TOP", x = -100, y = -200}` | Enabled, `detached = true`, `own` captured from saved `toast.point`, Rejoin available. |
| Turned off (alerts) | `alerts = false` | Stays off (`SetEnabled(false)`). |
| Turned off (banner only) | `alerts = true`, `alert.banner = false` | Visual notice off (`SetEnabled(false)`); sound without banner stays with Don't Do That. |
| Warning style | `alert.style = "warning"` (including older profiles set to `"warning"`) | Keeps Warning style and does not join the shared stack until warnings are supported. |
| Silent sound | `alert.style = "toast"`, `alert.sound = "none"` (or silent value) | Keeps silence with no substitute sound. |

### Closest Vendor
Storage: saved per character with named profiles; `ClosestVendorDB` is account-wide and holds `saved.notices`. Fields: `cfg.autoNotice` (default `true`), `cfg.notificationStyle` (`"toast"` or `"warning"`; existing users without a choice were set to `"warning"`), `cfg.remindSound` (default `"whisper"`), `cfg.toastScale`, `cfg.toastAlpha`, `cfg.toastTextAlpha`, `toast` `{point, relPoint, x, y}` (no `y` means not moved, default `TOP 0 -200`).

| Case | Raw saved input | Expected result |
| --- | --- | --- |
| Not moved | `cfg.autoNotice = nil`, `cfg.notificationStyle = "toast"` (or new install default), `toast = nil` or `toast.y = nil` | Enabled, joins shared stack (`detached = false`), sound `"whisper"`. |
| Moved | `cfg.autoNotice = true`, `cfg.notificationStyle = "toast"`, `toast = {point = "TOP", relPoint = "TOP", x = 80, y = -160}` | Enabled, `detached = true`, `own` captured from saved `toast`, Rejoin available. |
| Turned off | `cfg.autoNotice = false` | Stays off (`SetEnabled(false)`). |
| Warning style | `cfg.notificationStyle = "warning"` (or existing profile without a saved choice) | Keeps Warning style and does not join the shared stack until warnings are supported. |
| Silent sound | `cfg.notificationStyle = "toast"`, `cfg.remindSound = "none"` (or silent value) | Keeps silence with no substitute sound. |

### Attune Endgame
Storage: AceDB profile. Fields: `toast` (default `true`). Fixed place `TOP 0 -150`, no saved position, no notice sound. It always joins unless turned off.

| Case | Raw saved input | Expected result |
| --- | --- | --- |
| Not moved | `toast = nil` or `toast = true` | Enabled, joins shared stack (`detached = false`), no notice sound. |
| Turned off | `toast = false` | Stays off (`SetEnabled(false)`). |

## Upgrade scenarios

| Name | Older state | Action | Expected result | Planted fault |
| --- | --- | --- | --- | --- |
| Older handle after upgrade | Older copy registered a source and returned a handle. | Newer copy loads; addon calls `Send` on the older handle. | Call dispatches through `bus.impl` and runs newer code. | Capture old functions directly in the handle closure instead of calling `bus.impl`. |
| Notice on screen | Older copy is showing a notice with 3 seconds left. | Newer copy loads and updates the bus. | Notice stays on screen with its remaining 3 seconds and expires on time. | Reset `lib.notices.shown` or restart display duration on takeover. |
| Notice waiting | Older copy holds a waiting notice behind a full stack. | Newer copy loads; one shown notice expires. | Waiting notice appears in its original order with no loss. | Clear `lib.notices.waiting` during takeover. |
| Replaced emergency waiting | Older copy holds a notice replaced by an emergency, with 2 seconds left. | Newer copy loads; emergency expires. | Replaced notice returns ahead of same-level notices with 2 seconds left, no sound and no second `shown` event. | Drop the replaced flag or emit a second `shown` event and sound on return. |
| Combat waiting | Older copy holds a `low` notice during combat. | Newer copy loads during combat; combat then ends. | Newer copy rechecks the held notice (`valid`, scope, enabled, muted, maximum) and shows, mutes, or cancels it properly. | Lose combat state or fail to reattach the event handler on `lib.notices.frame`. |
| Listener not replayed | Older copy delivered events 1..5 to a listener. | Newer copy loads and event 6 occurs. | Listener receives only event 6 and does not receive 1..5 again. | Re-deliver `lib.notices.events` to existing listeners on takeover. |
| Late listener | Older copy recorded events 1..5 before upgrade. | Newer copy loads; a new listener calls `ObserveNotices`. | Late listener receives events 1..5 on the next update, oldest first, then later events in order. | Clear `lib.notices.events` on takeover. |
| Sound not repeated | Older copy already played the sound for a shown notice. | Newer copy loads while that notice is still on screen. | No sound plays during takeover. | Re-render active notices through the sound-playing path on takeover. |
| Equal or older copy loads | Newer copy already owns `lib.notices`. | Equal or older minor loads afterward. | LibStub skips loading the equal or older minor; `lib.notices.impl` and live state remain unchanged. There is no `bus.minor` field: a later copy recognises older state by missing fields. | Overwrite `bus.impl` when an older or equal copy runs. |
| Released handle | Older copy registered and released a handle; newer copy registers the same `id`. | Caller invokes `Send` or `Cancel` on the old released handle. | Returns `nil, "released"` and leaves the new registration untouched. | Look up `bus.sources[id]` without checking the handle's registration identity. |
| Shared settings with equal clocks | Older copy registered Addon A with `changed = T, revision = 2, writer = "A"`. | Newer copy loads; Addon B registers with `changed = T, revision = 2, writer = "B"`. | `"B"` wins deterministically and syncs to Addon A with stamp intact. | Break ties by load order instead of `revision` then `writer`. |
| Both load orders | Older copy loads before newer copy, and newer copy loads before older copy. | Run registration, send, combat wait and settings sync in both orders. | Both load orders produce identical notice order, events and winning settings. | Initialize `lib.notices` by resetting fields when loaded first vs second. |
| Candidate to next minor | First minor with the bus holds live sources, notices and listeners. | Next minor loads on top of the candidate minor. | All live state, handles and saved settings carry forward cleanly. | Rename or drop a field in `lib.notices` between the two minors. |

## Messages between addons

**Decision**: Addon-to-addon messaging uses a separate bus (`lib.messages`) instead of `lib.notices`. A message between addons shows nothing on screen and must not follow notice mutes, combat waiting, notice limits, or notice history. Handles dispatch through `lib.messages.impl` so handles from older copies run newer code.

```text
peer, reason = lib.RegisterMessages(id)
ok, reason = peer.Send(topic, value?)
ok, reason = peer.Share(topic, value?)
value, reason = peer.Read(from, topic)
listener, reason = peer.Listen(from, topic, callback)
listener.Release()
answerer, reason = peer.Answer(topic, callback)
answerer.Release()
ok, answerOrReason = peer.Ask(from, topic, question?)
answers, failed = peer.AskAll(topic, question?)
peer.Release()
```

When an `Answer` callback returns `nil` (it has no answer to this question), `Ask` returns `nil, "none"` and `AskAll` records `"none"` in `failed` for that addon. `AskAll`'s `failed` table never contains `"nobody"` because it only asks addons that currently answer `topic`.

## Live test

The owner decided on 2026-12-26 that `!LTTLatest` and `LTTPrior` always stay clean. A separate temporary addon, `LTTNoticesDemo`, built by `python3 tests/demo.py`, carries the test sources and the listener:

- `LTTNoticesDemo` registers three test sources, each with its own `id`. They send every urgency level, keyed repeats, long text and a burst. Keep them off until the tester starts them.
- Each test source uses its own saved table so shared position and detached state can be checked across `/reload` and login.
- `LTTNoticesDemo` registers a history listener that lists received events in order.
- `!LTTLatest` and `LTTPrior` still run the live upgrade check. After that check, remove `LTTPrior`, keep `!LTTLatest`, and install the pilot addon that joins.
- Test on both Classic Era and WoW Forever before a release. Addons that have not joined keep their current notices, so `!LTTLatest` alone does not move them.

## Open points

- **Starting durations and queue limit**: Confirm starting reading times (`very_low` 2 seconds, `low` 2.5, `normal` 2.95, `high` 3.35, `emergency` 3.7, `duration` capped at 15), 0.4-second fade-out added after reading time, and 20 notices per source (shown and waiting together) during the interactive mockup and pilot.
