## ADDED Requirements

### Requirement: Source registration and identity
`lib.RegisterNotices(id, options)` SHALL register a notice source with a caller-supplied unique, stable string `id` and SHALL never guess the sender. A second live registration for the same `id` SHALL return `nil, "registered"`. Invalid required arguments SHALL return `nil` and a reason. Unknown options SHALL be ignored.

#### Scenario: Register a source and reject a duplicate ID
- **WHEN** an addon calls `lib.RegisterNotices("KeepThat", options)` and another caller registers `"KeepThat"` while the first handle is still live
- **THEN** the first call returns a live source handle and the second call returns `nil, "registered"`

### Requirement: Source scope and enabled state
`SetScope(scope)` SHALL cancel that source's active notices before loading the new scope settings. `SetEnabled(false)` SHALL cancel that source's active notices without affecting other sources.

#### Scenario: Change scope or disable a source
- **WHEN** a live source has shown or waiting notices and calls `SetScope("Raid")` or `SetEnabled(false)`
- **THEN** LTT cancels only that source's notices and leaves notices from other sources untouched

### Requirement: Notice input validation
`source.Send(notice)` SHALL require a stable, untranslated `type` and a string `title`. It SHALL default `urgency` to `normal` and ignore unknown options. It SHALL return `true` when accepted, and `nil, reason` for bad input or a value the game marks as protected (`nil, "protected"`).

#### Scenario: Accept valid input and reject protected or invalid input
- **WHEN** a source sends a valid notice and later sends a notice with a protected value or missing title
- **THEN** the valid send returns `true`, the protected value returns `nil, "protected"`, and the missing title returns `nil, "title"`

### Requirement: Dropping notices on rules or full queues
`source.Send` SHALL return `false, reason` when a rule or a full queue drops the notice. This includes a disabled source (`"disabled"`), a muted source (`"muted"`), and a source that already holds 20 notices across shown and waiting (`"full"`).

#### Scenario: Drop a notice when disabled, muted or full
- **WHEN** a source is disabled, is muted, or already holds 20 shown and waiting notices and calls `source.Send`
- **THEN** `source.Send` returns `false, "disabled"`, `false, "muted"`, or `false, "full"` and queues no notice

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

### Requirement: Per-source mute
The player SHALL be able to mute each source independently from its maximum level, stored in `scopes[scope].muted`. While a source is muted, LTT SHALL show nothing, play no sound, record a `"muted"` session event and return `false, "muted"` from `source.Send`.

#### Scenario: Mute a source
- **WHEN** the player mutes a source in the active scope and the addon calls `source.Send`
- **THEN** nothing shows, no sound plays, LTT records a `"muted"` event with `requested` preserved, and `source.Send` returns `false, "muted"`

### Requirement: Fair ordering within a place
For each place (the shared stack or a detached source), LTT SHALL collect sends until its next update and fill free slots from the highest level down. Within a level, LTT SHALL pick the earliest notice from a source other than the last source served at that place and level.

#### Scenario: Order by urgency and alternate sources within a level
- **WHEN** sources send `A1`, `A2` and `B1` at `normal` urgency in one update while a `high` notice also arrives
- **THEN** LTT shows the `high` notice first and orders the `normal` notices as `A1`, `B1`, `A2`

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
- **WHEN** four `emergency` notices arrive in one update for an empty stack
- **THEN** three show and the fourth waits without replacing one

#### Scenario: Waiting notice raised to emergency replaces once
- **WHEN** a waiting notice is raised to `emergency` by a repeat while the place is full
- **THEN** it counts as new and gets one chance to replace a shown notice in its first update as an emergency

#### Scenario: Returning notice upgraded to emergency waits
- **WHEN** a notice already appeared, stepped aside, later becomes an `emergency`, and the place is full
- **THEN** it waits for a free place instead of replacing a shown notice

### Requirement: Combat waiting and post-combat recheck
In combat, `low` and `very_low` notices SHALL wait without losing time. Shown ones SHALL step aside and return in normal order, with source fairness and no sound or second `shown` event. After combat, LTT SHALL recheck source, scope, enabled, mute, maximum and `valid`. A protected `valid` answer SHALL count as no. Failed ones SHALL cancel unless `valid` sent newer content for that key.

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
An addon SHALL pass the player's chosen sound on each notice as `sound = {id = number, channel = string}` or `sound = {file = path, channel = string}`, while hosts keep resolving their own saved sound choices. Omitting `sound` SHALL mean silence. LTT SHALL play at most one sound per update from the highest newly shown level and SHALL never substitute another sound.

#### Scenario: Play one sound for a multi-notice update
- **WHEN** a `normal` notice and a `high` notice both appear in the same update with `sound` tables set
- **THEN** LTT plays only the `high` notice's sound (`id` or `file`) on its given `channel`

#### Scenario: Keep omitted, silent and muted sounds silent
- **WHEN** a notice omits `sound`, targets a muted channel, or passes an unavailable `id` or `file`
- **THEN** LTT plays no sound and does not fall back to another sound

### Requirement: Standard notice layout and shared look
Every standard notice SHALL render at 280 by 56 whether attached or detached. It SHALL show a one-line title, up to two lines of detail with ellipsis truncation, an optional 32 by 32 left image, and one shared scale, opacity and background. It SHALL have no buttons, pass clicks through and omit the sender's name.

#### Scenario: Keep uniform geometry with or without an image
- **WHEN** one notice includes a 32 by 32 image and another omits the image with long translated text
- **THEN** both notices render at 280 by 56, truncate overflow with an ellipsis, pass clicks through, omit the sender's name and stay on screen

### Requirement: Urgency cues and design roles
A side bar SHALL show urgency by both color and thickness, and `emergency` SHALL also show a full border. Every new color, font, texture and main size SHALL have a design role in `docs/design-contract.json`.

#### Scenario: Show urgency cues with contract design roles
- **WHEN** LTT renders notices at different urgency levels including `emergency`
- **THEN** each notice shows its urgency through side bar color and thickness, `emergency` adds a full border, and every new visual token uses a role in `docs/design-contract.json`

### Requirement: Shared stack and detached slot limits
Every joined source SHALL use the shared stack by default so moving the stack moves every joined source. The shared stack SHALL show at most three notices, and fewer when the scaled stack would not fit the screen. Each detached source SHALL show one notice at a time.

#### Scenario: Clamp shared stack slots and limit detached places to one
- **WHEN** four notices arrive for the shared stack and two notices arrive for a detached source
- **THEN** the shared stack shows at most three notices (fewer if scale limits screen fit) and the detached source shows one notice at a time

### Requirement: Detaching, moving and rejoining places
The player SHALL be able to detach, move via a separate preview frame, reset and rejoin a source by button, by dropping it on the stack, or for all sources at once. A rejoined source SHALL remember its detached place. Combat SHALL cancel a move without saving. Saved custom places SHALL be kept even when two detached sources overlap.

#### Scenario: Detach, move, rejoin and remember place
- **WHEN** the player detaches a source, moves its preview, commits the move, rejoins the stack and later detaches again
- **THEN** the source returns to its remembered detached place across `/reload` and login

#### Scenario: Cancel an active move on combat
- **WHEN** the player is moving the stack or a detached preview and combat starts
- **THEN** LTT cancels the move and leaves the saved position unchanged

### Requirement: Winning shared settings copy
LTT SHALL pick the winning `shared` copy by highest `changed`, then highest `revision`, then highest `writer`. It SHALL compare copies on every registration, including late ones, and copy the winner with its stamp to every registered source.

#### Scenario: Sync shared settings across addons and late logins
- **WHEN** Addon A has a newer `shared` stamp than Addon B and Addon B registers before or after Addon A
- **THEN** Addon A's copy wins and LTT copies it with its stamp into Addon B's `saved.notices.shared`

### Requirement: Writing player setting changes
A player change SHALL create a new stamp with `changed` never below the winning value and `revision` one more than the highest seen. LTT SHALL write the change to all registered sources at once and SHALL save the player's chosen position rather than the screen-fitted position.

#### Scenario: Stamp and broadcast a player setting change
- **WHEN** the player moves the shared stack while two sources are registered
- **THEN** LTT creates a new stamp with rising `revision` and `changed` not below the winning value, saves the chosen position, and writes it to both sources

### Requirement: Saved table boundaries and schema safety
Each joined addon SHALL pass an account-wide `saved` table, and LTT SHALL write only under `saved.notices` (`version`, `shared`, `scopes`). LTT SHALL keep unknown fields, stop writing to a source's table after `Release`, and never overwrite a newer `version` (using defaults for the session and writing nothing instead).

#### Scenario: Preserve a newer schema version
- **WHEN** an addon registers with `saved.notices.version` higher than the loaded LTT supports
- **THEN** LTT returns the handle with reason `"version"`, uses defaults for the session and writes nothing to `saved.notices`

### Requirement: First login position migration
On first login after updating, each addon SHALL read raw saved values before defaults and migrate each profile scope once. A locked notice (even at the default place) SHALL stay detached and locked. A moved notice SHALL stay detached with Rejoin available. An unmoved, unlocked notice SHALL join the stack.

#### Scenario: Preserve moved and locked positions on first login
- **WHEN** a player updates with one addon moved, one locked at its default position and one untouched
- **THEN** the moved addon stays detached with Rejoin available, the locked addon stays detached and locked, and the untouched addon joins the shared stack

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
`lib.ObserveNotices(id, callback)` SHALL register a listener and return a handle with `Release()`. It SHALL return `nil, "callback"` if `callback` is not a function. A new listener SHALL hear stored events oldest first, up to the last delivered event. A listener that joins during delivery SHALL hear the rest of that batch with everyone else. Newer events SHALL arrive on the next update. Each listener SHALL receive a copy of the record.

#### Scenario: Deliver buffered and live events to a late listener
- **WHEN** notices emit events before a listener calls `lib.ObserveNotices` and more events occur afterward
- **THEN** the listener receives delivered stored events oldest first, then newer events with everyone else on the next update, and mutating a received record does not affect other listeners or the bus

#### Scenario: Join during event delivery
- **WHEN** a listener registers while a batch of events is being delivered one at a time
- **THEN** it hears delivered stored events oldest first, then hears the rest of that batch with everyone else

#### Scenario: Reject a non-function callback
- **WHEN** a caller calls `lib.ObserveNotices("History", nil)` or passes a non-function `callback`
- **THEN** `lib.ObserveNotices` returns `nil, "callback"` and registers no listener

### Requirement: Live takeover by a newer copy
The bus SHALL store shared session state on `lib.notices = lib.notices or {}` with one scheduler, clock and event frame. When a newer LTT minor loads, it SHALL take over live sources, shown and waiting notices, remaining display time, ordering state, session events and listeners in place without replaying events or repeating sounds. When an equal or older LTT minor loads, it SHALL change nothing.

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
An error thrown by a source's `valid` callback, a source's `notify` callback or a history listener SHALL NOT stop other sources, other listeners or the bus scheduler.

#### Scenario: Isolate a failing callback
- **WHEN** one history listener throws an error during event delivery
- **THEN** remaining listeners still receive the event and notices continue to update normally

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
