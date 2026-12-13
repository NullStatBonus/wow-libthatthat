## Purpose
Allow review of the chosen presentation across all five addon hosts before implementation.
## ADDED Requirements
### Requirement: Chosen appearance
The browser preview SHALL represent all 45 selected treatments and support review by host.
#### Scenario: Inspect a scene
- **WHEN** the reviewer navigates to an addon
- **THEN** show its selected components with example data and identify the covered decisions
### Requirement: Independent interactions
Example actions SHALL stay in the browser.
#### Scenario: Alternative vendor
- **WHEN** an eligible row arrow is clicked
- **THEN** show alternate sellers without activating the row default
#### Scenario: Checklist
- **WHEN** a Do or Expect box is toggled
- **THEN** update only the example tick and leave the verdict untouched
