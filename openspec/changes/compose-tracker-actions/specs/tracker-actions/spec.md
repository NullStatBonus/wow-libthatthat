## ADDED Requirements

### Requirement: Isolate tracker actions
The tracker SHALL preserve selection when expanding or opening a menu and release deliberate keyboard capture when dismissed.

#### Scenario: Reuse a compact row
- **WHEN** the host filters a fourteen-row page at width 380 and activates a side control
- **THEN** only the visible eligible action runs and the selected step stays unchanged

#### Scenario: Size a vendor HUD
- **WHEN** the content fits the supplied maximum
- **THEN** the measured tracker uses no scrollbar gutter or keyboard capture
- **AND** delayed range updates cannot show a bar or consume the wheel unless paging is requested
- **AND** overflowing content restores the scrollbar and wheel until it fits again

### Requirement: Return to an eligible owner
The view SHALL reject stale field edits and preserve the collection path only while it belongs to the same visible owner.

#### Scenario: Return after deletion
- **WHEN** the host removes an inspected item before returning from its drawer
- **THEN** the inspector stays closed and focus remains with the active input

### Requirement: Preserve the pressed target
LTT SHALL reject a held click across reuse of a tracker, list, or menu control.

#### Scenario: Change a visible row
- **WHEN** a different key occupies the control before release or another menu replaces it
- **THEN** no action is dispatched to the replacement

### Requirement: Keep tracker icons legible without button borders
Tracker side buttons SHALL default to no idle fill or border. The author can toggle the borders while preserving focus, the current selection and the expanded state. Icons SHALL keep a localized action name.

#### Scenario: Use the compact tracker at different scales
- **WHEN** a player expands a group using the chevron and opens a vendor picker on another row
- **THEN** two continuous strokes turn down on the open group and point right on the picker
- **AND** a reused button hides old strokes when the host supplies a title instead
- **AND** switching outlines never hides the focus ring or selects the row
