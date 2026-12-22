## Why
Existing Lua fixtures need independent checks against CheckThat clients and separately maintained invariants.

## What Changes
Run both sample hosts through ct test and evaluate independent observations with Conftest.

## Capabilities
### New Capabilities
- `offline-gates` covers client matrix and holdout verification.

### Modified Capabilities

## Impact
Developer tools only. No in-game CT dependency, standalone library TOC or addon changes.
