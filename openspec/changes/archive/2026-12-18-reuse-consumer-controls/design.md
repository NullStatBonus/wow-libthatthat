## Context

Independently installed hosts may encounter different active library versions.

## Goals / Non-Goals

Replace private edits with composition. Preserve host data, profile ownership and secure actions.

## Decisions

Read both manifests and compare order and hashes before shipping. Query LibStub on demand. Keep default tracker behavior, opt into compact rows and route each secondary click independently. Reuse validation for exact entry.

## Risks / Trade-offs

Check clipping, focus and obsolete callbacks under both client flavors. Keep previous versions as real regression fixtures.
