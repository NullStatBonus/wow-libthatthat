# ace-settings Specification

## Purpose
This capability displays a themed settings window with shared navigation and host pages. It delegates storage and option handlers to the host and optional Ace3 services.

## Requirements

### Requirement: Shared visible presentation
The library SHALL display a standalone themed settings frame using optional Ace3 services with grouped navigation, compact selection, responsive cards, scrolling and host-specific bodies.

#### Scenario: Choose or toggle
- **WHEN** a player selects one strategy or toggles either material category
- **THEN** selected marks and help update while retaining the host's single or independent selection semantics

#### Scenario: Custom view
- **WHEN** the host selects a custom page
- **THEN** the shared title and navigation remain and the host controls its content

### Requirement: Preserve configuration
The library SHALL delegate storage and operations to the host and Ace3, preserve profile data and allow fallback only for ordinary pages. Reserved Profiles routes SHALL never render through Ace or a host fallback.

#### Scenario: Read without writes
- **WHEN** a player opens, navigates, resizes, refreshes or closes settings without editing
- **THEN** saved values, including false, zero and unknown keys, remain unchanged

#### Scenario: Edit once
- **WHEN** a player edits an option
- **THEN** its original validation, confirmation and handler path apply once, including inherited methods

#### Scenario: Failure
- **WHEN** initialization fails or a required widget is unavailable
- **THEN** partial UI is cleaned up and unrelated settings remain reachable and unavailable Profiles has no legacy opener
