## ADDED Requirements

### Requirement: Keep the inspected record
The UI SHALL keep a detail keyed to the selected record across resizing, sorting and refresh.

#### Scenario: Move from wide to compact
- **WHEN** the selected record moves after sorting and the screen shrinks
- **THEN** the drawer displays that record and Escape returns to its row

#### Scenario: Record removed
- **WHEN** a refresh removes the inspected record
- **THEN** the user receives an explanation without an implicit replacement

### Requirement: Keep comparisons truthful
The UI SHALL distinguish unknown, protected, zero and signed data and keep game actions under host control.

#### Scenario: Empty day
- **WHEN** an empty day is inspected
- **THEN** the view reports no record and leaves the measured total unchanged

#### Scenario: Close an attachment
- **WHEN** a companion closes during a review
- **THEN** no merchant or auction operation fires
