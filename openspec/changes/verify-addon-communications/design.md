## Context

The existing matrix checks old LibStub embeds. Keep those inputs and use real sibling addon archives for the new behaviors.

## Goals / Non-Goals

Prove the local command and merchant paths with deterministic synthetic state. No game access or production changes.

## Decisions

Use CheckThat and both dependency orders. Public runs omit private SellThat. Distinguish current observations from proposed behavior and expose exact known failures in the test report. Unexpected failures and changes in a known observation require review.

## Risks / Trade-offs

Simulations cannot establish protected behavior or server responses. Record native checks separately. Avoid coupling fixes to a new LTT release.

## Migration Plan

Advance each host pin with its assertions and remove resolved exceptions. Roll back the matching tests and pin together.
