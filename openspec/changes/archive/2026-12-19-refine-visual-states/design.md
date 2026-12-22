# Design

## Context

UX-9 in #50 and #59 requires visible keyboard focus, plain-language cues and safe dismissal. Minor 13 uses a warm hover for all palettes, reuses that highlight for keyboard focus and dims the whole disabled command.

## Goals / Non-Goals

Make actions legible on black and charcoal, preserve host settings and distinguish focus from selection. Keep existing navigation, protected actions, user data and walkthroughs out of scope.

## Decisions

Compare three interactive treatments with the same synthetic tasks before coding. Keep the existing command painter, semantic status stripe and window stack. Put visible focus on existing keyboard paths. Offer deliberate focus on window footer actions without binding a global key. Opt into gold with a single boolean on one footer entry. Never infer intent from a translated label. Scope any Ace decoration to the lease.

## Risks / Trade-offs

A bright fill can obscure a focus ring. Verify all three styles and grayscale. Exercise disabled reasons, pool reuse, edits, overlays and combat. Keep simulations separate from native sign-off. Freeze the corrected minor 13 runtime for rollback and mixed-provider checks.
