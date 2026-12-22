# Historical minor 1 evidence · surface and movement

These measurements predate the [minor 3 integration contract](../INTEGRATION.md) and do not measure the new controls. See the [current verification](../../openspec/changes/archive/2026-12-12-complete-integration-kit/verification.md) for coverage and remaining gaps.

Offline fixtures only. No consumer edits, real addon gates or client runs. Source assumptions and base revisions are in [RESEARCH.md](RESEARCH.md). Rechecked all five manifest versions and base commits against local snapshots. Counts below are nonblank physical lines excluding full-line comments, inclusive ranges. They compare the selected original blocks with executable fixture adapters. Actual consumer lines changed are zero.

| Host and helper | Original lines considered for removal | Adapter lines added | Difference before support code |
|---|---|---|---|
| Closest Vendor surface | Toast 27–29 + Tracker 154–167 = 16 | Vendor 10–20 = 11 | −5 |
| Don’t Do That surface | Style 49–58 + Toast 58 = 11 | Warning 9–15 = 7 | −4 |
| Closest Vendor move | Move.lua = 20 | Vendor 23–40 = 18 | −2 |
| Don’t Do That move | Toast 131–150, 211, 258, 267, 307–312 = 28 | Warning 18–34 = 17 | −11 |

Paths under ClosestVendor/ and DontDoThat/UI/ refer to the snapshots. Adapter paths are under samples/. Count each sample’s six lookup lines once per host. Shared library adds 117 code lines (8 registration, 40 surface, 69 movement) per shipped copy plus existing LibStub. These are optimistic replacement estimates. Original UI construction, controls and host-specific preview/finish behavior remain. Closest Vendor’s existing callbacks stay outside its Move.lua count. Don’t Do That still needs protected frame construction and event cleanup. The doubles in tests/move.lua supply anchor validation and profile switching. Even the small finite/anchor routines there cost eight code lines excluding instrumentation (14–16, 29–35 less assertion and trace). Real anchor extraction, generation updates and event bindings cost more.

**ApplySurface — defer adoption.** Direct targets centralize validation, zero hide, positive restore and ink-only alpha. Don’t Do That already implements those visibility decisions. Its label loop adds a callback. Vendor still supplies tint and labels callbacks, resolves defaults, clamps and chooses RGB. Its original zero branch survives. Six lookup lines alone exceed either apparent saving for standalone use. Keep the tests and local renderers. CheckThat still needs its backdrop callback and SellThat still needs registration.

**NewMove — retain as a pilot candidate only.** It removes duplicated active, stale, lock, owner, reentry and failure cleanup decisions. Vendor gains owner and splits save into candidate and commit, retaining restart. Warning gains explicit owner, lock and candidate callbacks plus cancellation wiring. Neither sample demonstrates net savings after support work. A callback can fail after a write, and an incompatible winning embed affects every host. The data-integrity benefit warrants evaluation if approved, with no migration recommendation yet. Avoid expanding scope.

## What passed

`make test` runs exact target traces, including independent ink, repeated levels, late rows, a fixed accent tint, zero backdrop restoration and repaint after failure. Movement tests check one complete assignment on valid Done, zero on interruptions and stale attempts, and one even when commit throws after writing. Profile changes leave the other host’s two previews untouched. Faults cover setup, stop, validation, write and both cleanup steps. Weak references test released session and generation identities.

Real LibStub loads synthetic minor variants of the candidate in orders 1→2, 2→1, 1→1 and 2→2, plus another major. The table survives, methods change only on upgrade, and old controllers can confirm or cancel. These are compatibility simulations. These results predate the copy window. See the [minor 2 evidence](RETROFIT.md#verification) for the current compatibility matrix.

Each of Vanilla 11509 and Camelot 16001 passed direct alone, XML alone and both combined orders in fresh LuaJIT processes. Each solo install exercised paint, cancel and save. Combined runs repeated the host suites. Both formats rejected damaged fixtures for missing or stale embeds, filename case, extra files and order. These checks parse manifests and execute their scripts headlessly. They cannot establish WoW client rendering or secure execution.

## Before adoption

The estimates above informed the original helper trials. Current adoption is one complete release per addon, starting with KeepThat. Measure total host code, package size and observed behavior before release. CheckThat stays deferred.

On **both clients**, still unrun, check opaque → transparent → opaque, text and icon independence, parent fade, late rows, hidden windows, UI scale and reload. Drag then cancel, confirm, hide, Escape, switch profiles including A → B → A, lock mid-drag, interrupt with a real warning and check combat restrictions. Verify settings and saved positions after reload, Lua errors, blocked actions and unintended visibility.

To roll back, cancel previews, detach their handlers and restore the host’s local calls and previous package pin together. Keep existing database formats. Reload cleanly and check saved state alone and alongside a newer embed. Reverting one file cannot downgrade a registry won by another host. Disable the affected integration independently if needed.
