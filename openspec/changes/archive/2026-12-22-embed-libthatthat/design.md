# Design

## Context
Hosts already own rendering and persistence. Ace and frame creation stay outside this dependency.

## Goals / Non-Goals
Test behavior and integration cost without migrating hosts, adding widgets or sharing settings.

## Decisions
Use explicit role callbacks with a visibility flag for decoration. Avoid tree traversal and stale caches. Keep session state in per-controller closures, reject recursive entry and protect each cleanup step independently. Use a fresh token per profile transition because profile identity can recur. Keep the LibStub table stable and old controllers self-contained. Exercise real LibStub and synthetic compatible revisions in isolated Lua environments.

## Risks / Trade-offs
Callback errors can leave partial paint or a completed write. Repaint or reread host state. A newer embed can mask a bad package, so verify each clean tree first.

## Migration Plan
Compare fixture costs separately. Require separate approval and client checks before pilots. Revert host calls independently of registry version.

## Open Questions
None for this candidate.
