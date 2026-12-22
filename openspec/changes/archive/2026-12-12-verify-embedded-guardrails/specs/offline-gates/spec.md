## Purpose
Verify embedded library behavior offline without relying on any live consumer.
## ADDED Requirements
### Requirement: Client matrix
CheckThat SHALL exercise each packaged host independently on both supported clients.
#### Scenario: Fresh build
- **WHEN** the offline gate runs
- **THEN** test both client manifests and both packaging styles under strict CheckThat checks
### Requirement: Independent guardrails
Conftest SHALL check fresh observations independently of standard test assertions.
#### Scenario: Incomplete or incorrect evidence
- **WHEN** a required observation is missing, malformed or contradicts the contract
- **THEN** reject it even if the standard assertions pass
