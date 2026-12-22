## Why

The five hosts need one LTT settings surface for slash commands, game categories, scoped edits and decisions. [M3](../../../../tasks/ux-foundation/todo.md#m3) addresses #4, #75, #77, #78 and #85.

## What Changes

- Route category actions to the same window. Offer opt-in registry access independent of that launcher.
- Compose native forms and bind explicit paths from existing registrations. Preserve host validation and scope.
- Use the [approved Wrap and Expand layouts](../../../../docs/foundation/settings.html#kt/compare) and one LTT confirmation for each eligible destructive action.

## Capabilities

### New Capabilities

- `settings-routes` covers shared launchers, form binding and registered decisions.

### Modified Capabilities

None. Retain existing callers and the exclusive Profiles renderer.

## Impact

Minor 17 remains independently embeddable. No new required dependencies or saved data. Measure representative settings workloads on both clients.
