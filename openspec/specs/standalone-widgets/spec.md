# standalone-widgets Specification

## Purpose
This capability provides reusable UI controls that attach to any addon frame. These controls work without a settings page, a library window, or Ace3.

## Requirements

### Requirement: Independent widgets
The library SHALL provide controls under any addon-owned parent without requiring a settings page, window or Ace.

#### Scenario: Resize a toolbar
- **WHEN** the host changes data or dimensions
- **THEN** redraw without invoking any business actions

#### Scenario: Select a day
- **WHEN** a player chooses a day including a recorded zero
- **THEN** dispatch its key once and preserve exact host values

#### Scenario: Show a passive history
- **WHEN** a sampled history includes gaps
- **THEN** preserve discontinuities and let the parent receive all input

#### Scenario: Reuse a list or chart
- **WHEN** the host shrinks or clears the dataset
- **THEN** hide unused visuals and remove stale interactions
