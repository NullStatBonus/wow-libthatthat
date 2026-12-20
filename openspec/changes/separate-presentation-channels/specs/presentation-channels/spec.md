## ADDED Requirements

### Requirement: Independent appearance
Each supported controller SHALL apply its own opacity settings without changing another owner, selection, focus or unrelated data ink.

#### Scenario: Transparent card and command
- **WHEN** the background is zero and the text and icon channels are visible
- **THEN** focus, selection and the chart remain visible across refresh
- **AND** a separately selected edge opacity survives

#### Scenario: Hidden text
- **WHEN** no identifying content remains on a command
- **THEN** it cannot capture focus or dispatch a hidden action

### Requirement: Secondary actions and Close
The library SHALL support opt-in recessed actions and a localized Close button while preserving existing defaults.

#### Scenario: Secondary dropdown
- **WHEN** a host requests a right-aligned recessed trigger without an arrow
- **THEN** the trigger keeps its complete pointer area and keyboard behavior
- **AND** repeating activation or pressing Escape dismisses the menu without committing

#### Scenario: Independent dismissal
- **WHEN** a player uses an addon header Close control
- **THEN** only the supplied close callback runs once and other tooltip owners remain untouched
