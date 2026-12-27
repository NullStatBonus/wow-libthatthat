## ADDED Requirements

### Requirement: Source registration and identity
`lib.RegisterNotices(id, options)` SHALL register a notice source with a caller-supplied unique, stable string `id` and SHALL never guess the sender. A second live registration for the same `id` SHALL return `nil, "registered"`. Invalid required arguments SHALL return `nil` and a reason. Unknown options SHALL be ignored. When `saved.notices` is from a newer library or hidden by the game, it SHALL return `source, "version"` or `source, "protected"` and write nothing.

#### Scenario: Register a source and reject a duplicate ID
- **WHEN** an addon calls `lib.RegisterNotices("KeepThat", options)` and another caller registers `"KeepThat"` while the first handle is still live
- **THEN** the first call returns a live source handle and the second call returns `nil, "registered"`

### Requirement: Source scope and enabled state
`SetScope(scope)` SHALL cancel that source's active notices before loading the new scope settings. `SetEnabled(false)` SHALL cancel that source's active notices without affecting other sources.

#### Scenario: Change scope or disable a source
- **WHEN** a live source has shown or waiting notices and calls `SetScope("Raid")` or `SetEnabled(false)`
- **THEN** LTT cancels only that source's notices and leaves notices from other sources untouched

### Requirement: Notice input validation
`source.Send(notice)` SHALL require a stable, untranslated `type` and a string `title`. It SHALL default `urgency` to `normal` and ignore unknown options. It SHALL NOT reject a notice for an unknown `category`. It SHALL return `true` when accepted, and `nil, reason` for bad input or a value the game marks as protected (`nil, "protected"`), including `category`, `sound`, and `origin` `id` and `title`.

#### Scenario: Accept valid input and reject protected or invalid input
- **WHEN** a source sends a valid notice and later sends a notice with a protected value or missing title
- **THEN** the valid send returns `true`, the protected value returns `nil, "protected"`, and the missing title returns `nil, "title"`

### Requirement: Dropping notices on rules or full queues
`source.Send` SHALL return `false, "disabled"` when disabled and `true, "muted"` when muted (not a failure). A source SHALL hold up to 20 active notices; a more important notice SHALL replace the least important waiting one (`"skipped"`, or `"expired"` if already shown), and only an `emergency` MAY end a shown one; otherwise `Send` SHALL return `false, "full"`.

#### Scenario: Drop a notice when disabled or muted
- **WHEN** a source is disabled or muted (by addon, `origin` addon, or category choice) and calls `source.Send`
- **THEN** a disabled source returns `false, "disabled"`, a muted source returns `true, "muted"` (so callers do not show a fallback message), and neither queues a notice

#### Scenario: Make room or drop when a source holds 20 active notices
- **WHEN** a source already holds 20 active notices and sends another notice
- **THEN** a more important notice drops the least important waiting one (reporting `"skipped"`, or `"expired"` if it already showed), only an `emergency` can also end a shown one when no lower waiting notice exists, and otherwise `source.Send` returns `false, "full"`

### Requirement: Cancelling notices
`source.Cancel(key)` SHALL cancel one matching notice and free its key. `source.Cancel()` SHALL cancel all notices of that registration.

#### Scenario: Cancel one keyed notice or all notices for a source
- **WHEN** a source calls `source.Cancel("item-1")` on a keyed notice, and later calls `source.Cancel()` with more notices active
- **THEN** the first call cancels only `"item-1"` and frees its key, and the second call cancels all remaining notices of that registration

### Requirement: Keys and in-place repeats
A notice `key` SHALL belong to one registration and scope, so two addons can share a key safely. A repeat with an active `key` SHALL keep the notice ID, arrival order and remaining time, replace content, increment `count`, re-rank if waiting and not replay the sound. A repeat with a different `type` SHALL return `nil, "type"`. Expiry, skip and cancel SHALL free the key.

#### Scenario: Update a keyed notice in place
- **WHEN** a source sends two notices with the same `key` and `type` while the first is shown or waiting
- **THEN** LTT updates the existing notice content, increments `count`, keeps its ID, arrival order and remaining time, and does not replay its sound

#### Scenario: Reject a repeat with a different type
- **WHEN** a source sends a notice with an active `key` and a different `type`
- **THEN** `source.Send` returns `nil, "type"` and leaves the active notice unchanged

### Requirement: Five urgency levels and source maximum
The bus SHALL support five urgency levels in ascending order: `very_low`, `low`, `normal`, `high` and `emergency`. A source maximum level SHALL lower notices above it, never hide or raise them, and default to none. A lowered notice SHALL use the maximum for order, combat waiting, look and sound. Its record SHALL store the lowered level in `urgency` and the addon's level in `requested`.

#### Scenario: Lower a notice above the source maximum
- **WHEN** a source has maximum `low` and sends a `high` notice during combat
- **THEN** LTT treats the notice as `low` for order, combat waiting, look and sound, and records `urgency = "low"` and `requested = "high"`

#### Scenario: Never raise a notice below the source maximum
- **WHEN** a source has maximum `high` and sends a `low` notice
- **THEN** LTT keeps the notice at `low` and records `urgency = "low"` and `requested = "low"`

### Requirement: Reading time and fade-out
Default reading time SHALL depend on urgency: `very_low` 2 seconds, `low` 2.5, `normal` 2.95, `high` 3.35 and `emergency` 3.7 (starting values for owner testing). An addon MAY pass `duration`, capped at 15 seconds. After reading time, every notice SHALL fade out for 0.4 seconds; the fade SHALL add to reading time and never shorten it. A repeat SHALL NOT change the remaining time.

#### Scenario: Apply urgency reading time, duration cap and additive fade
- **WHEN** notices are sent at each urgency without `duration` and another notice passes `duration = 25`
- **THEN** default reading times are 2, 2.5, 2.95, 3.35 and 3.7 seconds, the explicit `duration` caps at 15 seconds, and each notice fades out for 0.4 seconds after its full reading time

#### Scenario: Keep remaining time on a keyed repeat
- **WHEN** an active keyed notice receives a repeat while shown or waiting
- **THEN** its remaining time does not change

### Requirement: Per-source mute
The player SHALL be able to mute each source independently from its maximum level, stored account-wide in `shared.addons[id].muted` for every scope. While muted, LTT SHALL show nothing, play no sound, record a `"muted"` session event and return `true, "muted"` from `source.Send`.

#### Scenario: Mute a source
- **WHEN** the player mutes a source (stored in `shared.addons[id].muted`) and the addon calls `source.Send` in any scope
- **THEN** nothing shows, no sound plays, LTT records a `"muted"` event with `requested` preserved, and `source.Send` returns `true, "muted"`

### Requirement: Original sender
`source.Send` SHALL accept an optional `origin = {id, title}` table, storing `origin` and `originTitle` while keeping `source` as the caller, and returning `nil, "protected"` on protected fields. The notice SHALL also obey the player's mute and maximum for `origin.id`, with the lowest maximum winning.

#### Scenario: Record original sender separately from caller
- **WHEN** an addon calls `source.Send` with `origin = {id = "Helper", title = "Helper Addon"}` (using the `id` that addon uses with `RegisterNotices`)
- **THEN** the notice record stores `origin = "Helper"` and `originTitle = "Helper Addon"` while `source` stays the addon that called `Send`

#### Scenario: Obey origin addon mute and lowest maximum
- **WHEN** an addon sends a `high` notice with `origin = {id = "Helper", title = "Helper"}` while `"Helper"` is muted or has maximum `low`
- **THEN** muting `"Helper"` mutes the notice (`true, "muted"`), and `"Helper"`'s maximum lowers it to the lowest maximum across source, `origin`, and category

#### Scenario: Reject a protected origin field
- **WHEN** an addon calls `source.Send` with a protected `origin.id` or `origin.title`
- **THEN** `source.Send` returns `nil, "protected"` and queues no notice

### Requirement: Standard notice categories
LTT SHALL define standard categories in order: `combat`, `group`, `loot`, `money`, `quests`, `world`, `skills`, `supplies`, `addons`, then `other`.

#### Scenario: Provide standard categories in fixed order
- **WHEN** LTT provides the standard notice categories
- **THEN** they appear in order: `combat`, `group`, `loot`, `money`, `quests`, `world`, `skills`, `supplies`, `addons`, then `other`

### Requirement: Notice category precedence
A notice's category SHALL come from the player's choice for the addon (`saved.notices.shared.addons[id].category`), then `Send`, then `RegisterNotices`, then `other`.

#### Scenario: Resolve category by precedence
- **WHEN** an addon registers with category `"world"`, sends a notice with category `"loot"`, and the player sets the addon's category to `"quests"`
- **THEN** the notice uses `"quests"`; without the player choice it uses `"loot"`; without `Send.category` it uses `"world"`; without any category it uses `"other"`

### Requirement: Unknown and protected notice categories
An unknown category SHALL stay in the record as sent, SHALL NOT reject the notice, and SHALL follow `other` for each choice (`display`, `muted`, `maximum`) it does not have itself. A protected `category` value SHALL return `nil, "protected"`.

#### Scenario: Keep an unknown category in the record
- **WHEN** a source sends a notice with category `"custom_events"` that has no saved entry (or only some of `display`, `muted`, `maximum`) in `shared.categories`
- **THEN** LTT accepts the notice, stores `"custom_events"` in the record, and applies `"other"` for each choice `"custom_events"` does not have itself

#### Scenario: Reject a protected category value
- **WHEN** a source sends a notice with a protected `category` value
- **THEN** `source.Send` returns `nil, "protected"` and queues no notice

### Requirement: Category mute and maximum
`shared.categories[category]` SHALL store `{display, muted, maximum}`. Mute by the addon (`shared.addons[id].muted`), the `origin` addon, or the category SHALL mute the notice. When multiple maximums apply, the lowest SHALL win. Category mute and maximum SHALL still apply when detached.

#### Scenario: Mute a notice through its category
- **WHEN** a category is muted and an unmuted or detached addon sends a notice in that category
- **THEN** nothing shows, no sound plays, LTT records a `"muted"` event, and `source.Send` returns `true, "muted"`

#### Scenario: Apply the lower maximum between addon and category
- **WHEN** a detached addon has maximum `high`, its category has maximum `low`, and the addon sends a `high` notice
- **THEN** LTT lowers the notice to `low` for order, combat waiting, look and sound, and records `urgency = "low"` and `requested = "high"`

### Requirement: Fair ordering within a place
For each place (the shared stack, a separate display, or a detached source), LTT SHALL collect sends until its next update and fill free slots from the highest level down. Within a level, LTT SHALL pick the earliest notice from a source other than the last source served at that place and level. Order, urgency, combat waiting and emergency rules SHALL apply inside each display.

#### Scenario: Order by urgency and alternate sources within a level
- **WHEN** sources send `A1`, `A2` and `B1` at `normal` urgency in one update while a `high` notice also arrives
- **THEN** LTT shows the `high` notice first and orders the `normal` notices as `A1`, `B1`, `A2`

#### Scenario: Apply ordering and combat rules inside each display
- **WHEN** two separate displays each receive notices and combat starts
- **THEN** each display orders its own notices, enforces its own emergency replacement and holds its own `low` and `very_low` notices during combat

### Requirement: Very low urgency behavior
A `very_low` notice SHALL show only when its place is empty and no higher-level notice waits. Otherwise LTT SHALL skip it and record a `skipped` event in session history. When a higher-level notice arrives while a `very_low` notice is shown, the `very_low` notice SHALL expire first and SHALL NOT return to waiting. A shown notice lowered to `very_low` by a repeat SHALL expire if other notices share its place.

#### Scenario: Skip very_low when the place is not empty
- **WHEN** a `very_low` notice arrives while another notice is shown or a higher notice waits at that place
- **THEN** LTT skips the `very_low` notice and records it in session history

#### Scenario: Expire shown very_low when a higher notice arrives
- **WHEN** a `very_low` notice is shown and a `normal` notice arrives for the same place
- **THEN** the `very_low` notice expires first, does not return to waiting, and the `normal` notice takes the place

#### Scenario: Expire a shown notice lowered to very_low by a repeat
- **WHEN** two notices share a place and a repeat lowers one of them to `very_low`
- **THEN** that notice expires on the next update and does not return to waiting

### Requirement: Emergency replacement
When a place is full, only a new `emergency` SHALL replace one shown notice, at most once, picking the lowest level then oldest shown. A waiting notice raised to `emergency` by a repeat SHALL count as new in its first update as an emergency. A notice that already appeared SHALL wait for a free place. Only a replaced notice SHALL go first in its level, keeping its time and returning with no sound or second `shown` event.

#### Scenario: Replace the lowest oldest notice once
- **WHEN** the shared stack is full with `low`, `normal` and `high` notices and an `emergency` arrives
- **THEN** the `emergency` replaces the `low` notice, and the replaced `low` notice waits with its remaining time and returns later without a sound or a second `shown` event

#### Scenario: Prevent replacement thrashing on four emergencies
- **WHEN** three `emergency` notices fill the stack and a fourth `emergency` arrives later
- **THEN** the fourth replaces the emergency shown longest, once; the replaced one waits first in its level with its remaining time, does not replace another notice, and returns without a sound or a second `shown` event when a place frees

#### Scenario: Four emergencies arrive in one update
- **WHEN** four `emergency` notices arrive in one update for an empty stack at the default 3 rows
- **THEN** three show and the fourth waits without replacing one

#### Scenario: Waiting notice raised to emergency replaces once
- **WHEN** a waiting notice is raised to `emergency` by a repeat while the place is full
- **THEN** it counts as new and gets one chance to replace a shown notice in its first update as an emergency

#### Scenario: Returning notice upgraded to emergency waits
- **WHEN** a notice already appeared, stepped aside, later becomes an `emergency`, and the place is full
- **THEN** it waits for a free place instead of replacing a shown notice

### Requirement: Combat waiting and post-combat recheck
In combat, `low` and `very_low` notices SHALL wait without losing time. Shown ones SHALL step aside and return in normal order, with source fairness and no sound or second `shown` event. After combat, LTT SHALL recheck source, scope, enabled, mute, maximum and `valid`. A protected `valid` answer SHALL count as no. Failed ones SHALL end (`"muted"` if muted and never shown, else `"cancelled"`) unless `valid` sent newer content for that key.

#### Scenario: Hold low notices in combat and recheck after combat
- **WHEN** a `low` notice arrives in combat and the source's `valid(record)` returns `false` when combat ends
- **THEN** LTT cancels that held notice after combat without showing it and orders any remaining valid held notices normally

#### Scenario: Step aside a shown low notice when combat starts
- **WHEN** a `low` or `very_low` notice is on screen when combat starts and passes recheck after combat
- **THEN** it steps aside, waits with its remaining time, and returns after combat in normal order with source fairness, no sound and no second `shown` event

#### Scenario: Keep newer content from valid and reject protected answers
- **WHEN** `valid(record)` sends newer content for the same key and returns `false`, or returns a protected value for another held notice
- **THEN** LTT keeps the newer content for the updated key and cancels the notice whose `valid` answer was protected

### Requirement: One sound per update
An addon SHALL pass the player's chosen sound on each notice as `sound = {id = number, channel = string}` or `sound = {file = path, channel = string}`, while hosts keep resolving their own saved sound choices. Omitting `sound` SHALL mean silence. LTT SHALL play at most one sound per update across all displays from the highest newly shown level and SHALL never substitute another sound.

#### Scenario: Play one sound for a multi-notice update
- **WHEN** a `normal` notice on one display and a `high` notice on another display both appear in the same update with `sound` tables set
- **THEN** LTT plays only the `high` notice's sound (`id` or `file`) on its given `channel`

#### Scenario: Keep omitted, silent and muted sounds silent
- **WHEN** a notice omits `sound`, targets a muted channel, or passes an unavailable `id` or `file`
- **THEN** LTT plays no sound and does not fall back to another sound

### Requirement: Standard notice layout and shared look
Every standard notice SHALL render at 280 by 56 whether attached, in a separate display or detached. It SHALL show a one-line title, up to two lines of detail with ellipsis truncation, an optional 32 by 32 left image, and the shared scale, opacity and background unless its separate display overrides scale, opacity or color. It SHALL have no buttons, pass clicks through and omit the sender's name.

#### Scenario: Keep uniform geometry with or without an image
- **WHEN** one notice includes a 32 by 32 image and another omits the image with long translated text
- **THEN** both notices render at 280 by 56, truncate overflow with an ellipsis, pass clicks through, omit the sender's name and stay on screen

### Requirement: Urgency cues and design roles
A side bar SHALL show urgency by both color and thickness, and `emergency` SHALL also show a full border. Every new color, font, texture and main size SHALL have a design role in `docs/design-contract.json`.

#### Scenario: Show urgency cues with contract design roles
- **WHEN** LTT renders notices at different urgency levels including `emergency`
- **THEN** each notice shows its urgency through side bar color and thickness, `emergency` adds a full border, and every new visual token uses a role in `docs/design-contract.json`

### Requirement: Separate display storage and look
`shared.displays` SHALL store caller-chosen stable string display IDs with `{title, point, x, y, rows, grow, scale, opacity, color}`. A display SHALL use the shared `rows`, `grow`, `scale`, `opacity` and `color` unless it has its own. A separate display (`"display:<display id>"`) SHALL show up to its configured `rows` (1 to 20, default 3 via `shared.rows`, fewer when the screen has no room).

#### Scenario: Route a category to a separate display and inherit shared look
- **WHEN** a category points to display `"raid"` with its own `scale` and no `rows`, `grow` or `color`, and a joined source sends a notice in that category
- **THEN** the notice renders in `"display:raid"` using `"raid"`'s `scale` and the shared `rows`, `grow`, `opacity` and `color`

### Requirement: Missing display fallback
A missing display SHALL fall back to the shared stack.

#### Scenario: Fall back to the shared stack when a display is missing
- **WHEN** a category points to a display ID that does not exist in `shared.displays`
- **THEN** LTT shows the notice in the shared stack

### Requirement: Keyed repeat display stickiness
A repeat with the same key SHALL stay in the display where the notice started.

#### Scenario: Keep a keyed repeat in its starting display
- **WHEN** a notice with `key = "boss-1"` starts in `"display:raid"` and the category moves to another display before a repeat arrives with `key = "boss-1"`
- **THEN** the repeat updates in place inside `"display:raid"`

### Requirement: Initial placement of a new display
A new display without a place SHALL receive and save a place clear of the shared stack, other displays and detached addons (trying the screen edges too) when the screen has room. A detached addon without its own place SHALL also start clear.

#### Scenario: Place a new display clear of existing displays
- **WHEN** a new separate display has no saved place and the screen has room
- **THEN** LTT places it clear of the shared stack and other displays and saves that place

### Requirement: Shared stack, separate display and detached slot limits
Every joined source SHALL use its category's saved display when one exists, or the shared stack by default. `saved.notices.shared.rows` and display `rows` SHALL be a whole number from 1 to 20 (default 3); a display without `rows` SHALL use `shared.rows`, and LTT SHALL show fewer when the screen has no room. Each detached addon SHALL still show one notice at a time.

#### Scenario: Enforce row limits, screen fit and single-slot detached places
- **WHEN** `shared.rows` is set to 5, a separate display sets `rows = 2`, another omits `rows`, and a detached source receives two notices
- **THEN** the shared stack and the display without `rows` show up to 5 notices (fewer when the screen has no room), the 2-row display shows up to 2, and the detached source shows one at a time

### Requirement: Stack placement and growth direction
The most urgent notice SHALL always sit at the saved place, with other notices following in the growth direction (bottom when growing up, top when growing down), even when LTT picks the direction. `saved.notices.shared.grow` and display `grow` SHALL accept `"up"` or `"down"` (omitted display `grow` uses shared); otherwise it SHALL grow up in the lower half and down in the upper half. Only a stack that would leave the screen SHALL move from the saved place.

#### Scenario: Keep most urgent notice at the saved place in both growth directions
- **WHEN** a stack shows notices of different urgencies while growing down (upper half or `grow = "down"`), while growing up (lower half or `grow = "up"`), or near a screen edge
- **THEN** the most urgent notice sits at the saved place (at the top when growing down and at the bottom when growing up), less urgent notices follow in the growth direction, and the stack moves from the saved place only if it would leave the screen

#### Scenario: Override growth direction with grow and fall back on other values
- **WHEN** `shared.grow` is `"up"` for a stack in the upper half, a separate display sets `grow = "down"`, another omits `grow`, and later `shared.grow` is set to an unknown value
- **THEN** the shared stack and the display without `grow` stack upward, the display with `"down"` stacks downward, the unknown `shared.grow` falls back to screen-half growth, and each stack moves only as far as needed to stay on screen

### Requirement: Detaching, moving and rejoining places
The player SHALL be able to detach, move via a simple draggable preview, reset and rejoin a source by toggle, by dropping it on the shared stack, or for all at once. A rejoined source SHALL remember its own place and keep it when its category changes. Closing the settings window SHALL NOT cancel a move; combat, scope change or source release SHALL cancel it without saving. Saved custom places SHALL stay even if they overlap.

#### Scenario: Detach, move, rejoin and remember place
- **WHEN** the player detaches a source, moves its preview, commits the move, rejoins the stack and later detaches again
- **THEN** the source returns to its remembered detached place across `/reload` and login

#### Scenario: Keep detached place when changing an addon's category
- **WHEN** a detached addon's category changes to a category that routes to a separate display
- **THEN** the addon keeps its detached place and still obeys the new category's mute and maximum

#### Scenario: Cancel an active move on combat
- **WHEN** the player is moving the stack, a separate display or a detached preview and combat starts
- **THEN** LTT cancels the move and leaves the saved position unchanged

### Requirement: Settings handle creation and reading
`lib.NoticeSettings(id, {saved, changed?})` SHALL return a handle (`Get`, `SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Move`, `Reset`, `OpenSettings`, `Release`) or `nil` with `"protected"`, `"id"`, `"saved"`, `"changed"` or `"registered"`. `"LibThatThat"` SHALL return `nil, "registered"`. `Get()` SHALL return defaults (`point`, `x`, `y`, `rows`, `scale`, `opacity`), optional `grow`/`color`, `displays`, `categories`, `order`, `sources` and `readOnly`.

#### Scenario: Open a settings handle and read current settings
- **WHEN** a caller calls `lib.NoticeSettings(id, {saved = saved, changed = changed})` and calls `Get()`
- **THEN** LTT returns a handle with `Get`, `SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Move`, `Reset`, `OpenSettings` and `Release`, and `Get()` returns one flat copy with defaults (`TOP`, `0`, `-140`, `3`, `1`, `0.85`), `grow` and `color` only when chosen, `displays`, `categories`, `order`, `sources` (with `readOnly` meaning only `detached` cannot change, and `temporary` set to `true` with `detached = nil` for temporary sources) and `readOnly`

#### Scenario: Omit invalid saved display and category values from Get
- **WHEN** `saved.notices.shared` contains display or category values that a setter would refuse and a caller calls `Get()`
- **THEN** `Get()` leaves out those invalid display and category values

### Requirement: Updating settings through the handle
`SetLook`, `SetDisplay`, `SetCategory` and `SetAddon` SHALL update only given fields (`false` clears or turns off; `nil` keeps; `nil` `fields` clears) and keep unknown fields. Partial `point`/`x`/`y` SHALL keep saved ones and fill missing ones from default or a free place. `SetAddon` SHALL not move the addon. Muting SHALL end active notices (`"muted"` if never shown, `"cancelled"` if shown; `"waited"` can come before `"muted"`). `changed()` SHALL run once next update.

#### Scenario: Update displays, categories and addon choices through NoticeSettings
- **WHEN** a caller passes partial field tables or a copy from `Get()` to `SetLook`, `SetDisplay`, `SetCategory`, or `SetAddon`, or passes `false` for a field, or passes `nil` to `SetDisplay(id)` / `SetCategory(id)`
- **THEN** LTT changes only given fields (`false` clears to default or turns off `muted`/`detached`; `nil` fields stay unchanged; `nil` `fields` removes/clears the entry), partial `point`/`x`/`y` keeps saved ones and fills missing ones from the default (shared stack) or a free place (display), keeps unknown saved fields, leaves the addon's saved place untouched, stores addon `category`/`muted`/`maximum` account-wide in `shared.addons[id]`, and invokes `changed()` once on the next update

#### Scenario: End active notices when a mute takes effect
- **WHEN** a player mutes an addon or category, or saved settings join late from another addon, while notices are shown or waiting
- **THEN** LTT removes those notices, emits `"muted"` if a notice never showed (a `"waited"` event can come before `"muted"`), and emits `"cancelled"` if it already showed

#### Scenario: Notify changed when addons register, change scope or release
- **WHEN** an addon registers with `RegisterNotices`, changes scope with `SetScope`, or is released with `Release()`
- **THEN** LTT calls `changed()` on open `NoticeSettings` handles on the next update

### Requirement: Settings handle move previews and release
`Move(displayId or nil)` SHALL show one draggable sample notice with Done and Cancel buttons, returning `true` or `nil` with `"released"`, `"version"`, `"protected"`, `"display"`, `"combat"` or `"busy"`. Done SHALL save the place from the nearer of `"TOP"` or `"BOTTOM"`. Combat, removing the display, `Release()` or a newer library copy SHALL cancel the move without saving.

#### Scenario: Start and guard display move previews
- **WHEN** a caller calls `Move("raid")`, calls `Move` for a missing display, calls `Move` during combat or while another move is active, or calls `Release()` during a move
- **THEN** a valid `Move` returns `true` with one draggable sample notice and Done / Cancel buttons, blocked moves return `nil` with `"display"`, `"combat"` or `"busy"`, and `Release()` cancels the move without saving

### Requirement: Settings handle reset
`Reset()` SHALL remove all displays, clear each category's display choice, and rejoin registered detached addons, while keeping mutes, maximums, the shared look and each addon's own saved place.

#### Scenario: Reset displays through the settings handle
- **WHEN** a caller calls `Reset()` on a settings handle while separate displays, detached addons, and custom mutes, maximums and shared look exist
- **THEN** LTT removes displays, clears category display choices, rejoins registered detached addons, and keeps mutes, maximums, the shared look and each addon's own place

### Requirement: Settings handle read-only version guard
When a newer library wrote `saved.notices` or the game hides its version, `readOnly` SHALL be `true`, registration SHALL return the handle plus `"version"` or `"protected"`, and writes on that handle SHALL fail with that reason. For `"version"`, `muted` and `maximum` in `shared.addons` and `shared.categories` SHALL compare via `shared.rules` and copy to writable copies when newer. `sources[id].readOnly` SHALL block only `detached`.

#### Scenario: Enforce read-only mode on a newer schema or protected version
- **WHEN** `saved.notices` was written by a newer library or its version is hidden by the game and a caller opens `RegisterNotices` or `NoticeSettings`
- **THEN** registration returns the handle plus `"version"` or `"protected"`, `Get().readOnly` is `true`, writes on that handle (`SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Move`, `Reset`) return `nil, "version"` or `nil, "protected"`, and for `"version"` LTT writes nothing and ignores other settings while still comparing `muted` and `maximum` in `shared.addons` and `shared.categories` via `shared.rules` and copying them to every writable copy when newer

#### Scenario: Update account-wide fields on a read-only source
- **WHEN** a writable settings handle calls `SetAddon` for a source with `sources[id].readOnly == true`
- **THEN** passing only `category`, `muted`, or `maximum` succeeds, while passing `detached` returns `nil, "version"` or `nil, "protected"` and changes nothing

### Requirement: Shared notices settings window
`source.OpenSettings()` and `settings.OpenSettings()` SHALL open one `Shared notices` window (`NewForm`), returning `true` or `nil, "released"`. It SHALL offer shared look controls (no color), per-addon highest level, mute, own place (omitted for temporary sources), `Lock its place` and Move, and the last 10 non-private session notices. A locked place SHALL NOT move until unlocked. Closing it SHALL NOT cancel a move. A newer copy SHALL close it.

#### Scenario: Start another move
- **WHEN** the player clicks Move in the window while another move is open
- **THEN** LTT cancels the open move without saving and starts the new one

#### Scenario: Open the shared notices window from a source or settings handle
- **WHEN** a joined source or a `NoticeSettings` handle (including an addon that sends no notices) calls `OpenSettings()`, and a released handle calls `OpenSettings()`
- **THEN** the live handle opens the one `Shared notices` window and returns `true`, the released handle returns `nil, "released"`, and the window shows shared look controls (without color), registered addon controls and the last 10 non-private session notices

### Requirement: Return to one display
Without MissedThat, the `Shared notices` window SHALL show no category choices, and saved displays SHALL keep working. When separate displays exist or a writable addon is in its own place, the window SHALL show a `Put everything in one stack` button that puts all notices back in one stack while keeping mutes, maximums, the shared look and remembered addon places.

#### Scenario: Reset displays from the LTT control panel without MissedThat
- **WHEN** saved displays exist without MissedThat and the player clicks the one-display button in the LTT control panel
- **THEN** LTT puts all notices back in one display and keeps mutes, maximums and the shared look

### Requirement: Winning shared settings copy
Unstamped copies SHALL never win; only player changes stamp. Among stamped copies, highest `changed`, `revision`, then `writer` SHALL win on every registration, deep-copying the winning `shared` without merging. Mutes and maximums SHALL use their own `shared.rules` stamp (falling back to the main stamp when absent) and win or lose apart from the rest, syncing to every writable copy.

#### Scenario: Sync shared settings across addons and late logins
- **WHEN** Addon A has a newer `shared` stamp than Addon B and Addon B registers before or after Addon A
- **THEN** Addon A's copy wins and LTT copies it with its stamp into Addon B's `saved.notices.shared`

#### Scenario: Keep existing displays when an addon with an empty saved table logs in
- **WHEN** Addon A has saved displays with a stamp and Addon B has an empty saved table, and they register in either login order
- **THEN** Addon B's unstamped table never wins, Addon A's displays stay intact, and LTT copies Addon A's stamped `shared` table to Addon B

#### Scenario: Prevent a removed display from returning from an old copy
- **WHEN** the player removes a display while Addon B is disabled, and Addon B later logs in with an older stamped copy that still contains that display
- **THEN** the newer stamp wins, LTT replaces Addon B's whole `shared` table without merging, and the removed display does not return

### Requirement: Writing player setting changes
A player change SHALL create a new stamp (`changed` never going down, `revision` one more than winning, `writer` = handle ID), write to all registered sources and handles at once, and save the chosen position rather than the screen-fitted one. `SetCategory` and `SetAddon` (`category`, `muted`, `maximum`) SHALL stamp `shared.rules` too; `SetLook`, `SetDisplay`, `Move` and `Reset` SHALL leave `shared.rules` alone.

#### Scenario: Stamp and broadcast a player setting change
- **WHEN** the player moves the shared stack while two sources are registered
- **THEN** LTT creates a new stamp with rising `revision` and `changed` not below the winning value, saves the chosen position, and writes it to both sources

### Requirement: Saved table boundaries and schema safety
Each joined addon SHALL pass an account-wide `saved` table; LTT SHALL write only under `saved.notices` (`version` `1`, `shared` with `rows`, `grow`, `rules`, `displays`, `categories`, `addons`, and `scopes` with `own`, `detached`, `locked`, `migrated`). LTT SHALL keep unknown fields, stop writing after `Release`, and never overwrite a newer `version` (comparing its `muted`/`maximum` via `shared.rules` and copying them to writable copies when newer).

#### Scenario: Preserve a newer schema version
- **WHEN** an addon registers with `saved.notices.version` higher than the loaded LTT supports
- **THEN** LTT returns the handle with reason `"version"`, writes nothing to `saved.notices`, ignores its other settings, and compares `muted` and `maximum` in its `shared.addons` and `shared.categories` with `shared.rules`, copying them to every writable copy when newer

### Requirement: First login position migration
`source.Migrate(old)` SHALL move an addon's old notice place into shared settings once per scope. `old` SHALL be `nil` (not moved or locked) or `{point, x, y, locked?}` in screen units from `CapturePosition(frame, UIParent, "TOP")`. A player choice already made SHALL win. It SHALL return `true`, `false, "migrated"` when done, or `nil` with `"released"`, `"version"`, `"protected"`, `"place"` or the first bad field (`point`, `x`, `y`, `locked`).

#### Scenario: Preserve moved and locked positions on first login
- **WHEN** a player updates with one addon moved, one locked at its default position, and one untouched, and each calls `source.Migrate(old)`
- **THEN** the moved addon stays detached with Rejoin available, the locked addon stays detached and locked until `Lock its place` is turned off, the untouched addon joins the shared stack, a second call returns `false, "migrated"`, and an existing player choice wins

### Requirement: First login state, sound and warning migration
During first-login migration, a disabled notice SHALL stay off. A chosen sound or silence SHALL stay unchanged with no substitute. A Warning-style source SHALL keep Warning and stay out of the stack until warnings are supported.

#### Scenario: Keep disabled, silent and Warning-style choices on first login
- **WHEN** a player updates with one addon disabled, one set to silence and one set to Warning style
- **THEN** the disabled addon stays off, the silent addon keeps silence with no substitute, and the Warning-style addon stays out of the stack

### Requirement: Session event ring
LTT SHALL keep the last 100 session events (`shown`, `updated`, `waited`, `skipped`, `muted`, `cancelled`, `expired`), each with a notice `id` and rising `sequence`. A source's `notify` callback SHALL hear only its own events. Listeners SHALL hear one event at a time. Events caused by a listener or `notify` callback SHALL go out on the next update. Events caused by a `valid` callback SHALL go out in the same update, in order.

#### Scenario: Record session events and scope source notifications
- **WHEN** two sources emit notices that are shown, updated and expired
- **THEN** LTT records each event with a notice `id` and rising `sequence` in the 100-event ring, and each source's `notify` callback receives only its own events

#### Scenario: Deliver one shared batch per update
- **WHEN** a `notify` callback or history listener triggers a new notice event during delivery
- **THEN** all listeners and source callbacks hear the current batch first, and the new event goes out on the next update

#### Scenario: Deliver valid callback events in the same update
- **WHEN** a `valid` callback triggers a new notice event during post-combat recheck
- **THEN** that event goes out in the same update, in order

### Requirement: Session history listener
`lib.ObserveNotices(id, callback)` SHALL register a listener and return `{Release()}` (or `nil, "callback"` if not a function). Stored events up to the last delivered event SHALL replay oldest first during `ObserveNotices` before it returns; a listener joining mid-batch SHALL hear the rest. Newer events SHALL arrive on the next update. Listener call order is unspecified, and each listener SHALL receive a record copy.

#### Scenario: Deliver buffered and live events to a late listener
- **WHEN** notices emit events before a listener calls `lib.ObserveNotices` and more events occur afterward
- **THEN** delivered stored events replay oldest first during `lib.ObserveNotices` before it returns, newer events arrive with everyone else on the next update in unspecified listener order, and mutating a received record copy does not affect other listeners or the bus (listeners accept unknown event names and record fields and do not save `temporary` or `private` records)

#### Scenario: Join during event delivery
- **WHEN** a listener registers while a batch of events is being delivered one at a time
- **THEN** it hears delivered stored events oldest first, then hears the rest of that batch with everyone else

#### Scenario: Reject a non-function callback
- **WHEN** a caller calls `lib.ObserveNotices("History", nil)` or passes a non-function `callback`
- **THEN** `lib.ObserveNotices` returns `nil, "callback"` and registers no listener

### Requirement: Live takeover by a newer copy
The bus SHALL store shared state on `lib.notices = lib.notices or {}` with one scheduler, clock and event frame. When a newer LTT minor loads, it SHALL take over live sources, shown and waiting notices, remaining time, ordering, events and listeners without replaying events or sounds, and SHALL close any open `lib.notices.panel`. An equal or older minor SHALL change nothing.

#### Scenario: Upgrade in place while notices are active
- **WHEN** a newer LTT minor loads while notices are shown and waiting and a listener has already received events
- **THEN** the newer copy takes over all live state, preserves remaining display times, plays no extra sound and does not replay prior events to the listener

#### Scenario: Ignore an equal or older copy
- **WHEN** an equal or older LTT minor loads after a newer copy owns `lib.notices`
- **THEN** the bus implementation and live state remain unchanged

### Requirement: Stale and released handles
Every handle, frame script and timer SHALL dispatch through the bus's current implementation table so handles created by an older copy run newer code after takeover. `Release()` SHALL be safe to call twice. Every other call on a released handle SHALL return `nil, "released"` and SHALL NOT affect a later registration with the same `id`.

#### Scenario: Call an old handle after takeover and a released handle after re-registration
- **WHEN** an addon keeps a handle across a minor upgrade, then later releases it and another registration claims the same `id`
- **THEN** the upgraded handle runs the newer code before release, and calls on the released handle return `nil, "released"` without touching the new registration

### Requirement: Error isolation
An error thrown by `notify`, `valid`, `changed` or an `ObserveNotices` callback SHALL be reported through `geterrorhandler()` and SHALL NOT stop other callbacks, sources, listeners or the bus scheduler. A failing `valid` callback SHALL count as no.

#### Scenario: Isolate and report a failing callback
- **WHEN** a `notify`, `valid`, `changed`, or `ObserveNotices` callback throws an error
- **THEN** the error goes to `geterrorhandler()`, remaining callbacks and the bus keep running, and a failing `valid` callback cancels the held notice as if it returned no

### Requirement: Existing toast APIs unchanged
Existing `NewToastStack` and `NewToastQueue` calls, behavior and appearance SHALL remain unchanged. The shared notice bus SHALL use a separate fixed-size renderer so addons that have not joined keep their current notices.

#### Scenario: Run unmigrated toast stacks beside the bus
- **WHEN** an unmigrated addon uses `NewToastStack` or `NewToastQueue` while joined addons use `RegisterNotices`
- **THEN** the unmigrated addon's toasts keep their existing size, position and behavior

### Requirement: Required questions stay clickable
Standard notices SHALL pass all mouse clicks through and SHALL NOT block, cover or suppress required player decision dialogs or confirmation buttons.

#### Scenario: Click a required confirmation while notices display
- **WHEN** standard notices appear while a required confirmation dialog is open
- **THEN** clicks pass through the notices and the player can click the confirmation buttons

### Requirement: Temporary notices
`RegisterNotices` and `Send` SHALL accept optional boolean `temporary` (returning `nil, "temporary"` for non-booleans or flag-changing repeats) so temporary notices and temporary sources (which `Send` cannot undo) still show and play sound while setting `temporary = true` on `notify`, `valid`, and `ObserveNotices` records, including stored events (`nil` for real notices).

#### Scenario: Send one temporary notice
- **WHEN** a normal source calls `source.Send` with `temporary = true` and a late listener joins with `ObserveNotices`
- **THEN** the notice shows and plays its sound as usual, every record sent to `notify`, `valid`, and `ObserveNotices` (including stored events) has `temporary = true`, and real notices have `temporary = nil`

#### Scenario: Mark a whole source as temporary
- **WHEN** an addon registers with `temporary = true` and calls `source.Send` with `temporary = false`
- **THEN** the notice stays temporary and every callback and stored record has `temporary = true`

#### Scenario: Reject a repeat that changes the temporary flag
- **WHEN** a source sends an active keyed notice and sends a repeat with the same `key` and a different `temporary` value
- **THEN** `source.Send` returns `nil, "temporary"` and leaves the active notice unchanged

### Requirement: Temporary sources have no own place
A source registered with `temporary = true` SHALL never have its own place. Its notices SHALL use their category display or the shared stack. `SetAddon(id, {detached = true})` SHALL return `nil, "temporary"`. LTT SHALL ignore a saved detached choice without deleting it, and apply it again if the addon registers without `temporary`. `Get().sources[id].temporary` SHALL be `true` (`nil` otherwise) with `detached = nil`. The `Shared notices` window SHALL hide its own-place checkbox.

#### Scenario: Keep a temporary source out of its own place
- **WHEN** an addon registers with `temporary = true`, even with a saved detached choice, and a caller calls `Get()`, `SetAddon(id, {detached = true})`, and `OpenSettings()`
- **THEN** its notices use their category display or the shared stack, `Get().sources[id].temporary` is `true` with `detached = nil`, `SetAddon` returns `nil, "temporary"`, and `Shared notices` shows Mute and Highest level without the `Show in its own place` checkbox

#### Scenario: Restore a saved detached choice when no longer temporary
- **WHEN** an addon with a saved detached choice registers with `temporary = true`, releases, and registers again without `temporary`
- **THEN** the saved detached choice was not deleted and counts again, and `Get().sources[id].temporary` is `nil`

### Requirement: Private notices
`RegisterNotices` and `Send` SHALL accept optional boolean `private` (returning `nil, "private"` for non-booleans or flag-changing repeats). Private notices and sources (which `Send` cannot undo) SHALL show and play sound as usual, set `private = true` on every record (`nil` otherwise), and be omitted from Recent notices. Listeners MUST NOT save, repeat or forward them (LTT cannot enforce this on other addons).

#### Scenario: Send one private notice
- **WHEN** a normal source calls `source.Send` with `private = true`
- **THEN** the notice shows and plays its sound as usual, every record has `private = true` (non-private notices have `private = nil`), and LTT leaves it out of Recent notices in the `Shared notices` window

#### Scenario: Mark a whole source as private
- **WHEN** an addon registers with `private = true` and calls `source.Send` with `private = false`
- **THEN** the notice stays private and every record has `private = true`

#### Scenario: Reject a repeat that changes the private flag
- **WHEN** a source sends an active keyed notice and sends a repeat with the same `key` and a different `private` value
- **THEN** `source.Send` returns `nil, "private"` and leaves the active notice unchanged
