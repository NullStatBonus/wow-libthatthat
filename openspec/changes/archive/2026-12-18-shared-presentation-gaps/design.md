## Context
Multiple independently installed addons share a LibStub provider. Two host issues require safe failure boundaries and reuse without copying whole pages.

## Goals / Non-Goals
Preserve existing defaults. Hosts supply content, decisions, callbacks, data and localization. No item discovery, protected actions or audio policy.

## Decisions
Recover at the existing page boundary. Compose persistent fields with measured rows to preserve drafts. Scope picker and tooltip replies to one generation. Use a separate opt-in alert controller over the same pooled stack. Pool decorations by target. Append to native tooltips without rewriting foreign regions.

## Risks / Trade-offs
Native hooks cannot be removed. Keep inert dispatchers, unregister providers and defer changed sections until a fresh tooltip build when append-only. Exercise both client flavors and manual native checks separately.

## Migration Plan
Gate by minor and methods. Retain earlier provider fixtures and rollback tests. Upgrade consumers only after tag and their own reviews.
