# shared-profiles Specification

## Purpose
This capability provides a standard Profiles page with a fixed layout for every addon. It handles action confirmations and sends each approved profile change to the host once.

## Requirements

### Requirement: Shared Profiles presentation
The library SHALL provide a Profiles descriptor with the same three groups and six rows for every host.

#### Scenario: Open from any settings route
- **WHEN** a host supplies a readable snapshot
- **THEN** LTT shows active name and Switch, Reset, New, Existing Profiles, Copy From and Delete in that order
- **AND** uses the settings viewport for narrow layouts without opening AceConfigDialog

#### Scenario: Prevent alternate Profiles UI
- **WHEN** the reserved ID or a Profiles path targets an Ace group, legacy opener or custom renderer
- **THEN** LTT shows an unavailable notice without calling those renderers or a fallback
- **AND** unrelated settings remain accessible

### Requirement: Single approval and authoritative writes
LTT SHALL own the confirmation for switch, reset, copy and delete, and SHALL delegate at most once to the host.

#### Scenario: Confirm a valid operation
- **WHEN** the owner, active key, permissions and target are still valid on acceptance
- **THEN** the host receives the operation and raw target once without a second prompt

#### Scenario: Reject a stale or canceled operation
- **WHEN** a lock, changed context, removed target, navigation, dismissal or revoked deletion invalidates an action
- **THEN** no write occurs

#### Scenario: Create a new profile
- **WHEN** a player submits a unique valid name
- **THEN** LTT requests creation and activation once without overwriting existing settings
