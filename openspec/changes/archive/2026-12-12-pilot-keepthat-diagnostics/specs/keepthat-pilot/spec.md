## Purpose
Trial a shared copy window without changing KeepThat inputs or writing to consumer checkouts.
## ADDED Requirements
### Requirement: Reversible pilot
The build SHALL produce a standalone KeepThat package with the pinned embed on both clients.
#### Scenario: Report
- **WHEN** slash or settings opens diagnostics
- **THEN** show the unchanged report with translated title and hint through the minor 2 helper
#### Scenario: Existing operations
- **WHEN** a probe opens or the helper is missing, outdated or fails to open
- **THEN** use the original host window and avoid duplicate windows or data changes
