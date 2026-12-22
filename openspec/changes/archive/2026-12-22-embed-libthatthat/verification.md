# Verification report for embed-libthatthat

| Dimension | Result |
|---|---|
| Completeness | 6/6 tasks, four added requirements across three capabilities |
| Correctness | 4/4 requirements and 7/7 scenarios exercised offline |
| Coherence | Single runtime file, isolated controllers, host-owned policy, pinned independent packaging |

Paths below start at the project root. Library ranges refer to LibThatThat-1.0.lua.

| Requirement and scenario | Implementation | Evidence |
|---|---|---|
| Explicit layers · Repaint | 10–51, samples/Vendor.lua 10–20, samples/Warning.lua 9–15 | tests/surface.lua 1–37, 56–86 trace decoration, ink and specialized hosts |
| Explicit layers · Invalid or failed paint | 15–51 | tests/surface.lua 38–55 checks zero dispatch and recovery |
| Isolated preview · Confirm | 60–129 | tests/move.lua 59–95, 151–171 check repeated Begin and complete storage assignments |
| Isolated preview · Interrupted or obsolete | 67–127, both sample bind functions | tests/move.lua 59–95, 130–184 check cancellation, generation, late events and cross-host isolation |
| Isolated preview · Fault or recursion | 53–127 | tests/move.lua 97–128, 185–199 inject failures, reentry and verify reference release |
| Compatible registration · Mixed versions | 1–8, 60–129 | tests/loading.lua 1–79 checks dependencies, late lookup, table identity and mid-session upgrades |
| Self-contained packages · Solo package verification | tests/packages.py 21–68, SHA256SUMS | tests/packages.py 69–115 and tests/install.lua execute both client matrices and negative cases |

The implementation extends the callback design with direct role objects for ordinary Hide, Show and SetAlpha operations. Both paths use the same role order and avoid traversal. Existing controllers never consult a replacement implementation during completion. Sample hosts retain the table and resolve new operations through it. No runtime consumer dependency or shared state beyond LibStub registration.

Offline gates passed with make test and strict change validation. No critical issues, warnings or suggestions for this scope. Ready for archive. [Evidence and remaining client checks](../../../../docs/archive/EVIDENCE.md) distinguish fixture results from future adoption work.
