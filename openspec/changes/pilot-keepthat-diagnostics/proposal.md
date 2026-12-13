## Why
Prove the shared window on KeepThat's two report entry points before adopting it elsewhere.

## What Changes
Build a reversible local pilot from a pinned KeepThat snapshot. Preserve the report generator, localized strings, profile data, probe, and copy-link path.

## Capabilities
### New Capabilities
- `keepthat-pilot` loads the library independently and selects the shared report renderer with local fallback.

### Modified Capabilities

## Impact
Local staging and patch only. No sibling writes, publishing or CheckThat activity.
