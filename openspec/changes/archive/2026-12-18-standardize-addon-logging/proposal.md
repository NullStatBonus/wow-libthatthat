## Why

The five addons all retain bounded local evidence, but their storage, clocks and debug policy differ. Existing chat routes also have different title colors. Standardize the shared behavior in LTT #48 and #49 without replacing host decisions or saved data.

## What Changes

- Add a per-host logger for normal records, opt-in debug, failures, trim and clear.
- Accept optional chat title colors while preserving string calls.

## Capabilities

### New Capabilities

- `addon-logging` provides local history operations.

### Modified Capabilities

- `local-chat` gains explicit header options.

## Impact

The pending minor 12 release, offline and native review addon, documentation and compatibility fixtures. Hosts choose when to dispatch and retain their existing clocks and storage.
