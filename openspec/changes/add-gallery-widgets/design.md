## Context

The gallery is an approved interaction reference. A host embeds one library file and resolves a provider at use time. Several addons may share that provider.

## Goals / Non-Goals

Reuse existing window, menu, tracker, row and form behavior. Keep providers independent of application data and scheduling. No game-event broker, profile database, import parser or new runtime dependency.

## Decisions

- Extend tables with optional sorting and targeted invalidation. Use a separate measured list for variable extents so uniform tables keep the fixed-height path.
- Keep pending refresh and search work per controller. Discard stale requests after hide or rebind. Use stable IDs instead of row positions.
- Make eligibility, menu state, aliases and field locations opt-in. Resolve settings against the current render. Keep raw Ace controls private.
- Convert position offsets to parent units without saving. The host chooses when to commit through NewMove.
- Separate selectable text, editable drafts and copy windows. Keep progress labels independent of the track. Hosts supply localized content and decide when the operation ends.

## Risks / Trade-offs

Content can arrive after reuse. Cancellation and rebind tests cover stale work. Layout depends on fonts, client scale, cursor and real clipboard behavior. Keep native review separate. Frozen minor 14 and both load orders verify provider changes.
