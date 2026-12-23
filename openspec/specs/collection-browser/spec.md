# collection-browser Specification

## Purpose
This capability displays item collections in Tree, Ledger, and Gallery views with shared search. It keeps selection across layout changes and opens a detached inspector for item details.

## Requirements

### Requirement: Switchable collection views
The browser SHALL default to Tree and offer Ledger and Gallery with common search and item data.

#### Scenario: Switching layouts
- **WHEN** the user switches layouts
- **THEN** retain the query, selected group and item, restore compatible offsets and invoke the mode handler once
#### Scenario: Independent inspection
- **WHEN** a user inspects a gallery tile or ledger row
- **THEN** one reusable detached inspector displays the same details and closes independently
#### Scenario: Mark an item
- **WHEN** the user changes an eligible category
- **THEN** invoke one setter keyed by item and category, independent of profession, with no writes on refresh
