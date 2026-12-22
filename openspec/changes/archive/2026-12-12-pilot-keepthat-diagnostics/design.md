## Context
KeepThat 0.8.0 uses Export.Show for both probes and diagnostics. The separate short link dialog is out of scope.

## Goals / Non-Goals
Test slash and settings report paths without profile or command migration. Leave CheckThat untouched.

## Decisions
Build under this workspace from a clean source revision. Pin the embed after LibStub. Pass an explicit diagnostics kind at both entry points. Keep one controller and the old copy path for fallback. Verify cross-path replacement and isolate binary packaging from test sources.

## Risks / Trade-offs
Keeping both paths costs extra code until acceptance. Client keyboard and clipboard checks remain manual.
