# window-close Specification

## Purpose
This capability adds a native Blizzard close button to settings and companion windows. It also sets a fixed navigation order for standard pages in the settings window.

## Requirements

### Requirement: Native close controls
Settings and companion windows SHALL expose a localized Blizzard close button bound to the controller.

#### Scenario: Close and reopen
- **WHEN** the user clicks view.close
- **THEN** the controller cleans up its window and supports reopening without affecting other windows

### Requirement: Predictable settings navigation
The standalone settings window SHALL place Home first and end with the Addon section in Advanced, Profiles, About order, omitting unavailable pages. Host-defined features retain their relative order.

#### Scenario: Localized or compact navigation
- **WHEN** a host supplies unordered pages with translated labels
- **THEN** sidebar, compact picker and keyboard navigation use the same ID order without changing host descriptors or deep links
