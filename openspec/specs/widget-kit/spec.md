# widget-kit Specification

## Purpose
This capability offers opt-in widget groups that load on demand without a host database. It also aligns settings rows and stacks narrow layouts consistently across pages.

## Requirements

### Requirement: Shared opt-in widgets
The library SHALL offer all eight reviewed widget groups without requiring a host database or creating UI at load time.

#### Scenario: Edit money
- **WHEN** a player changes a denomination and commits
- **THEN** preserve the other two fields and send one validated whole-copper value or show an error without writing

#### Scenario: Cancel or refresh
- **WHEN** a preview is cancelled, a selection refreshes, or a dialog is dismissed
- **THEN** no business action runs and the host retains its previous state

#### Scenario: Addon adoption
- **WHEN** an addon plans to adopt a widget
- **THEN** the addon must first present a functional HTML mock with sample data in a browser and obtain explicit owner approval

### Requirement: Consistent settings controls
Ordinary registered and custom settings rows SHALL align controls to a shared right edge, reserve unit and reset slots, and stack below 400 pixels of usable content. Cards, grouped selections and collection marks retain their integrated indicators.

#### Scenario: Edit a mixed page
- **WHEN** a player clicks a checkbox or its label
- **THEN** dispatch one accepted change through the original handler and preserve disabled behavior, descriptions and option paths

#### Scenario: Resize or release a page
- **WHEN** available width crosses 400 pixels or the container releases its children
- **THEN** wrap labels and help without writes and restore the original Ace controls before reuse
