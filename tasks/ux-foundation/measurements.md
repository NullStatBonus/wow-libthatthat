# Before the migration · 1.0.16

20 December 2026 · [Audit snapshots](audit.md) · [Comparison criteria](plan.md#one-readiness-decision) · [Checklist](todo.md)

**The first opportunity is setup cost.** A generated TrailKit ships 301,811 bytes of AceGUI and AceConfig for a window that shows one preference, Profiles and About. All three managed starters must work without these packages. LibStub, CallbackHandler and AceDB together occupy 37,985 bytes before common license files. Removing unused UI modules is worth measuring separately from changes in LTT.

## Package evidence

All five local runtime trees matched the [pinned sources](audit.md) byte for byte. CheckThat advanced from `1089772d` to `d91cd26e` outside its addon directory. The other local heads stayed at the audit revisions. Both manifests passed inventory with equivalent library order for Era 11509 and Forever 16001. Every embedded LTT was 296,261 bytes with SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.

| Local addon | Source head | Files under Libs in load order¹ | Installed bytes | Repacked ZIP bytes |
| --- | --- | ---: | ---: | ---: |
| KeepThat | ff82f02e | 36 | 2,053,636 | 492,687 |
| SellThat | 68b862bf | 31 | 2,142,781 | 616,662 |
| Don't Do That | 6a7bbba4 | 37 | 1,654,849 | 453,049 |
| CheckThat | d91cd26e | 37 | 1,435,360 | 421,435 |
| Closest Vendor | cedde56f | 29 | 1,085,513 | 312,169 |
| Generated TrailKit | 617f688f | 34 | 679,310 | 184,819 |
| Temporary tracker fixture | 617f688f | 3 | 300,194 | 75,352 |

¹ Count Lua scripts reached via the TOC and nested XML, including LibStub and Versions.lua. Installed size sums file lengths. ZIPs are locally reconstructed using [inventory.py](../../tools/inventory.py) and Python 3.9.6 DEFLATE. Verify each entry against the source directory. No downloaded release, player install, human session or live compatibility is implied. The v16 inventory ignores non-Libs script ordering. A successful inventory alone cannot certify host startup order.

| TrailKit dependency directory | Installed bytes | Lua bytes on load path |
| --- | ---: | ---: |
| LibStub | 1,366 | 1,366 |
| LTT, license and generated versions | 299,856 | 298,786 |
| CallbackHandler | 7,977 | 7,759 |
| AceDB | 28,642 | 28,434 |
| AceAddon | 25,245 | 25,034 |
| AceConsole | 8,258 | 8,045 |
| AceConfig including Registry, Cmd and Dialog | 99,820 | 98,694 |
| AceGUI including widgets | 201,991 | 200,540 |

Another 1,751 bytes cover the Ace license and revision. Host files account for 4,404 bytes. Load-path bytes measure source size. KeepThat, Don't Do That and CheckThat embed AceDB. SellThat and Closest Vendor do not. Preserve their existing stores.

## Code to compare

Count physical production Lua lines in the inclusive spans below at the pinned revisions. Drop blank and comment-only lines. Count a line with executable code and a trailing comment once. Retain local glue, entry points, host decisions inside callbacks and calls to shared helpers. Never count a shared line twice. Exclude tests, generated files, embedded libraries, unrelated helper bodies and the separately reported legacy branches. Track moved helper code at its new location. Preserve the task when comparing compacted or generated code.

| Scope | Active lines | Separate legacy lines | Active target for at least 25% reduction |
| --- | ---: | ---: | ---: |
| UX01 · CheckThat plan import | 114 | 94 | ≤85 |
| UX05 · Closest Vendor rows and picker | 185 | 71 | ≤138 |
| UX17 · Closest Vendor shell, drag and gear | 151 | 0 | ≤113 |

**UX01** · [Debug/Export.lua](https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Debug/Export.lua#L146) 80, 82–93, 115–117, 128, 139, 146–210, 243 (79). Core/Slash 115 and 259 (2), UI/Card 462, 570, 587–615 (31), Options/Options 95 (1), UI/Review 11 (1). The direct Ace editor at 146–200 accounts for 54 lines. Separate plain editor and reuse path at 8–76 and 211–242 (94), also used for UX30 copy recovery. Exclude read-only copy proxy and plan parser.

**UX05** · [Tracker.lua](https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Tracker.lua#L98) 36, 39, 98–124, 194, 212–233, 258–272, 279–284 (65). Shared 244–246, 248, 250–252, 259, 261–314 (61). Core 570–571, 609, 641, 689–706, 708, 717–745, 1001, 1031, 1034, 1054, 1195, 1201, 1210, 1221 (59). The legacy rows at Tracker 35, 126–172, 195, 234–257 and Core 707 add 71. Exclude the non-vendor menu and test accessor at Tracker 275.

**UX17** · Tracker 1–34, 37–38, 41–96, 175–193, 196–211, 286–318 (127). Core 636, 678, 710–716, 746–751, 995, 1002–1003, 1005, 1008–1010, 1051, 1237 (24). Shared HUD construction and movement count here only. Together UX05 and UX17 have 336 active lines.

**Workarounds** · In UX05, 18 lines reach into controls, alter selection, query or scrolling, or defend against keyboard capture. Check Tracker 106, 114, 117–121, 222, 227, 229–230 and Shared 272–275, 297, 299–300. Goal zero. Across the [40 flows](audit.md) the primary classifications are one direct Ace editor, three Ace-rendered groups, seven widget-internals cases, four launchers, one registration, twelve custom surfaces, two native dialogs, five fallbacks and five native boundaries. A registered data source alone is not a presentation defect. Recovery checks cover KT debug copy, DDT copy/toast, ST old settings/log, CT old settings/lists and CV reports/HUD.

## Author workload

Use the pinned [CI dependencies](../../.github/workflows/verify.yml) and revision `617f688f80f56a14695883863dc699a361852948`. With prerequisites cached, run these commands with a fresh output directory for each trial.

```sh
python3 -B tools/starter.py TrailKit "$out" --revision "$pin" --ace "$ACE_LIBS"
python3 -B tools/inventory.py "$out/TrailKit" --verify "$out/TrailKit.zip"
"$CT" test "$out/TrailKit" --tests "$out/tests" --client both --strict --ui-source
```

Five runs produced six passing tests each. Median generation took 0.136 s, verification 0.040 s and tests 3.385 s. Median whole trial took 3.560 s (0.059 min). Four required arguments, one pre-staged Ace checkout, zero per-module manual copies, no backend choice and no source edits for the existing greeting. The script always includes the six Ace package directories.

**One additional preference** · Add a Show tips boolean with default true to [Main.lua](../../samples/starter/Main.lua) and translate the label in Locales.lua. Three production edits in two files cover default, toggle with getter/setter and translation. One test file checks false, a second profile with default true, return to Default and reload. Use a fresh ZIP path. A single scripted trial took 0.068 s to package and 3.835 s to run eight passing checks across both clients (0.065 min combined). Human authoring, dependency acquisition and review time remain unmeasured. For the tracker comparison, stage LTT, write two manifests and one 11-line host defining two static rows. No generated managed settings, saved variable or Ace directory.

**Database isolation** · LuaJIT with simulated WoW globals loaded only LibStub and AceDB 40. Create, switch, copy, reset, return and delete preserved a false value. Without CallbackHandler there was no callback registration. Loading CallbackHandler 8 before AceDB delivered two changes and one each for copy, reset and delete. Require real callbacks for managed startup.

## Simulated cost

CheckThat toolkit 1.5.0, LuaJIT 2.1.1794386141, macOS arm64. UI source commits `7ad9be45` and `28a0b341`. Time with Lua `os.clock()`. Each row uses one fresh process and one first open, then 12 warm-ups, a simulated ten-second idle advance, two garbage collections and five sets of 100 refreshes plus 100 close/open cycles. Each timing column for the cycles shows the median of the five 95th observations after sorting each 100. Compare independently per client and task.

| Simulated setup | Harness start¹ ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Era · TrailKit | 1,311 | 4.093 | 44.9 | 647 | 961 | 100,927 → 99,910 |
| Forever · TrailKit | 1,908 | 4.601 | 105.0 | 568 | 1,018 | 144,729 → 142,683 |
| Era · tracker | 1,284 | 1.598 | 56.9 | 80 | 62 | 99,974 → 98,998 |
| Forever · tracker | 2,018 | 1.381 | 130.2 | 62 | 67 | 143,795 → 141,791 |

¹ Harness start runs from test registration through fake-client initialization and addon loading to test entry. TrailKit opens Home with `ctx.slash("/trailkit")`, uses `window.Refresh()` and closes with `window.Close()`. The tracker uses a no-search `NewTracker`, `Refresh(260,120)` and hide/show. Settings defaults are 940 × 620 with a 340 × 270 minimum, the CV picker 620 × 460, CV compact rows 18 high and the CV gear 16 × 16. These are reference dimensions. Compare long text, empty and error states in the [review gallery](mockups.md).

Heap figures include the entire simulator, measured after two collections at both endpoints. Idle cost includes simulator work. These samples support regression triage only. Native startup, idle cost, retained addon memory, visual fidelity and performance remain for owner validation on both live clients.

**Correction from [M4](#m4-candidate).** Disregard the M1–M3 temporary tracker first-open and reopen timings. The starter asked for less than the default minimum height. The frame opened without the item. Refresh timings used an explicit valid size. The corrected harness checks the visible item on first open and after each reopen batch.

## M1 candidate

20 December 2026 · [Review and limits](m1.md) · [Run the benchmark](../../tests/foundation/cost/run.py)

Use the pinned toolkit and cached archives from [CI](../../.github/workflows/verify.yml). Run `python3 -B tests/foundation/cost/run.py` from the candidate checkout. The measurement used runtime `90be099` and the generator recorded at `972d5f5`. It generated TrailKit in clean directories, with no optional merchant example. All managed builds had the same feature files. The runtime measured 301,856 bytes, up 5,595 bytes (1.9%) since 16. The default starter installed 48.1% fewer bytes and its ZIP was 50.2% smaller. No human setup time or production addon reduction is claimed.

| Setup | Library scripts | Installed bytes | ZIP bytes | Generate and verify, cached |
| --- | ---: | ---: | ---: | ---: |
| Native | 5 | 352,345 | 92,081 | 0.278 s |
| AceAddon | 6 | 377,714 | 99,029 | 0.341 s |
| Foundry | 8 | 418,890 | 109,596 | 0.274 s |
| Temporary tracker | 3 | 307,548 | 77,871 | 0.212 s |

Same simulated workload as the baseline. The temporary tracker starts visible, so first open measures its first explicit re-show.

| Client and setup | Harness start ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,341 | 5.351 | 52.6 | 356 | 917 | 100,151 → 99,126 |
| forever · N | 1,961 | 4.353 | 102.9 | 327 | 877 | 143,999 → 141,952 |
| era · A | 1,342 | 13.482 | 53.9 | 314 | 695 | 100,195 → 99,168 |
| forever · A | 1,927 | 5.938 | 143.6 | 315 | 1,036 | 144,007 → 141,961 |
| era · F | 1,188 | 5.718 | 43.6 | 312 | 1,251 | 100,232 → 99,208 |
| forever · F | 1,934 | 6.951 | 102.0 | 307 | 1,076 | 144,064 → 142,017 |
| era · tracker | 1,176 | 0.009 | 70.2 | 53 | 10 | 99,958 → 98,976 |
| forever · tracker | 1,896 | 0.010 | 99.6 | 50 | 5 | 143,763 → 141,765 |

Refresh p95 decreased on both managed default runs. Reopen varied across fresh processes. One earlier Forever AceAddon run reached 7,458 µs. A separate paired check timed CheckThat slash dispatch, the registered handler and window open independently. Direct handler p95 ranged from 310 to 588 µs across all six managed client runs. The simulator's slash dispatch searches global names. Treat the range as an investigation result and repeat native measurements during qualification.

## M2 candidate

20 December 2026 · [Review and limits](m2.md) · [Run the benchmark](../../tests/foundation/cost/run.py)

Runtime `89c05e5` measured 309,350 bytes, up 7,494 bytes (2.5%) since M1 and 4.4% since 16. The default ZIP grew 2.1% since M1 and stayed 49.1% smaller than 16. The same cached archives, probes and generated features were used.

| Setup | Library scripts | Installed bytes | ZIP bytes | Generate and verify, cached |
| --- | ---: | ---: | ---: | ---: |
| Native | 5 | 359,839 | 94,055 | 0.279 s |
| AceAddon | 6 | 385,208 | 101,002 | 0.282 s |
| Foundry | 8 | 426,384 | 111,573 | 0.288 s |
| Temporary tracker | 3 | 315,042 | 79,846 | 0.220 s |

| Client and setup | Harness start ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,192 | 15.103 | 50.6 | 339 | 579 | 100,173 → 99,147 |
| forever · N | 1,862 | 4.825 | 112.1 | 296 | 768 | 143,983 → 141,936 |
| era · A | 1,235 | 4.644 | 52.9 | 316 | 607 | 100,206 → 99,180 |
| forever · A | 1,880 | 4.625 | 112.6 | 307 | 660 | 144,017 → 141,970 |
| era · F | 1,271 | 4.620 | 58.9 | 308 | 621 | 100,237 → 99,210 |
| forever · F | 1,835 | 7.331 | 119.2 | 322 | 1,770 | 144,050 → 142,004 |
| era · tracker | 1,180 | 0.026 | 74.9 | 53 | 10 | 99,967 → 98,987 |
| forever · tracker | 1,922 | 0.010 | 107.2 | 52 | 4 | 143,782 → 141,773 |

The default refresh p95 stayed below M1 on each client. Reopen timings varied. Forever Foundry fell from 1,770 to 1,050 µs in a second run. First open on Era native took 15.103 and 13.559 ms. The repeat also showed 14.820 ms on Era Foundry.

For a paired check, alternate the M1 and M2 native starters three times in fresh simulator processes. Wrap `SlashCmdList.TRAILKIT` to time only the original handler with `os.clock`. Collect the heap and defer GC for the first slash dispatch, then restart it. Median handler times went from 3.965 to 4.050 ms on Era and 3.802 to 3.953 ms on Forever. The larger spike did not reproduce under those conditions. GC and harness work remain possible contributors. Keep ordinary GC in the main benchmark and repeat in game at qualification.

## M3 candidate

20 December 2026 · [Review and limits](m3.md) · [Starter cost](../../tests/foundation/cost/run.py) · [Settings benchmark](../../tests/foundation/settings-cost/README.md)

Runtime `0adfc54` measured 347,880 bytes. **Both growth thresholds fired.** Lua grew 17.4% since 16 and 12.5% since M2. The default ZIP grew 13.3% at fixed dependencies versus 16 and 9.1% versus M2. Changing the generated starter's dependencies still saves 44.5% compared with the original 184,819-byte complete starter.

| Setup | Library scripts | Installed bytes | ZIP bytes | ZIP with 16 at fixed dependencies | Generate and verify, cached |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native | 5 | 398,369 | 102,623 | 90,611 | 0.268 s |
| AceAddon | 6 | 423,738 | 109,570 | 97,558 | 0.275 s |
| Foundry | 8 | 464,914 | 120,141 | 108,129 | 0.280 s |
| Temporary tracker | 3 | 353,572 | 88,415 | 76,403 | 0.212 s |

The benchmark verifies the current ZIP, keeps every other entry fixed and substitutes only the size of the compressed frozen 16 Lua file. It never installs this hypothetical mix. The same DEFLATE settings give 72,132 bytes for 16, 75,575 for M2 and 84,144 for M3. LibStub costs 1,366 bytes installed. Managed starters add CallbackHandler (7,977) and AceDB (28,642). AceAddon adds 25,245 and Foundry adds 65,469 separately. No default GUI dependency was added.

The 38,530 extra Lua bytes since M2 break down into category launchers (5,295), registry and guarded writes (13,392), choice layouts (6,115), form binding and lifecycle (12,781) and existing window, form and input changes (947). Retain the explicit adapter and one LibStub provider. All five hosts need the routes and the confirmed cases require owner, path and action checks. The temporary tracker pays for unused definitions too. Repeat the fixed comparison at each milestone and compare against deleted host code at adoption. No consumer savings are claimed yet.

| Client and setup | Harness start ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,227 | 4.297 | 40.8 | 311 | 526 | 100,216 → 99,192 |
| forever · N | 1,784 | 5.598 | 123.0 | 286 | 910 | 144,042 → 141,995 |
| era · A | 1,156 | 14.581 | 52.2 | 312 | 637 | 100,254 → 99,226 |
| forever · A | 1,800 | 5.841 | 128.9 | 294 | 1,052 | 144,064 → 142,018 |
| era · F | 1,250 | 4.838 | 68.9 | 376 | 795 | 100,290 → 99,259 |
| forever · F | 1,712 | 5.922 | 120.5 | 323 | 1,264 | 144,122 → 142,075 |
| era · tracker | 1,193 | 0.008 | 63.4 | 67 | 4 | 100,025 → 99,052 |
| forever · tracker | 1,911 | 0.009 | 101.0 | 55 | 4 | 143,836 → 141,827 |

Timing review flagged a first AceAddon open on Era of 14.581 ms and refresh p95 increases above 10% on some runs. A separate alternating M2 and M3 pass collected the heap and deferred GC only during first open. AceAddon on Era measured 4.499 and 4.614 ms. Foundry measured 4.405 and 4.401 ms. Refresh p95 still varied. Era Foundry rose from 283 to 342 µs and the tracker rose from 46 to 56 µs. Even the unchanged tracker path moved. The paired test does not isolate a cause. Recheck these workloads at qualification. Native timing and retained-memory limits remain unverified.

### Settings refresh · #85

Each cell gives mean CPU milliseconds and gross KiB per refresh. Twelve warm-ups preceded 150 timed refreshes and 150 allocation samples with GC paused. Both clients used a two-character, two-profile fixture. The stock and minor 14 rows reproduce the historical inline group for comparison only. Native, AceAddon and Foundry use direct refresh. The registry-only host notifies Home and directly refreshes shared Profiles.

| Setup | Era Home | Forever Home | Era Profiles | Forever Profiles |
| --- | ---: | ---: | ---: | ---: |
| Native | 0.136 / 24 | 0.118 / 23 | 0.344 / 95 | 0.316 / 95 |
| AceAddon | 0.124 / 23 | 0.118 / 24 | 0.357 / 95 | 0.312 / 96 |
| Foundry | 0.122 / 23 | 0.119 / 24 | 0.329 / 95 | 0.318 / 96 |
| Registry-only | 0.368 / 183 | 0.358 / 183 | 0.333 / 93 | 0.310 / 93 |
| Legacy shell, direct | 0.273 / 47 | 0.259 / 47 | 0.338 / 93 | 0.335 / 93 |
| Legacy shell, scheduled | 0.696 / 366 | 0.694 / 366 | 1.127 / 608 | 1.118 / 608 |
| Legacy shell, notified | 0.696 / 371 | 0.704 / 371 | 1.119 / 613 | 1.115 / 613 |
| Stock Ace | 0.178 / 28 | 0.167 / 28 | 3.455 / 1,419 | 6.262 / 2,773 |
| Minor 14 | 0.712 / 369 | 0.717 / 369 | 14.279 / 6,448 | 23.784 / 10,846 |

Compared with a legacy Home notification, the new binding used 47% less CPU on Era, 49% less on Forever and 51% less gross heap on both. The matched scheduled and notified legacy measurements point to the simulator's timer path. The new binding read the live value once per notification and stopped reading after close. No monitored widget pool grew after warm-up. Keep timer coalescing and dynamic refresh. Repeat against real game frames before making a native performance claim.

## M4 candidate

20 December 2026 · [Verification](m4.md) · [Starter cost](../../tests/foundation/cost/run.py) · [Probe](../../tests/foundation/cost/probe.lua)

The M4 runtime in `5f52844` and `f396169` is 358,553 bytes, up 10,673 bytes (3.1%) since M3. Its raw DEFLATE size is 86,747 bytes, up 2,603. The native starter ZIP grew 2.5% versus M3. **Cumulative size remains over budget** at +21.0% for Lua and +16.1% for the native ZIP versus minor 16 at fixed dependencies. The new native starter still saves 43.1% versus the original 184,819-byte complete starter.

| Setup | Library scripts | Installed bytes | ZIP bytes | ZIP with 16 at fixed dependencies | Generate and verify, cached |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native | 5 | 409,042 | 105,229 | 90,614 | 0.312 s |
| AceAddon | 6 | 434,411 | 112,175 | 97,560 | 0.312 s |
| Foundry | 8 | 475,587 | 122,746 | 108,131 | 0.278 s |
| Temporary tracker | 3 | 364,253 | 91,024 | 76,409 | 0.211 s |

The tracker and mark drawing account for 5,482 extra source bytes, the field implementation for 1,818 and the collection inspector through active layer checks for 2,088. The remaining 1,285 cover shared window, wheel and form changes. Dependency bytes are unchanged from M3. Keep the UI code together for these confirmed flows. The protected-action example and comparison gallery stay outside the embed. Check the cumulative cost against actual host deletions during migration.

| Client and setup | Harness start ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,199 | 14.691 | 62.6 | 372 | 2,631 | 100,228 → 99,207 |
| forever · N | 1,948 | 5.722 | 103.3 | 362 | 1,866 | 144,057 → 142,010 |
| era · A | 1,313 | 4.444 | 56.2 | 311 | 570 | 100,267 → 99,241 |
| forever · A | 2,007 | 5.435 | 118.1 | 281 | 1,042 | 144,080 → 142,033 |
| era · F | 1,226 | 4.728 | 48.0 | 333 | 602 | 100,299 → 99,274 |
| forever · F | 1,908 | 5.919 | 96.0 | 299 | 1,037 | 144,121 → 142,075 |
| era · tracker | 1,268 | 0.067 | 50.7 | 54 | 47 | 100,040 → 99,057 |
| forever · tracker | 1,893 | 0.059 | 102.8 | 33 | 54 | 143,845 → 141,850 |

The first native open on Era rose to 14.691 ms and reopen p95 exceeded M3 by more than 10%. In a separate paired pass we collected before the first open and suspended GC for that one call. M3 and M4 native Era first opens measured 4.621 and 5.294 ms. Reopen p95 was 854 and 658 µs. Native refresh p95 went from 376 to 356 µs on Era and from 345 to 326 µs on Forever. All paired managed refresh deltas stayed below +10%. The spread warrants remeasurement at qualification. Simulator timings cannot certify native responsiveness.

The tracker starter previously ignored a rejected 240 × 100 layout. The [corrected test](../../samples/starter/test_tracker.lua) failed on both clients before the fix. With identical 240 × 120 example code and a visible row required on both versions, M3 → M4 refresh p95 was 40 → 46 µs on Era and 41 → 41 µs on Forever. Reopen rose from 46 to 50 µs and 25 to 38 µs respectively. Reversing the run order gave 54 → 47 and 41 → 39 µs for refresh, 37 → 53 and 57 → 41 µs for reopen. The direction varied across runs. Verify repeated openings in game before claiming player-facing speed gains.

## M5 candidate

20 December 2026 · [Verification](m5.md) · [Starter](../../tests/foundation/cost/run.py) · [Report benchmark](../../tests/foundation/report-cost/run.py) · [Probe](../../tests/foundation/report-cost/probe.lua)

The runtime at `660e06c` is **364,918 bytes**, up 6,365 (+1.8%) since M4. Raw DEFLATE grew 1,473 bytes to 88,220. The four generated packages gained about 1.5 KB compressed apiece. No new dependency ships. The separate practice reports, browser pages and benchmark code stay out of generated addons. The new runtime cost comes from the managed list, responsive drawer, chart and companion changes. The list and tracker now share one keyboard implementation.

**The cumulative review thresholds are still exceeded.** Runtime grew 23.2% against 16. At fixed dependencies ZIP growth ranges from 14.9% to 21.1%. A default starter ZIP is 78,119 bytes smaller than the original 184,819-byte TrailKit because it drops the unused UI stack. An existing compact host retaining the same dependencies still pays the cumulative growth. Reassess the shared cost at qualification before freezing a pin.

| Setup | Library scripts | Installed bytes | ZIP bytes | ZIP with 16 at fixed dependencies | Generate and verify, cached |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native | 5 | 415,407 | 106,700 | 90,612 | 0.282 s |
| AceAddon | 6 | 440,776 | 113,648 | 97,560 | 0.287 s |
| Foundry | 8 | 481,952 | 124,217 | 108,129 | 0.290 s |
| Temporary tracker | 3 | 370,618 | 92,495 | 76,407 | 0.221 s |

| Client and setup | Harness start ms | First open ms | Idle advance CPU ms | Refresh p95 µs | Reopen p95 µs | Whole Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,145 | 12.933 | 45.1 | 354 | 623 | 100,249 → 99,224 |
| forever · N | 1,890 | 6.106 | 140.5 | 291 | 1,029 | 144,063 → 142,017 |
| era · A | 1,276 | 5.415 | 56.6 | 353 | 1,268 | 100,274 → 99,247 |
| forever · A | 1,756 | 5.898 | 96.9 | 331 | 1,436 | 144,086 → 142,039 |
| era · F | 1,282 | 4.139 | 44.1 | 336 | 495 | 100,304 → 99,279 |
| forever · F | 1,732 | 6.114 | 102.5 | 347 | 1,500 | 144,129 → 142,082 |
| era · tracker | 1,209 | 0.067 | 43.2 | 49 | 33 | 100,036 → 99,053 |
| forever · tracker | 1,886 | 0.091 | 102.5 | 41 | 49 | 143,842 → 141,842 |

**Timing review.** The first pass crossed the 10% investigation threshold on several simulated tails. We repeated the M4 and M5 packages with one collection before first open and GC paused during that call. Native refresh p95 moved from 339 to 348 µs on Era and 320 to 310 µs on Forever. Era’s native first open measured 4.271 and 4.503 ms. Reversing package order still showed higher refresh p95 for AceAddon on Era (322 to 424 µs) and Foundry on Forever (298 to 342 µs). Tracker reopen on Forever varied from 35 to 44 µs in the first pair and 49 to 45 µs in reverse.

A separate control paused GC for the 100-refresh batches. The two flagged paths measured 335 to 290 µs and 291 to 308 µs respectively. AceAddon on Forever measured 295 to 327 µs, whereas its normal paired result was 312 to 320 µs. Across all four AceAddon and Foundry cases the median moved by at most 9 µs. Gross allocation stayed between 23.37 and 23.50 KiB per refresh. We found no new retained growth or dependency on these paths. The sensitivity of the tail to collection and run order merits another pass at qualification. Live latency remains unknown.

### Inventory and history

The [report fixture](../../samples/ReportCheck.lua) and [finance example](../../samples/FinanceCheck.lua) at `90c0f60` use the public controls. Each side of the table gives the median p95 of five runs of 100 after four warm-ups. Units are simulated Lua CPU microseconds. The warm list keeps at most 13 buttons for 1,000 entries. No action ran during scrolling. The no-Ace harness reports PARTIAL for the initial LibStub read. The real client’s font metrics, cost and garbage collection remain unmeasured.

| Operation | Era | Forever |
| --- | ---: | ---: |
| Empty refresh | 115 | 110 |
| One item | 247 | 243 |
| 1,000 items with 20 per page | 659 | 612 |
| Same page at width 264 | 456 | 416 |
| Rebuild all 1,000 fictional records and refresh | 7,047 | 8,325 |
| Standalone window with split detail | 814 | 782 |
| Close and reopen with the selection | 1,575 | 1,522 |
| Seven-day finance refresh | 493 | 509 |
| All 1,000 variable rows, managed at widths 760 / 264 | 9,643 / 9,783 | 10,083 / 10,016 |
| Same data, host measure and bind | 10,776 / 10,664 | 11,213 / 10,948 |
| Reveal on managed list at 760 / 264 | 201 / 196 | 197 / 201 |
| Reveal with host measure and bind | 202 / 201 | 198 / 202 |

The unpaged comparison uses identical text and padding, with every fifth description wrapping at compact widths. It measures shared layout against equivalent custom callbacks. The paged report adds amounts, icons, search and controls. Keep sorting, rescans and row projection out of the wheel handler. Reuse the prepared list while scrolling. The initial reopen benchmark dispatched a simulated slash interaction on every cycle. Running the same registered handler directly lowered Era p95 from 15,971 to 1,575 µs, isolating the UI from harness event bookkeeping.

### Code and remaining host work

At private SellThat `68b862bf` the [07–08 audit](audit.md#07--st--main-report-and-navigation) covers `UI/Window.lua` 1–145 (131 active lines), `UI/Report.lua` 556–616 (60), 617–706 (86) and 730–862 (130), plus `UI/Widgets.lua` 271–555 (254). That totals 661 lines of window, navigation, filter and list code. The `ReportCheck.lua` fixture 1–461 has 451 active lines including 45 for sample data and filtering, 32 for scan controls, 26 for detail and 86 for movement and standalone launch. The merchant and finance fixtures are separate. This is a comparison of scope. Only a real migration preserving every filter, host callback and interaction can establish production savings.

The host still supplies immutable IDs, category and strategy choices, sort order, eligibility, cost basis, stock and quote age, protection, current owner and selected destination. It must re-read authority at acceptance and own any buy, sell, post, cancellation or retry and the resulting ledger update. The examples never submit one of these operations.

## M6 and qualification

20 December 2026 · Runtime `fabdba4` · Combined test pin `94b5f07` · [Rehearsal and controls](qualification.md)

### Consumer effort

The [baseline](baseline.md) counts active production lines, excluding dependencies, scaffolding, tests and blank lines. The disposable adaptations kept the actual entry points and business logic. The script, copies, manifest and logs stay in `build/foundation/q2trials`. No production branch changed.

| Connected path | Baseline | Trial | Reduction | 25% target |
| --- | ---: | ---: | ---: | --- |
| UX01 · CheckThat import | 114 | 84 | 26.3% | Met |
| UX05 · Closest Vendor rows and picker | 185 | 152 | 17.8% | Missed |
| UX17 · Closest Vendor shell | 151 | 120 | 20.5% | Missed |

All 18 counted workarounds disappeared. Removed legacy routes measured separately add 94 CT and 71 CV lines, excluded from both denominators. CT still parses plans, keeps recent imports and enforces a 120,000-byte cap. It now checks raw bytes before trimming. CV keeps eligibility, move state, destinations and an unpainted named root for Escape. Dragging uses the title or Shift on the shell, replacing Shift on recycled rows. Revisit that change in the CV owner mock. CV retained 272 of 336 active lines. Do not hide host state in a shared widget just to meet the target. See [SellThat’s private scope comparison](#code-and-remaining-host-work). Actual production savings await each migration.

The original six and adapted 22 checks passed with PARTIAL confidence from the same simulator globals. Four small-example checks passed HIGH. The one-page paste and tracker examples measured 24 and 32 active lines. Their practice hosts measured 54 and 70. These smaller demonstrations omit real host logic.

### Getting started

Prepared dependencies, shared machine. Timings include generation, packaging, inventory verification and both simulations. The human instructions were replayed by automation. Human reading, setup, download and review time remain unknown. A separate agent used the portable skill without coaching on the choice of feature. Both recipes required an addon name and a player task. No framework prompt, manual dependency copies, feature edits or handwritten setup code.

| Task | Human guide replay, build and verify | Through tests | Independent agent, build and verify | Through tests |
| --- | ---: | ---: | ---: | ---: |
| Managed greeting | 0.655 s | 9.40 s | 1.57 s | 86.78 s |
| Temporary linen tracker | 0.494 s | 4.41 s | 1.45 s | 13.24 s |

The agent independently exercised chat output on opt-in reload and row selection, adding 7.93 s and 6.26 s. The pinned toolkit exposes its version via `VERSION`. Its CLI rejected `--version`. The skill validator needed PyYAML in the installed CheckThat virtual environment. No generated code needed repair. An early timing attempt compared different Python processes’ monotonic clocks and was discarded. The rerun used one parent clock. The [minor 16 baseline](#author-workload) used different machine load and no equivalent tracker. These observations do not establish a 50% human time reduction.

### Package and runtime budget

The runtime is 373,810 bytes and 90,392 raw DEFLATE bytes, up 8,892 and 2,172 respectively since M5. The final increment covers shared decisions, measured confirmation terms, stale input protection, presentation-only marks and fitted scrolling. Its practice fixtures stay outside production ZIPs. Runtime growth against 16 is 26.2%. The unchanged-dependency ZIP increase is 16.9–23.9%. Both exceed review thresholds. The largest earlier increase came from the registered field and form work. The default install still shrank from 184,819 to 108,874 ZIP bytes (41.1%) by omitting the unused UI modules. Keep the size exception visible at sign-off. Do not equate a smaller default bundle with a smaller library.

| Startup | Dependency scripts including LTT | Installed bytes | ZIP bytes | Fixed-dependency comparison with 16 |
| --- | ---: | ---: | ---: | ---: |
| Native | 5 | 424,362 | 108,874 | 90,614 |
| AceAddon | 6 | 449,731 | 115,821 | 97,561 |
| Foundry | 8 | 490,907 | 126,391 | 108,131 |
| Tracker | 3 | 379,510 | 94,669 | 76,409 |

[Cost workload](../../tests/foundation/cost/run.py) · Five warmed batches of 100 refreshes and 100 close/reopen cycles. Client process start and whole simulator heap include the harness. Idle is CPU for ten seconds of simulated time.

| Client and setup | Harness start ms | First open ms | Idle CPU ms | Refresh p95 µs | Reopen p95 µs | Lua heap KiB before → after GC |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| era · N | 1,419 | 5.012 | 81.8 | 443 | 1,030 | 100,266 → 99,237 |
| forever · N | 2,191 | 6.063 | 217.4 | 366 | 1,302 | 144,078 → 142,030 |
| era · A | 1,171 | 4.493 | 45.9 | 325 | 592 | 100,266 → 99,242 |
| forever · A | 1,949 | 3.999 | 91.1 | 346 | 412 | 144,100 → 142,053 |
| era · F | 1,265 | 4.554 | 43.6 | 295 | 624 | 100,316 → 99,291 |
| forever · F | 1,886 | 5.936 | 95.6 | 343 | 1,142 | 144,142 → 142,095 |
| era · tracker | 1,204 | 0.128 | 62.5 | 50 | 52 | 100,048 → 99,085 |
| forever · tracker | 1,839 | 0.067 | 123.3 | 53 | 46 | 143,855 → 141,886 |

**Investigation.** Several timings crossed the 10% review trigger. In the paired M5 and final controls, whole-heap retained differences were at most 39 KiB after collection. The first AceAddon Era reopen p95 rose from 612 to 1,995 µs. With GC paused during each batch, that pair measured 1,649 to 637 µs. Forever Foundry still varied from 576 to 1,521 µs in the controlled pair. Its refresh median moved from 111 to 119 µs and p95 from 287 to 345 µs. Allocation per refresh stayed within 1% across the three managed setups. The tails remain a live measurement item. No native performance pass is claimed.

The [#85 refresh probe](../../tests/foundation/settings-cost/run.py) measured current Home at 0.116–0.125 ms and Profiles at 0.304–0.333 ms across the six managed setup/client pairs. Registered Home measured 0.367 ms on both. Frozen 14 Profiles measured 14.510 and 25.342 ms. CheckThat recorded zero new frames and no idle refresh in the repeated workloads. Use the existing setup-specific confidence caveats above. These measurements do not isolate the simulator’s own cost.

The [1,000-row probe](../../tests/foundation/report-cost/run.py) kept five buttons for paged reports and 13 for the 760 px variable-height list. Report refresh p95 measured 641 µs on Era and 661 µs on Forever. Full list render measured 9.457 and 10.410 ms. Reveal measured 208 and 227 µs against M5’s 201 and 197 µs. Forever crossed the 10% review threshold. An immediate paired run from isolated M5 and final sources measured reveal at 198 → 216 µs on Era and 198 → 217 µs on Forever. Report refresh was 654 → 662 and 639 → 633 µs. Retain the guard against a held press landing on a rebound row. The pool stayed bounded. Check scrolling under real frame load before making a performance claim.
