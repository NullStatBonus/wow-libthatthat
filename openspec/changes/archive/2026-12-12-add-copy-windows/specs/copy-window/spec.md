## Purpose
Present exact host-provided text for manual copying without owning any host data.
## ADDED Requirements
### Requirement: Host-owned copy views
Each controller SHALL isolate its host, validate input and show a focused, selected, read-only copy of the supplied text with a host title and hint.
#### Scenario: Multiline and short values
- **WHEN** a host supplies diagnostics, structured export or a single-line quick copy
- **THEN** preserve the text exactly, reject edits and support Escape while focused
#### Scenario: Replacement and cleanup
- **WHEN** a view closes, is replaced or a compatible library upgrades
- **THEN** avoid stale callback effects, restore leased scripts, and leave other hosts operational
#### Scenario: Missing or failing widgets
- **WHEN** rendering fails or the dependency is incompatible
- **THEN** return a failure for host fallback and attempt cleanup without exposing data in chat
