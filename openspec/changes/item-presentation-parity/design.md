## Context
Pooled regions belong to their drawing parent. Tooltip dispatchers and registered sections can survive LibStub upgrades.

## Goals / Non-Goals
Expose independent tint depth and one refresh per effective Shift transition. Hosts retain item discovery, classification and combat deferral.

## Decisions
Validate drawing options before allocation. Keep the anchor independent of the drawing parent. Share one modifier listener with reference-counted registrations. Preserve live minor 10 section registries. Prefer native redraw and allow an explicit host fallback.

## Risks / Trade-offs
Some tooltips lack a safe refresh. Invalidate late replies and wait for the next native build if necessary. Never simulate hover or strip unrelated lines. Synthetic tests do not establish third-party layering.

## Migration Plan
Capability check on each host, retain old paths until native parity and verify both upgrade orders.
