# Proposal

## Why

A supply tracker should need one set of screens whether its host starts with native WoW, AceAddon or Foundry. Today an LTT settings window acquires three Ace UI services before opening even a fully rendered Home page. A hidden menu can retain consumed keyboard input when reused in combat.

## What Changes

- Generate host startup, event cleanup, an optional managed store and an inventory for each setup.
- Separate shared settings and report presentation from the existing Ace compatibility path.
- Constrain keyboard capture and prompt lifetime in the audited flows.
- Verify the same behavior in Era and Forever. Preserve independently shipped callers.

## Capabilities

### New Capabilities

- `host-services` covers generated service selection and shared interaction lifetime.

### Modified Capabilities

None. Keep the existing LibStub major and legacy routes.

## Impact

Affects the embedded library, starter, packaging checks, fixture packages and guides. Keeps gameplay, protected input, eligibility and SavedVariables under addon ownership. M1 of the [UX foundation](../../../../tasks/ux-foundation/todo.md#m1) depends on the baseline review.
