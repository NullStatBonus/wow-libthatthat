## Context

Four addons send local replies differently. Raw text may contain WoW markup. Trusted game links must remain clickable.

## Goals / Non-Goals

One pure dot-call helper. No global listener, storage, timers, printing, command routing or message policy.

## Decisions

Use plain strings for raw text and an explicit link segment for a complete host-supplied game link. Escape pipes in text exactly once. Reject an invalid segment atomically. Keep the bracketed title separate from localized content. The interactive review approved the mint title, literal text, clickable links and quiet rejection.

## Risks / Trade-offs

A structural check cannot verify game data or provenance. Callers must obtain links from trusted sources. Only native play can confirm rendering and interaction.

## Migration Plan

Resolve the active provider at use time. Retain existing local output on older clients until the host adopts the new pin. Revert by restoring the prior embed and caller.
