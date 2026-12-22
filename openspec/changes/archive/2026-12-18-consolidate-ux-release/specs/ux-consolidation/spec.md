## ADDED Requirements

### Requirement: Authoritative controls
The library SHALL ignore obsolete picker writes and restore rejected slider values without invoking the setter twice.

#### Scenario: Recycled controls
- **WHEN** a control is cleared and reused before an old answer arrives
- **THEN** only the current session can change the value

### Requirement: Reachable actions
The library SHALL keep confirmation actions reachable, hide unused scrollbars, avoid duplicate dropdown indicators and release failed drawer opens.

#### Scenario: Content changes
- **WHEN** eligibility or available height changes
- **THEN** text can scroll independently of the confirmation footer

### Requirement: Independent hosts
The library SHALL support per-field appearance capabilities and preview the resolved host style without saving.

#### Scenario: Mixed load
- **WHEN** a newer compatible embed loads after a control was created
- **THEN** existing controls remain usable and new controls support the active capabilities
