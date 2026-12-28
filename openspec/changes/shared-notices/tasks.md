## 1. Contract
- [x] 1.1 Contract written in `proposal.md`, `specs/shared-notices/spec.md` and `design.md`.
- [x] 1.2 Migration examples written for KeepThat, Don't Do That, Closest Vendor and Attune Endgame.
- [x] 1.3 Upgrade scenarios written with expected results and planted faults.
- [x] 1.4 Record the owner's decisions and publish player contract v2.

## 2. Bus and events
- [x] 2.1 Raise the `LibThatThat-1.0` minor and initialize shared state on `lib.notices = lib.notices or {}` with one scheduler, clock and event frame.
- [x] 2.2 Implement `lib.RegisterNotices`, `source.Send`, `source.Cancel`, `source.SetScope`, `source.SetEnabled`, `source.Release` and `lib.ObserveNotices`.
- [x] 2.3 Implement five urgency levels, fair source alternation, `very_low` skip/expiry, single emergency replacement, keyed in-place updates and combat waiting with post-combat recheck.
- [x] 2.4 Implement the 100-event session ring, isolated record copies, error isolation and live takeover for newer copies while ignoring equal or older copies.
- [x] 2.5 Update API reference, failure reasons, generated annotations (`python3 tools/api.py`), mixed tests in `tests/mixed`, and pair tests, faults and plan entries in `tests/pair` and `plans/ltt-pair.yaml` (including candidate to next minor).
- [x] 2.6 Run focused tests on simulated Classic Era and WoW Forever and run `make test-compat`.
- [x] 2.7 Implement the `category` field on `RegisterNotices` and `Send`, category precedence (player choice, `Send`, `RegisterNotices`, `other`), unknown category handling, category mute and lower-maximum rules, optional `origin = {id, title}` recording (`origin`, `originTitle` and protected-value check), keyed repeats staying in their starting display, and per-display scheduling (`"display:<display id>"`) with at most one sound per update across all displays.
- [x] 2.8 Add API docs, generated annotations (`python3 tools/api.py`), tests on simulated Classic Era and WoW Forever, mixed tests in `tests/mixed`, pair tests with planted faults in `tests/pair` and `plans/ltt-pair.yaml`, and run `make test-compat`.
- [x] 2.9 Return `true, "muted"` on muted `Send`, evict lower-priority notices at the 20-notice limit (only `emergency` ending a shown one), obey `origin` addon mute and maximum, add `private` notices (excluded from Recent notices), and report callback errors via `geterrorhandler()`.

## 3. Saved settings
- [x] 3.1 Implement `saved.notices` schema reading and writing (`version`, `shared`, `scopes`), preserving unknown fields and refusing writes on a newer `version`.
- [x] 3.2 Implement shared copy winner selection (`changed`, `revision`, `writer`), sync on every registration, write-through on player change and stop-writing on `Release`.
- [x] 3.3 Implement first-login per-scope migration helpers and verify moved, locked, default, disabled, silent and Warning-style rules.
- [x] 3.4 Add API docs, annotations, mixed/pair tests with planted faults, focused dual-client tests and `make test-compat`.
- [x] 3.5 Extend `saved.notices` with `shared.displays`, `shared.categories` and `scopes[scope].category`; deep-copy the whole `shared` table under one stamp without merging so removed displays cannot return; and ensure unstamped copies never win and joining does not create a stamp.
- [x] 3.6 Add tests on simulated Classic Era and WoW Forever (including empty saved tables in both login orders and removed displays with old copies), mixed tests, and pair tests with planted faults for displays, categories and deep copy.
- [x] 3.7 Move per-addon `category`, `muted` and `maximum` to account-wide `saved.notices.shared.addons[id]` (keeping only `detached`, `own`, `locked` and `migrated` per scope) and honor `muted` and `maximum` from newer-version shared copies unless a newer player change exists.

## 4. Standard notice and shared stack
- [x] 4.1 Add design roles for notice surface, side bar colors/thickness and emergency border to `docs/design-contract.json`.
- [x] 4.2 Build the separate fixed-size 280 by 56 click-through renderer with optional 32 by 32 image, ellipsis truncation and side bar/border urgency cues.
- [x] 4.3 Build the shared stack layout (`saved.notices.shared.rows` from 1 to 20, default 3, fewer when the screen has no room; the most urgent notice stays at the saved place with other notices following in the growth direction — at the bottom when growing up, at the top when growing down — using `saved.notices.shared.grow` `"up"` or `"down"` or growing up in the lower half and down in the upper half otherwise, and moving from the saved place only if the stack would leave the screen) and single-slot detached display, leaving `NewToastStack` and `NewToastQueue` unchanged. Scale comes with saved settings.
- [x] 4.4 Implement at most one sound per update on the chosen channel with no fallback for silence, mute or missing sound.
- [x] 4.5 Add API docs, annotations, mixed/pair tests with planted faults, focused dual-client tests and `make test-compat`.
- [x] 4.6 Support separate displays (`"display:<display id>"`) holding up to their configured `rows` (1 to 20, falling back to `shared.rows`, default 3, fewer when the screen has no room), per-display `rows`, `grow`, `scale`, `opacity` and `color` overrides falling back to the shared settings, the most urgent notice staying at the saved place with other notices following in the growth direction (at the bottom when growing up, at the top when growing down; `grow` `"up"` or `"down"`, or growing up in the lower half and down in the upper half otherwise, moving from the saved place only if the stack would leave the screen), missing display fallback to the shared stack, and clear initial placement for new displays without a place.
- [x] 4.7 Add tests on simulated Classic Era and WoW Forever, mixed tests, and pair tests with planted faults for per-display look, limits and fallback.

## 5. Move, detach, reset and rejoin
- [x] 5.1 Use a simple draggable sample preview with `CapturePosition` and `FitPosition` (instead of `NewMove`) for moving the shared stack and detached sources.
- [x] 5.2 Implement detach, reset to top center, rejoin by toggle, rejoin by dropping on the shared stack, rejoin all, remembered detached places, and move cancellation without saving on combat, scope change or source release.
- [x] 5.3 Add API docs, annotations, mixed/pair tests with planted faults, focused dual-client tests and `make test-compat`.
- [x] 5.4 Support moving separate displays with one sample notice (`Move(displayId or nil)`), keeping a detached addon's place when its category changes, and returning `"combat"`, `"display"`, `"busy"` or `"version"` when a move cannot start.
- [x] 5.5 Add tests on simulated Classic Era and WoW Forever, mixed tests, and pair tests with planted faults for display move and detached place preservation across category changes.

## 6. Control panel
- [x] 6.1 Implement `source.OpenSettings()` opening one shared `Shared notices` window (`lib.notices.panel`, reserved handle ID `LibThatThat`) from any registered source.
- [x] 6.2 Build the `Shared notices` window with `NewForm` (instead of `NewAppearanceEditor`): how many show, direction, size, background color, background opacity, text opacity, icon opacity, Move, Reset position, per-addon highest level, mute, own place, Lock position, Move, and Reset position, and the last 10 session notices (including muted and not shown ones).
- [x] 6.3 Add API docs, annotations, mixed/pair tests with planted faults, focused dual-client tests and `make test-compat`.
- [x] 6.4 Implement `lib.NoticeSettings(id, {saved, changed?})` (`Get`, `SetLook`, `SetDisplay`, `SetCategory`, `SetAddon`, `Move`, `Reset`, `Release`) with whole-entry replacement preserving unknown fields, next-update `changed()` delivery, and `readOnly` (`nil, "version"`) on a newer schema.
- [x] 6.5 Add the `Put everything in one stack` button to the `Shared notices` window when separate displays exist or an addon is in its own place (showing no category choices and keeping mutes, maximums, the shared look and remembered addon places).
- [x] 6.6 Add API docs, generated annotations (`python3 tools/api.py`), tests on simulated Classic Era and WoW Forever, mixed tests, and pair tests with planted faults for `NoticeSettings` and the one-display button.
- [x] 6.7 Make `NoticeSettings` setters partial (`false` clears, `nil` keeps), allow account-wide `SetAddon` fields on read-only sources, and add `OpenSettings()` to `NoticeSettings` handles.

## 7. Mockup approval and author docs
- [x] 7.1 Present the interactive mockup and live `LTTNoticesDemo` (three sources, separate saved tables and history listener) for owner review on Classic Era and WoW Forever.
- [x] 7.2 Confirm starting reading times (`very_low` 2s, `low` 2.5s, `normal` 2.95s, `high` 3.35s, `emergency` 3.7s, `duration` capped at 15s), 0.4s fade-out, queue limit and side bar roles with the owner.
- [x] 7.3 Update `skills/ltt-addon-quickstart` and addon author docs to cover joining the bus and falling back on older LTT copies.
- [ ] 7.4 Run `make pair`, live `!LTTLatest` + `LTTPrior` verification on both clients and `make test-compat`.

## 8. Pilot
- [ ] 8.1 Migrate Attune Endgame first (no saved position) and verify on Classic Era and WoW Forever with `!LTTLatest`.
- [ ] 8.2 Migrate Closest Vendor (per-character profiles, account-wide `ClosestVendorDB`, Warning-style preservation) and verify on both clients.
- [ ] 8.3 Migrate Don't Do That (sound-without-banner kept in addon, Warning-style preservation) and verify on both clients.
- [ ] 8.4 Migrate KeepThat (AceDB defaults, `toastLocked` at default place) and verify on both clients.
- [x] 8.5 Delete `tests/demo.py` and `tests/demo` before the release.
- [ ] 8.6 Remove test copies of 1.0.21 (`!LTTLatest`, `LTTPrior`, `LTTNoticesDemo`) from both clients before release.
