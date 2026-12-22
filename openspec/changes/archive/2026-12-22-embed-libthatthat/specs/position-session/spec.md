## Purpose
Protect saved positions across interruption, stale callbacks and profile changes.

## ADDED Requirements

### Requirement: Isolated preview
NewMove SHALL guard each host preview with fresh identity and generation, allow only unlocked starts and recheck ownership and lock after candidate validation.

#### Scenario: Confirm
- **WHEN** Begin repeats then Done accepts a valid placement
- **THEN** preview once, stop, commit once, restore saved state and finish once

#### Scenario: Interrupted or obsolete
- **WHEN** cancelled, locked, invalidated or given a stale event
- **THEN** never write, clean up interrupted sessions and leave unrelated sessions untouched

#### Scenario: Fault or recursion
- **WHEN** a callback fails or reenters
- **THEN** refuse nested transitions, report errors, attempt remaining cleanup and never retry writes
