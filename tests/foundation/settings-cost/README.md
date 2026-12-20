# Settings refresh cost · #85

Run from the repo root with a clean candidate runtime, cached starter archives
and the [pinned CheckThat and Ace3 inputs](../../../.github/workflows/verify.yml).
Set `CT`, `ACE_LIBS`, `LTT_CACHE`, `CT_UI_SOURCE_ERA` and
`CT_UI_SOURCE_FOREVER` as for the provider matrix.

```sh
python3 -B tests/foundation/settings-cost/run.py
```

Use `--only C legacy` to select cases. During development,
`--starters build/foundation/cost/<run>` accepts the verified N, A and F
fixtures from the [starter benchmark](../cost/run.py). It replaces only
the runtime inside disposable copies to measure a working-tree candidate.
The benchmark prints its output path, runtime digest and results. It writes
the simulator logs and raw measurements below `build/foundation/settings-cost`.
Nothing is installed. Run on a quiet machine outside CI.

| Case | Workload |
| --- | --- |
| N, A, F | Generated native, AceAddon and Foundry starters. Direct refresh of Home and shared Profiles with AceDB. |
| C | AceConfigRegistry only for registration. Notify the bound Home toggle through the bridge. Refresh shared Profiles directly because it has no registered options. |
| legacy | Full Ace dependencies. Notify the registered Home toggle or shared LTT Profiles through the existing settings window. Compare direct refresh and zero-delay timer dispatch in that same window. |
| stock, 14 | Historical controls from [#85](https://github.com/NullStatBonus/wow-libthatthat/issues/85). Stock Ace and frozen LTT minor 14 render an inline AceDBOptions group under a heading, instructions and current profile. These are measurements only. |

Every case uses two profiles and two characters. Home has one toggle. The
benchmarks share a synthetic workload. They do not replay a production addon.
Read the confidence lines in each log. Stock and legacy Ace setups can
report PARTIAL confidence from an initially absent LibStub global.

After 12 warm-ups the probe times 150 refreshes with ordinary GC. Each
iteration drains the Ace dialog's OnUpdate when installed, then runs
zero-delay timers. It repeats 150 refreshes with GC paused to measure gross
Lua heap growth. Explicit collections between batches limit memory use.
CPU milliseconds and gross KiB are averages per refresh. Retained KiB is
the whole simulated heap change after collection across both passes.

Compare idle, an empty timer, and a registry notification with no window.
Then compare direct and scheduled refresh of a visible window. CheckThat
applies its script budget to timer callbacks. This affects measured rendering
costs. The last three instrumented iterations report mean dispatch, drain
and row-layout costs with GC paused. Layout runs inside dispatch or drain.
Frame, widget acquisition, row, dialog and refresh counts cover all three
iterations. Widget acquisitions include pooled objects. The probe checks
that the monitored Ace widget counts stay flat after warm-up and that a
refresh never writes settings or opens a second renderer. For C the probe
counts one getter per Home refresh, changes the stored value before each
instrumented notification and verifies the visible checkbox follows it.
Closing Home must also stop reads.

Use the executable assertions to catch regressions. Compare CPU and heap on
the same simulator and client build. Repeat timing, focus, scroll, draft
and scope checks in both game clients before drawing native conclusions.
