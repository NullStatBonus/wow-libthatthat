## Context
Samples already cover direct and XML embedding. CheckThat 1.4.0 supports standalone offline Lua tests.

## Goals / Non-Goals
Exercise packaged hosts and fail closed on malformed evidence. No in-game plan, production instrumentation or sibling writes.

## Decisions
Build fresh temporary packages from pinned sources for both fake clients. Keep standard assertions, CT tests and holdout observations in separate files. Evaluate raw observable outcomes in Rego. Include negative policy tests and run all gates by default.

## Risks / Trade-offs
Fake clients cannot establish visual or clipboard behavior. Missing developer tools should fail clearly.
