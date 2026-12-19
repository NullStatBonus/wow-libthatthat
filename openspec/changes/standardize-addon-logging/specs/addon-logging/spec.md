## ADDED Requirements

### Requirement: Local histories

The library SHALL keep each caller's history independent and bounded, retaining original message text, numeric timestamps and duplicate records in insertion order without dispatching any chat.

#### Scenario: One standard line

- **WHEN** a host writes through a severity method, Log, Record, Add or Failure
- **THEN** enforce local `HH:MM:SS [Addon] [LEVEL] [Area] message` with TRACE, DEBUG, INFO, WARN, ERROR or FATAL and reject malformed fields

#### Scenario: Shared commands

- **WHEN** the host forwards a log, log clear, debug on or debug off request
- **THEN** call the host report or confirmation once or apply the selected debug state, reject unknown input and invalidate cancelled, stale or repeated clears

#### Scenario: Debug is disabled

- **WHEN** a host records ordinary history, debug and failure events with only debug off
- **THEN** ordinary history persists, debug skips storage and clocks, and the host receives the failure separately

#### Scenario: Storage changes

- **WHEN** an addon switches profiles or replaces its array
- **THEN** writes, trimming and confirmed clears operate on the current host array only

#### Scenario: Retain evidence

- **WHEN** recording starts or stops or a message is repeated
- **THEN** preserve exact markers and repeated entries and keep the configured format and clock

#### Scenario: Invalid sources

- **WHEN** storage, clock or limit is unavailable or invalid
- **THEN** reject the write without deleting history or emitting chat
