## ADDED Requirements

### Requirement: Coordinated companion windows
The library SHALL show registered windows beside a visible host, keep them inside the available screen space, and prevent overlap between companions on that host.

#### Scenario: Shared merchant window
- **WHEN** two addons register windows and only one fits beside the merchant
- **THEN** the user can switch between them without closing the merchant

#### Scenario: Host moves or closes
- **WHEN** space changes or the host is reopened
- **THEN** placement is recalculated and any visit-only dismissal resets on reopening

### Requirement: Host-owned content
The library SHALL provide configurable size and background opacity, title, close control and optional settings, tabs, scrolling, pagination, detail, status and actions.

#### Scenario: Browse the companion
- **WHEN** the player navigates tabs or pages
- **THEN** the selected state changes and the host receives the selection to render its content

#### Scenario: Tutorial integration
- **WHEN** a tutorial targets a companion control
- **THEN** the tooltip can highlight it without replacing the control handler
