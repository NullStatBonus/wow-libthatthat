## ADDED Requirements

### Requirement: Resizable controls retain a clear purpose

The library SHALL display one active settings page title and offer compact value, action, disclosure and navigation layouts while preserving existing host callbacks.

#### Scenario: A window crosses a layout boundary
- **WHEN** a player narrows and widens Settings or a report
- **THEN** help stays visible, the picker or heading identifies the active page, and resizing commits no edits
- **AND** short controls remain bounded and report destinations retain their positions when a summary changes

#### Scenario: The first visible destination follows a row gap
- **WHEN** only the gap below a navigation row remains at the top
- **THEN** the next visible destination anchors the list through a refresh

### Requirement: Regression coverage is verified per install

The offline suite SHALL require each reviewed layout case exactly once per simulated client for each fresh direct and XML installation.

#### Scenario: A case disappears
- **WHEN** one client's result set omits a layout case or replaces it with a duplicate
- **THEN** the check fails even if every other case succeeds
