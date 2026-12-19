## ADDED Requirements

### Requirement: Per-call header color

The library SHALL retain the mint bracketed default and accept per-host header descriptors without changing the message body or exposing arbitrary markup.

#### Scenario: Separate addons

- **WHEN** one caller chooses a custom title color
- **THEN** both titles keep their brackets and the next string call still gets the default color

#### Scenario: Rejected header

- **WHEN** the color is malformed or a style override is requested
- **THEN** return nil and a reason without output
