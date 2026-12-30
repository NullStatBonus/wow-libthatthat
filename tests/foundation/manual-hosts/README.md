# Manual five-host qualification

Use this only with local access to all five projects, including private SellThat. Keep the run directory private. It contains copies of those sources. No consumer files enter the LTT package or release CI. No game mount or player data is used.

From the LTT root, supply the CheckThat 1.5.0 toolkit ZIP and both UI trees from the [pinned setup](https://github.com/NullStatBonus/wow-libthatthat/blob/3cbcd09/.github/workflows/verify.yml). The ZIP and UI pins must match. The example uses the owner's existing cache.

```sh
export CT_UI_SOURCE_ERA="$PWD/../wow-checkthat/build/wus-classic_era"
export CT_UI_SOURCE_FOREVER="$PWD/../wow-checkthat/build/wus-forever-71427"
python3 tests/foundation/manual-hosts/run.py --projects .. \
  --include-private-sellthat --with-observer \
  --toolkit build/profiles16/CheckThat-toolkit-1.5.0.zip \
  --revision fabdba45a88638f0dce2ccd057dc994760a40aab
```

Replace the last argument with the full candidate commit for a new decision. Use `--working-tree` in place of `--revision SHA` only for a provisional rehearsal. The runner reads the five [audit](../evidence/audit.md) pins at the chosen revision with local `git archive`. It verifies every staged file against the export and both candidate files against `SHA256SUMS` for a commit. It never checks out, fetches or edits the projects.

## What the run proves

Each client starts 30 fresh installations plus two negative controls. Each host runs alone, then with the separate QP17 addon first and last. Each candidate run writes the synthetic account and character data after logout. A fresh process loads that data into the unmodified host with QP17 absent. Repeat all five cases with the full group in KT, ST, DDT, CT, CV order.

Each case opens the real host settings at Home, enters Profiles, creates a host-specific profile or checks the prior selection, opens and cancels Reset, checks the active name, then opens and closes the host's own populated copy window. Repeat after a simulated UI reload. The durable value checked on rollback is the selected profile name. No gameplay actions or personal saves are exercised.

The probe reads simulator dependency namespaces and private window references via Lua debug information. It records LibStub's active minor and the actual file defining `NewConfirmation` before and after reload. The first negative control loads a byte-divergent 17 first. Its source must be rejected. The second requires CheckThat as a sibling in stock CT. Its omission must be detected.

## Reading evidence

The command prints a unique directory under `build/foundation/qp`. Require a complete `results.json` with 60 successful rows and four expected rejections. `pins.json` lists commits and file hashes. Each case records installed paths, observed order and winner, raw CT report and synthetic state. Keep simulator confidence visible. CT's nil-read accounting follows the primary addon. Dependency runs with the QP controller cannot certify host globals. The script allows only the missing census warning, rejects additional nil reads against the primary baseline, and rejects skips, errors and unexpected load order.

Stock CT 1.5.0 excludes CheckThat from dependencies. All individual baselines and individual cold rollbacks use the real host as primary under stock CT. Four hosts also use stock CT for candidate runs. Only the two mixed CheckThat cases and five all-host cases per client use a disposable observer. It changes a single loader condition to permit the actual CheckThat sibling with the injected API disabled. Check `observer.diff` and `runner.json` for exact provenance. This is simulation evidence. Native keyboard focus, clipboard, taint, layout, combat and actual game save handling still require owner checks.

## 20 December 2026 run

Runtime `fabdba45a88638f0dce2ccd057dc994760a40aab` matched SHA-256 `13f4f196b31dfd5687f0ed2f5fa2d698f5fbd35e9c7c705cae1b481430321239`. The 493 exported files matched their five pinned Git trees. Each embedded 16 matched `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.

Era 1.15.9.71313 and Forever 1.60.1.71427 each passed 23 stock and seven observer installations and rejected both negative controls. Per client, QP17 won all 12 candidate loads and reloads. The individual host or KeepThat in the group supplied 16 on all six baselines and 12 cold rollbacks. All 100 host selections across both clients matched the stored character assignment after logout. No unexpected errors or skipped tests.

Per client the stock runner reported 11 HIGH and 12 PARTIAL. The four individual KT, ST, DDT and CV baselines and their rollbacks lacked a matching global census. Rollback introduced no new reported nil reads. KT used a chosen item information default and Era DDT a typed bank slot cost default. The seven observer cases were HIGH for the controller. The local run directory was `build/foundation/qp/run-w78u4o4l`. Its `results.json` SHA-256 was `bccaf989d24b89d73e7483c2e4f2f4fe28b627063859844d97d3ebe3390a9f96`.
