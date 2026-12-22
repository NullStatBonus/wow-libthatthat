## Purpose

Let independently installed addons compose responsive lists, text, controls and navigation with shared interaction behavior.

## ADDED Requirements

### Requirement: Stable rows
Tables and measured lists SHALL use stable IDs, pool visible rows and discard invalidated work after rebind.

#### Scenario: Late data and ordering
- **WHEN** updates for one visible ID and unrelated IDs arrive together
- **THEN** only the matching visible row is refreshed once and sorting asks the host to supply the new order

#### Scenario: Mixed heights
- **WHEN** a long list changes width or a specific ID is revealed
- **THEN** the view preserves the top anchor when possible or reveals the requested entry without changing selection

### Requirement: Composable input
Menus, search and item fields SHALL preserve existing defaults and support optional grouping, deferred search and eligible cursor items.

#### Scenario: Grouped filters
- **WHEN** the player toggles a check and chooses a sort in a persistent menu
- **THEN** it rereads host state after each action and remains open until dismissed

#### Scenario: Deferred query and rejected drop
- **WHEN** a series of edits ends with Enter or a cursor item is ineligible
- **THEN** Enter flushes the latest query and a rejected drop changes neither cursor nor field

### Requirement: Settings and placement
An addon SHALL be able to reveal a declared setting and fit a window to the visible parent without editing saved values.

#### Scenario: Accessible navigation
- **WHEN** the player follows a settings result
- **THEN** the current field is revealed and highlighted or an unavailable reason is returned, with a path back to search

#### Scenario: Display changes
- **WHEN** a window position is restored after a scale or screen change
- **THEN** offsets use the current effective scale and the move handle stays reachable

### Requirement: Text and progress
A host SHALL be able to present selectable history, validated editable drafts and determinate progress in an existing window.

#### Scenario: Safe reading and editing
- **WHEN** history is refreshed, a draft is rejected or a user cancels
- **THEN** reading position is retained within bounds and no import is dispatched

#### Scenario: Progress under constrained display
- **WHEN** the total is unknown or the background is transparent
- **THEN** the label remains visible and no misleading track or fill is shown
