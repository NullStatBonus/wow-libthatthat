## Why
KeepThat #82 and #83 expose duplicate presentation code and a settings failure that opens a second shell. SellThat and other independent hosts need the same primitives.

## What Changes
Add optional settings recovery, forms, native color, sound, rich notifications, icon decorations and tooltip sections in minor 10 (#31–37).

## Capabilities
### New Capabilities
- `shared-presentation`: resilient composition across independently loaded hosts.

### Modified Capabilities
None.

## Impact
Single embedded Lua provider, public samples, offline matrix and adoption documentation. No changes to saved data, gameplay, packaging dependencies or host releases.
