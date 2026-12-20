## Context

The legacy surface painter has three channels. Trigger labels, focus, selected marks and detached menus have different lifetimes.

## Goals / Non-Goals

Expose scoped presentation, preserve old defaults and keep the host as the only action owner. Defer theme selection and global skins.

## Decisions

Use the existing role order and an optional final edge argument. Install `SetOpacity(background, text, icon, edge)` on supported controllers. Calling without arguments returns control to the original paint rules. Omitted edge follows background. Focus, selection, hover and chart data stay separate. Reapply on rebind and clear bindings when the owner releases them.

Secondary emphasis is opt-in. Use LTT command hit rectangles, tooltips and keyboard handling. Keep Raised Steel and both alternate palettes for regular commands. Retain the native Close template on addon-owned headers.

## Risks / Trade-offs

Zero text can leave unlabeled commands. Remove unidentifiable hit targets and dismiss detached menus. Preserve meaningful icon commands. Check repeated binding, isolated hosts, short labels and long translations on both simulated clients. Reserve true native contrast, secure input and tooltip behavior for the live handoff.
