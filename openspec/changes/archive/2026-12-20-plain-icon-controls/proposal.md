## Why

The rectangular background on a standalone icon can cover a transparent tracker or toolbar.

## What Changes

Draw icon-only commands without a button face by default. Retain a styled face on request, along with existing activation and focus behavior.

## Capabilities

### New Capabilities
- `icon-controls` defines visual states and the explicit face option for icon-only commands.

## Impact

This change stays on the private minor 17. Update all local copies together. Labeled commands, tracker disclosures and native controls keep their own styling.
