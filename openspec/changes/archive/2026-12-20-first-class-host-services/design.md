# Design

## Context

The 16 shell retrieves Ace GUI, Registry and Dialog eagerly. The starter couples loading and storage to those components. See [the proposal](proposal.md) and [the three choices](../../../../tasks/ux-foundation/plan.md#three-backends-one-experience).

## Goals / Non-Goals

A single feature definition opens and closes cleanly under three host loaders. Keep existing registered behavior. Exclude new profile managers, automatic conversion of user data, global service detection, secondary renderers and gameplay logic.

## Decisions

- Select the loader during generation. Dynamic global detection would let another installed addon choose services. Scope event registration and cleanup to the host. Compare one real merchant-close declaration across the three loaders.
- Generate AceDB and CallbackHandler for managed settings. A bare AceDB can silently drop notifications. A missing dependency must block opening the affected store before any write. Leave existing writers alone.
- Use an explicit LTT-only settings path and isolate registration from shell layout. Automatic interpretation of arbitrary Ace settings would duplicate dispatch and confirmation logic.
- Keep keyboard capture limited to deliberate interaction. Check propagation on transitions as well as idle states. Exercise lockdown without synthesizing live keyboard input.
- Keep native transactions under host control. A busy prompt must produce an explicit deferral or settle the prior request before replacement.

## Risks / Trade-offs

Version skew can bind an unexpected library. Inventory the files actually loaded, test real version selection, and keep rollback on the same saved fixture. Preserve a frozen 16 caller and test both orders. The two simulated clients can find handler regressions. Record actual movement, combat, visual parity and persistence separately for the owner's combined in-game check.
