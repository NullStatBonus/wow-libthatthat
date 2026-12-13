# Spec Delta
## Purpose
Support one complete implementation per consumer while keeping data in the host.
## ADDED Requirements
### Requirement: Native presentation
The library SHALL build a scoped settings tree, pane headings, descriptive choice buttons and compact toasts inside supplied host containers.
#### Scenario: Profile change
- **WHEN** selection changes or the host rejects an edit
- **THEN** refresh from authoritative host state and never write on initial render
#### Scenario: Wrapped notification
- **WHEN** multiple toasts include long text and an optional icon
- **THEN** measure height, space them eight units apart and allow independent opacity
### Requirement: Version reporting
Hosts SHALL receive a fresh report for About and diagnostics from packaged pins and current LibStub registrations.
#### Scenario: Mixed copies
- **WHEN** a newer copy registers
- **THEN** distinguish embedded, active and missing library versions for LibThatThat and each supplied Ace module without guessing active revisions
### Requirement: Reproducible consumption
A consumer SHALL be able to assemble a pinned independent embed with license and metadata from a clean checkout.
#### Scenario: Integrity
- **WHEN** a file differs from its pin
- **THEN** reject the bundle and leave existing installations untouched
