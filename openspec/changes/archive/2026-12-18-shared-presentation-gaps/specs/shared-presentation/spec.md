## ADDED Requirements

### Requirement: Page recovery
The provider SHALL preserve navigation, diagnose privately and allow one explicit retry.

#### Scenario: Page recovery boundary
- **WHEN** an opted-in custom or Ace page fails
- **THEN** preserve navigation, diagnose privately and allow one explicit retry.

### Requirement: Form layout
The provider SHALL measure visible rows in order and preserve valid drafts.

#### Scenario: Form layout boundary
- **WHEN** available width or visible content changes
- **THEN** measure visible rows in order and preserve valid drafts.

### Requirement: Native color
The provider SHALL restore the original preview and ignore stale responses.

#### Scenario: Native color boundary
- **WHEN** a picker is cancelled or replaced
- **THEN** restore the original preview and ignore stale responses.

### Requirement: Sound selection
The provider SHALL recheck current eligibility and request playback only once.

#### Scenario: Sound selection boundary
- **WHEN** Play is activated
- **THEN** recheck current eligibility and request playback only once.

### Requirement: Toast lifecycle
The provider SHALL report each outcome once and reuse the sample renderer.

#### Scenario: Toast lifecycle boundary
- **WHEN** a queue overflows or expires
- **THEN** report each outcome once and reuse the sample renderer.

### Requirement: Icon decoration
The provider SHALL clear that decoration without changing other owners or input.

#### Scenario: Icon decoration boundary
- **WHEN** a recycled target loses an owner
- **THEN** clear that decoration without changing other owners or input.

### Requirement: Tooltip sections
The provider SHALL append once in stable priority order and retain foreign lines.

#### Scenario: Tooltip sections boundary
- **WHEN** providers contribute in different orders
- **THEN** append once in stable priority order and retain foreign lines.
