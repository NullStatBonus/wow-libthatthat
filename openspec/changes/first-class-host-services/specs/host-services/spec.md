# Host services

## Purpose

Authors can change host initialization without rebuilding screens, duplicating game events or changing saved settings.

## ADDED Requirements

### Requirement: One feature across supported host services
A generated addon SHALL support the same feature logic under native WoW, Ace3 and Foundry startup and registration. Existing addons SHALL keep their own storage and eligibility policies.

#### Scenario: Generate and rebuild a managed addon
- **WHEN** an author generates a managed addon using defaults and then rebuilds with either alternate loader
- **THEN** feature source, commands, page identities and saved profile values stay identical
- **AND** login and each declared event are handled once after disable and re-enable

#### Scenario: Dependency failure
- **WHEN** service metadata is invalid, missing or in the wrong order
- **THEN** packaging reports the problem before publishing output
- **AND** an incompatible active service cannot create a new database or overwrite existing data

### Requirement: Consistent presentation
LTT SHALL present shared pages, profiles, import and copy without an Ace GUI dependency on the new path. Existing registered pages SHALL keep their established route.

#### Scenario: Render and edit
- **WHEN** a player opens a standard page without a legacy renderer and changes one eligible field
- **THEN** the edit applies once and a refresh performs no additional writes

#### Scenario: Import and dismiss
- **WHEN** a player rejects a draft or closes a report
- **THEN** no import occurs and valid focus returns to the invoking surface

### Requirement: Bounded input and approval
Passive surfaces SHALL relinquish keyboard capture. The host SHALL settle or explicitly defer conflicting decisions without authorizing a second action.

#### Scenario: Combat and reuse
- **WHEN** an action menu reopens during combat after Escape or combat starts during navigation
- **THEN** movement and chat remain usable and no stale selection runs

#### Scenario: Expired approval
- **WHEN** a merchant closes while a decision is pending or a second prompt competes
- **THEN** the host receives a cancellation or explicit deferral as appropriate and a stale click performs zero actions
