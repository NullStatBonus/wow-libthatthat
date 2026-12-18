## ADDED Requirements

### Requirement: Verify shipped and active libraries
The tooling SHALL verify both client manifests and packaged bytes. Diagnostics SHALL query the active library independently of package provenance.

#### Scenario: Mixed versions
- **WHEN** a compatible newer library wins
- **THEN** the host reports both minors and checks the requested method before use

### Requirement: Public control operations
The library SHALL support exact range input, currency focus and button updates without modifying child frames.

#### Scenario: Invalid exact edit
- **WHEN** a host rejects a typed value
- **THEN** the control restores the getter value and shows the reason without repeating the write

#### Scenario: Independent coin arrows
- **WHEN** a host enables currency arrows and a player steps one denomination
- **THEN** only that denomination changes, with no borrowing or carrying at its bounds

### Requirement: Compact secondary actions
Compact rows SHALL wrap content and isolate primary selection from secondary actions.

#### Scenario: Reused row
- **WHEN** a secondary button is clicked after a page change
- **THEN** only the currently bound secondary callback runs
