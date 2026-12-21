## ADDED Requirements

### Requirement: Icon-only command appearance

An icon-only command SHALL show its glyph without a background, rim or rectangular state overlay by default. Its hit target, tooltip, selection and activation rules SHALL remain intact.

#### Scenario: Bare icon

- **WHEN** the player hovers, presses or focuses an icon-only control
- **THEN** a short line gives feedback beside the glyph and no rectangular highlight appears

#### Scenario: Opacity and focus

- **WHEN** the host sets explicit fill and edge opacity on a bare icon
- **THEN** the control stays bare and retains its selection and keyboard cues while the glyph remains visible

#### Scenario: Styled command

- **WHEN** a host creates an icon-only command with `outline=true` or a labeled button with an icon
- **THEN** the normal styled button face and focus ring remain available
