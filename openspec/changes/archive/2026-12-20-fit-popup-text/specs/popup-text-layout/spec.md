## ADDED Requirements

### Requirement: Native copy windows use the full text viewport
A native copy window SHALL reserve its header, hint and actions, and give the resulting height to selectable text. It SHALL preserve a single vertical scroll owner for the report.

#### Scenario: Replace long content with a short report
- **WHEN** the owner opens a long report, scrolls, then opens a short report
- **THEN** the new editor fills the visible area at offset zero and the report can be selected and dismissed

#### Scenario: Change the available height
- **WHEN** a popup is resized
- **THEN** short text fills the new viewport and longer text remains accessible through the window scrollbar

### Requirement: Multiline controls accept a remaining height
A multiline field SHALL accept an optional finite nonnegative remaining height in UI units. Omitting the argument SHALL preserve the original field sizing. Invalid heights SHALL leave the current control unchanged.

#### Scenario: Paste with status and actions
- **WHEN** a host allocates remaining space and refreshes after typing
- **THEN** the field reserves preview and actions, leaves a minimum 48-pixel editor, retains the draft and never submits it

#### Scenario: Explicitly bounded history
- **WHEN** the host supplies a height on one refresh and omits it on the next
- **THEN** bounded history uses the supplied space and then returns to its configured height
