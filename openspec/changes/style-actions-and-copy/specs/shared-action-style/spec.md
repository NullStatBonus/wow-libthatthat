## Purpose

Provide visible action boundaries on black surfaces and consistent copy windows across independently installed addons.

## ADDED Requirements

### Requirement: Independent command styles
Commands SHALL default to Raised Steel and support Gold Outline and Burnished Gold within one addon's frame hierarchy.

#### Scenario: Two authors select different styles
- **WHEN** one author creates a gold window and another uses the default with the same provider
- **THEN** the latter remains steel through refresh and both load orders, with visible idle edges, disabled feedback and the original action handlers

### Requirement: Shared copy shell
The copy helper SHALL present a shared window with a title, copy hint, close control and selectable snapshot with real AceGUI.

#### Scenario: Two reports with the same pool
- **WHEN** SellThat shows filtered diagnostics and KeepThat opens a Unicode export
- **THEN** the independent snapshots remain selected on open, resist edits, allow manual selection and close independently with cleared text and restored scripts

#### Scenario: Reopen a quick copy
- **WHEN** the next owner reuses the container for a single line
- **THEN** no previous text or style survives and Enter or Escape closes the quick copy

#### Scenario: Unavailable helper
- **WHEN** required controls cannot be created
- **THEN** return failure for host fallback and clean up any partial lease
