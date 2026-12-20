## ADDED Requirements

### Requirement: Shared entry
An addon SHALL be able to open its existing LTT window from a category or command independently of the registry.

#### Scenario: Duplicate category
- **WHEN** registration repeats and the player follows a category action
- **THEN** the designated page opens once without an intermediate options UI

#### Scenario: No category API
- **WHEN** registration is unavailable
- **THEN** command entry remains usable

### Requirement: Explicit field binding
LTT SHALL render only declared fields, preserve callback identity and show an actionable failure on an invalid path.

#### Scenario: Independent choices
- **WHEN** a player changes a location and then resizes or disables the group
- **THEN** one setter runs and all hidden or disabled choices keep their saved values

#### Scenario: Missing path
- **WHEN** a registered field is missing
- **THEN** the page reports the field and offers recovery without presenting a partial form

### Requirement: Single decision
A registered destructive action SHALL check the original scope, availability and target before dispatch.

#### Scenario: Stale or cancelled action
- **WHEN** a target changes or the player cancels
- **THEN** no operation occurs

#### Scenario: Owner, handler or target changes during a press
- **WHEN** an option, location key, profile, action target or registered handler changes before release
- **THEN** the held action cannot edit the new subject and a fresh eligible press works
- **AND** a question from another addon releases LTT text focus without committing the draft or disturbing chat

#### Scenario: Acceptance
- **WHEN** the player explicitly approves an eligible action
- **THEN** the original callback runs once without an Ace prompt
