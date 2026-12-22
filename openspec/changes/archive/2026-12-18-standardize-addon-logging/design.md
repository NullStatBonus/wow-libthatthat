## Context

Closest Vendor and Don’t Do That use unprefixed timed messages. KeepThat and SellThat store area-prefixed strings. CheckThat records timed area messages. Three hosts also retain session failures separately.

## Goals / Non-Goals

Reuse formatting and history mechanics. Keep player commands, persistence, failure policy, export, privacy and confirmation local. No new required dependency, global logger, automatic chat echo or settings screen.

## Decisions

Use a bound table or a live getter for the host array. All entries include the same local HH:MM:SS prefix. Supplying a separate numeric clock selects the timestamped storage envelope. Host report and confirmation callbacks support log commands. Use explicit functions for debug state, failure delivery and viewer refresh. Keep a single formatter for all bracketed headers, with an optional descriptor and no shared mutable theme.

## Risks / Trade-offs

Validate options before mutating history. Skip debug work while disabled and protect callbacks. Keep late-bound stores and exact marker strings. A host must vet game links and confirm any destructive clear.

## Migration Plan

Adopt in a host at a time after checking for the required methods. Preserve old safe paths with older providers. Existing logs require no conversion. Restore the old embed and bindings to roll back.
