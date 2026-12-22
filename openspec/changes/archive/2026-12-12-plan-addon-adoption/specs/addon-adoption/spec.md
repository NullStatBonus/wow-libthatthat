# Spec Delta
## Purpose
Define independent integration handoffs and verifiable version reporting.
## ADDED Requirements
### Requirement: Adoption issues
Each handoff SHALL identify host files, approved appearance, release pins, tests and rollback.
#### Scenario: Mixed embeds
- **WHEN** another addon registers a newer minor
- **THEN** the issue requires About and diagnostics to report the original embedded version and current active version of LibThatThat and each Ace3 module separately
#### Scenario: Publication
- **WHEN** the issue set is published
- **THEN** link four consumer issues to one release tracker and leave CheckThat untouched
