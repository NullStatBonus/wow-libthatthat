# B2 · Surface observations on LTT 1.0.16

These six synthetic probes replay [audit flows 01–04, 07 and 08](../evidence/audit.md#first-pass). They inspect the historical widgets to identify the renderer. An addon should never inspect these children. Passing an observation of an Ace popup **confirms a gap**. Candidate tests must instead require the shared presentation.

Run from the repository root with the 1.0.16 commit available locally. Use the [verification workflow](https://github.com/NullStatBonus/wow-libthatthat/blob/3cbcd09/.github/workflows/verify.yml) to prepare CheckThat 1.5.0, Ace3 `ac3d1225037e0dc74e025a72342c0f7824aae147` and the matching UI sources. Set `CT`, `ACE_LIBS`, `CT_UI_SOURCE_ERA` and `CT_UI_SOURCE_FOREVER`. The runner reads frozen sources from Git, stages an isolated addon and writes `build/foundation/surfaces/report.json`.

```sh
python3 -B tests/foundation/surfaces/run.py
```

## Observed on 20 December 2026

LTT commit `617f688f80f56a14695883863dc699a361852948`, runtime SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`. CheckThat simulated Era 1.15.9.71313 and Forever 1.60.1.71427. Each ran six passing observations, 20 recorded interactions, zero skipped cases and zero handled errors. Confidence was PARTIAL on both.

| Flow | Observation | Still to prove |
| --- | --- | --- |
| UX01 | One LTT window, recent-plan dropdown and paste field keep an invalid draft, clear on Cancel, reject oversize input and dispatch once after correction. Close restores the invoking field. | Real plan decoding, host cleanup and a package without Ace GUI libraries. |
| UX02 | Open run, Delete run and Remove plan use the stock Ace confirmation. Cancelling each writes nothing. | An LTT-only confirmation, host permission changes and stale targets. |
| UX03 | LTT mode cards coexist with an Ace inline group and checkboxes. Two separate clicks write twice. A hidden bank value survives refresh. | Entirely LTT controls and measured wrapping of translated labels. |
| UX04 | The LTT index opens a registered Ace label. Era retains the unavailable message. Forever updates status on refresh. Advanced uses an Ace checkbox. An LTT form at three widths and a custom host button exercise the same setter independently. | The supported launcher and native LTT nested-page binding, without host widgets. |
| UX07 | LTT summary cards switch to a dropdown at narrow width. Host selection and window scroll survive closing and reopening. | Actual dragging, mounted views, scene opacity and saved positions. |
| UX08 | Search, quality filtering, sorting and wheel movement select item 16. A refreshed table uses that same ID, then hides rows when empty. | Actual row repaint without manual refresh, pointer routing and preservation of a detail target across host reordering. |

## Limits

These runs never load any of the five consumer addons or execute gameplay actions. CheckThat observed nil reads of two AceGUI link helpers and LibStub, plus RegionalUniqueNamesEnabled and WOW_PROJECT_CAMELOT on Era. The pinned runner warned that it lacked both nil-read census manifests. Checkboxes use their actual mouse-up handler directly, which CheckThat omits from its interaction count. The simulated wheel changed the scroll offset without updating the visible row binding until a fresh Render. This does not establish a live defect. Neither native game client was tested.
