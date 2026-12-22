## Context

Independent addons may construct UI before another copy wins LibStub registration.

## Goals / Non-Goals

Preserve old instances and host decisions. No shared saved state or purchase actions.

## Decisions

Keep callbacks scoped to their originating edit. Re-read authoritative values after rejection. Constrain overflow inside content regions. Preserve legacy indicator overrides. Use optional field descriptions and resolved preview styles so callers need no child mutations.

## Risks / Trade-offs

Test mixed versions and both initialization orders. If appearance pilots fail, defer both additions. Pin builds independently and restore the previous package on rollback.
