## Why
Players often run several addons that embed LibThatThat. Today each addon builds its own toast stack, size, look and saved position. Notices from different addons can overlap, compete for attention and lack one place to control them or review missed messages.

Issue #110 settles the design for an optional shared notice bus in LTT (roadmap phase 7 of #119). Its prerequisite, #113, is complete. Nothing is implemented yet.

## What Changes
- Add an optional shared notice bus on `lib.notices` with `lib.RegisterNotices` and `lib.ObserveNotices`.
- Route joined sources into one shared stack of up to three notices (or fewer when scale limits screen space), with per-source detach, move, reset and rejoin.
- Render one standard 280 by 56 display-only notice with five urgency levels (`very_low`, `low`, `normal`, `high`, `emergency`), combat waiting, in-place key updates and at most one sound per update.
- Store shared place and look settings in each joined addon's account-wide saved table so the newest player change wins across logins and disabled addons.
- Migrate each addon's current notice settings once per profile without moving locked, moved, disabled or Warning-style notices.
- Keep a 100-event session ring for history listeners and support live takeover when a newer LTT minor loads.
- Keep existing `NewToastStack` and `NewToastQueue` calls and looks unchanged.

## Player contract
The owner approved player contract version 2 on 2026-12-26. `docs/UX-CONTRACT.md` v2 allows this optional shared notice bus (issue #110, not released yet), keeps all clause IDs and guarantees, and leaves addons that do not join unchanged. `docs/NOTICES.md` notes that its sample layout uses no shared service while contract v2 allows the optional bus.

UX-4 (independent sound, one cue for each event) and UX-5 (respect saved positions, keep required questions clickable) stay in force.

## Impact
- Raises the `LibThatThat-1.0` minor when implementation starts in step 2 while keeping the minor 19 compatibility floor and minor 18 public contract.
- Unmigrated addons keep their existing notices unchanged, even when a newer LTT copy loads.
- Adds new design roles to `docs/design-contract.json`, API documentation, generated annotations and mixed/pair upgrade tests.
- Pilot addons move over only after owner approval of the interactive mockup: Attune Endgame first, then Closest Vendor, Don't Do That and KeepThat.
