# Design
## Context
Reproduce the approved shared presentation while keeping business decisions in each addon.
## Goals / Non-Goals
One embedded Lua file and generated addon-local version data. No global frame names, standalone addon, UI polling or profile store.
## Decisions
Build native anonymous children only on explicit calls. Attach host controls to page content frames. Pass localised strings and callback functions. Reuse the existing surface and move contracts. Reuse AceGUI only for copy. Generate deterministic metadata outside WoW. Ship MIT terms with original code.
## Risks / Trade-offs
Simulated clients cannot certify native font metrics or taint. Require live client checks before addon releases. Preserve pinned earlier versions for compatibility tests.
