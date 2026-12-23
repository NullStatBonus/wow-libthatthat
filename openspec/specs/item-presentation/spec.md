# item-presentation Specification

## Purpose
This capability separates item icon tint depth from border and badge layers. It also coordinates opt-in Shift refreshes for visible item tooltips.

## Requirements

### Requirement: Tint depth
The library SHALL separate tint layer and sublevel from border and badge drawing without changing legacy defaults.

#### Scenario: Recycled provider slot
- **WHEN** two owners decorate one icon and a released slot is reused
- **THEN** the next owner receives its requested depth or OVERLAY/1 and zero opacity hides the tint

### Requirement: Stationary modifier refresh
The library SHALL coordinate opt-in Shift refresh for visible attached item tooltips.

#### Scenario: Multiple providers
- **WHEN** left and right Shift overlap on a stationary item
- **THEN** refresh once on first press and final release, preserving native content and provider order

#### Scenario: Unsupported tooltip
- **WHEN** no safe redraw exists
- **THEN** retain the existing lines, discard stale replies and wait for a native rebuild
