## Context

Owners keep logical IDs, current step, menus, validation and gameplay. Pooled rows have shorter lifetimes than those IDs.

## Goals / Non-Goals

Provide opt-in actions in the existing tracker and safe routes through reusable views. Preserve passive keyboard behavior. Exclude game hooks, secure actions and host selection policy.

## Decisions

Use the approved split layout. Keep boxed plus/minus distinct from current-step status. Also support chevron and folder without changing hit areas. Measure at full width before reserving a scrollbar for a fitted HUD. Bind field requests to current scope and make collection returns single use.

## Risks / Trade-offs

A row can change identity while a menu is open. Invalidate temporary anchors on repaint. Simulations can test dispatch but native focus and layering require live checks.
