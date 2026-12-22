## Purpose
Allow each host to ship a complete compatible copy without a separate install.

## ADDED Requirements

### Requirement: Compatible registration
The single file SHALL require LibStub 2 before registration and preserve compatible live objects.

#### Scenario: Mixed versions
- **WHEN** copies load in either order or during a preview
- **THEN** highest minor wins in place per major and existing sessions still complete

### Requirement: Self-contained packages
Each sample SHALL load pinned dependencies before host code independently for Vanilla 11509 and Camelot 16001.

#### Scenario: Solo package verification
- **WHEN** direct and XML packages are inspected independently
- **THEN** reject missing, stale, misordered, wrong-case or extra files before combined trials
