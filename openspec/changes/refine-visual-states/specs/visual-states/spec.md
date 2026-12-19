## Purpose

Keep interactive controls recognizable and preserve the meaning of a status without requiring color or sound.

## ADDED Requirements

### Requirement: Explicit focus and disabled state
LTT SHALL distinguish keyboard focus from hover and persistent selection. A disabled command SHALL remain labeled and inoperable.

#### Scenario: A player revisits a report
- **WHEN** a focused command becomes disabled, hidden, pooled or dismissed
- **THEN** its focus treatment and activation are cleared, the selected row remains identifiable and the next owner inherits no stale appearance

#### Scenario: Keyboard input
- **WHEN** a host deliberately focuses a shared action outside combat
- **THEN** the player sees a boundary, can leave via Escape and cannot trigger an unrelated command by interacting with a covered window or typing in an editor

### Requirement: Command emphasis and status
Ordinary actions SHALL retain the host style and a window MAY identify one primary footer command. Status text SHALL include a visible localized prefix alongside the color cue.

#### Scenario: A window has a recommended next step
- **WHEN** the host marks one action primary
- **THEN** that action uses Burnished Gold while siblings retain their style, order and handlers, and a duplicate primary or invalid flag is rejected

#### Scenario: Independent providers and warnings
- **WHEN** a player reads a warning or informational status in a Steel window alongside a differently styled addon
- **THEN** the status colors differ from selection gold and body cream, words convey the meaning in grayscale, and no style changes the other addon or its saved state
