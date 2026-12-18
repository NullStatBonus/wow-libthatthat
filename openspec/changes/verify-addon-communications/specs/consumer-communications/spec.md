## ADDED Requirements

### Requirement: Chat observations
The harness SHALL compare actual host replies and evidence on both clients.

#### Scenario: Duplicate reply or unrelated help
- **WHEN** a second acknowledgement or generic help is substituted for an expected outcome
- **THEN** the target check rejects the reply

### Requirement: Cross-addon merchant evidence
The harness SHALL distinguish submitted requests from observed outcomes and identify current host defects.

#### Scenario: A protected stack or offer changes
- **WHEN** the protection or bundle changes before the host action
- **THEN** record actual callbacks and distinguish a linked reproduction from a passing safety check

#### Scenario: Independent installation
- **WHEN** a participant is unavailable
- **THEN** run the remaining supported paths without reading private sources in public CI
