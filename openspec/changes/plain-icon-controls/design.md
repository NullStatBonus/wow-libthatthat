## Context

The owner requested plain icon-only controls. The shared command face and the normal list highlight both draw rectangles.

## Goals / Non-Goals

Keep feedback near the glyph and preserve the full hit target. Leave tracker artwork, Blizzard buttons and labeled actions unchanged.

## Decisions

Build bare icons without either rectangular highlight. Use short gold hover and press lines and a cyan focus line. The existing button style applies when the host passes `outline=true`.

## Risks / Trade-offs

A reusable region can survive a texture replacement. Check all visible regions on both clients, including after refresh and opacity changes.
