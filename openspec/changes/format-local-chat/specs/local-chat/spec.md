## ADDED Requirements

### Requirement: Compose a local reply

The library SHALL return one mint bracketed localized title followed by host-supplied content, without writing chat, changing host state or adding event handlers.

#### Scenario: Literal text with trusted links

- **WHEN** the host passes literal text, including markup, and explicitly supplies a valid game link
- **THEN** literal pipes are escaped once and the complete game link survives unchanged

#### Scenario: Invalid input

- **WHEN** a title or body is empty, a control character breaks a line or an explicit link is malformed
- **THEN** return nil and a reason without a partial reply

#### Scenario: Mixed providers

- **WHEN** minor 12 loads before or after an older embed
- **THEN** existing callers remain usable and a fresh lookup returns the formatter from the newest provider
