## Why

CheckThat needs Jump, Expand and More on one row. Closest Vendor, KeepThat and Don’t Do That reach into controls to manage position, focus or return paths. [M4](../../../../tasks/ux-foundation/todo.md#m4) covers #83 and the simulated checks for #87.

## What Changes

- Add opt-in split rows, bounded HUD sizing, anchors and query reset.
- Route named fields and collection returns through the owning view.
- Exercise the host secure boundary in a disposable sample.

## Capabilities

### New Capabilities

- `tracker-actions` covers independent actions and focus-safe transitions.

### Modified Capabilities

None. Keep one- and two-action rows and existing providers usable.

## Impact

No saved data or extra dependencies. Test both clients. Native layering and combat remain owner checks.
