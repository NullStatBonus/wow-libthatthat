## ADDED Requirements

### Requirement: Bounded companion content
Companions SHALL fit within the requested, host and screen heights. Scrolling SHALL affect only the list. Fixed controls SHALL remain visible while the window is shown.

#### Scenario: Merchant window shrinks
- **WHEN** the host shrinks while a scrollable list is open
- **THEN** the viewport shrinks and details and actions remain below the viewport

#### Scenario: Short host
- **WHEN** fixed controls and 48 units of list height no longer fit
- **THEN** the panel hides until sufficient space returns

#### Scenario: Refresh scrolled rows
- **WHEN** the addon supplies an updated content height
- **THEN** the scroll offset is retained within the new bounds and resets when changing tabs or pages
