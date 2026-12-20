## Purpose

Keep simultaneous addon decisions attributable to the right owner while preserving native authority and player input.

## ADDED Requirements

### Requirement: One question has one outcome
The presentation SHALL accept input only for the current request and leave each other request explicitly deferred or dismissed.

#### Scenario: Competing requests
- **WHEN** an unrelated owner asks a question during another approval
- **THEN** the first remains actionable and the second receives an explicit busy result or cancellation

#### Scenario: Stale input
- **WHEN** a dismissed handler runs after another request opens
- **THEN** neither operation is authorized by the stale handler

### Requirement: Keep warnings truthful
The interface SHALL distinguish one-time effects, persistent exceptions and unavailable decisions.

#### Scenario: Changed subject
- **WHEN** the quote or item changes during review
- **THEN** the old response has no authority over the new item

#### Scenario: Simultaneous owners
- **WHEN** a sample and a warning target the same surface
- **THEN** the sample cannot replace a live warning or mutate the live item

#### Scenario: Failure
- **WHEN** a required helper fails
- **THEN** the host retains its data and dependent operations remain blocked until a successful retry
