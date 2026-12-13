# Design
## Context
Four consumers share LibStub. The newest loaded compatible minor may differ from every other addon's embedded version.
## Goals / Non-Goals
Prepare self-contained GitHub issues for separate sessions, starting with KeepThat. No migrations, publishing library code, or CheckThat work.
## Decisions
Capture embedded module versions at packaging. Look up active versions when displaying About or exporting diagnostics. Post one tracker and link each consumer back to it. Reuse matching issues on retries.
## Risks / Trade-offs
Library repository availability, release revision and distribution terms need verification. If the tracker is unavailable, preserve actionable consumer drafts. Never substitute a fabricated tag or attribute an active version to an unknown commit.
