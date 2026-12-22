# Player experience v1 · Combined review

[Contract #50](UX-CONTRACT.md) · [Roadmap](archive/ROADMAP-UX-V1.md) · [Interactive browser tasks](ux-review.html) · [Adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1)

## Try the build

Run `make test` or download the LTTReleaseCheck artifact from a passing [verification run](https://github.com/NullStatBonus/wow-libthatthat/actions/workflows/verify.yml). Extract **LTTReleaseCheck** under the client’s Interface/AddOns directory. Enable it on Classic Era or WoW Forever, start with the review addon alone and type **/lttux**. Use the same ZIP for both. The nine tabs use mock data. Only explicit sound tests or enabled sample events can play sound. No funds, marks, stock, waypoints, test runs or profile changes are saved. Reload to start over.

| Try | What to look for |
| --- | --- |
| Merchant | Request three bundles. Accept one, confirm delivery, decline another. Check the exact spend. Review a partial sale and supply bags and payment separately. |
| Amounts | Step through the states. Open the sample bank. Unknown and zero must look different. Estimated proceeds stay distinct from settlement. |
| Items | Try Protected, Eligible, Unknown and Integration off. Hold Shift over the sample item. Protection must precede price. |
| Alerts | Start with recap only. Resolve and recur. Try a silent banner and a guarded purchase. Check None, missing sound, mute and Play. |
| Corners | Compare translated burst, 50% and 200%. Open With purchase. Check both buttons and click-through. |
| Home | Check whose gold is affected. Try 101, Escape, 0, the command shortcuts, a different character and temporary settings. |
| Move | Drag, cancel, then repeat with Done. Interrupt with a warning. Lock or change owner mid-drag. Reset position only. |
| Dock | Open the sample merchant. Filter for Silk, scroll, inspect and return. Cycle a single slot and reopen after closing a companion. |
| Preview | Start twice, simulate a purchase, wait six seconds and press Escape. The question survives old timers. A sample only returns on request. Switch profiles with a preview open. |

Older focused checks remain on `/lttcheck` and `/lttcheck9`. No production installation is required for these nine tabs. A separate host rollout still requires the interactive, data-backed HTML and owner sign-off in [ADOPTION](ADOPTION.md).

## Preview boundaries

Both reviewers chose **C**. Clear the sample, explain the interruption with the question, then offer manual replay. A silently removed the sample. B resumed practice after the decision, risking obsolete information. The [reference](../samples/Practice.lua) uses the existing preview and toast renderer on separate parents. Each timer and question belongs to one opening. Old answers cannot count twice or clear a later question, even on a profile change. A missing preview editor uses a labeled basic example with the same cancellation. The [existing optional guide](../samples/Integration.lua) stops if its target disappears. There is no new onboarding tour.

| Host at [pinned revision](COMMUNICATIONS.md) | Supported examples | Offline observation |
| --- | --- | --- |
| KT | `/kt preview` with toast, tooltip, tint or copy | With live loot off, repeated toast samples expire. Tint and toast preserve saved exclusions and seeded bank stock. |
| DDT | `/ddt preview` with toast, warning, mark, tooltip, explanation or prompt | A live alert interrupts the toast. Earlier timers cannot restart it. Both answers to the actual sample training popup leave the matched gameplay assertion unverified. See [reverse interruption gap](NOTICES.md#bounds-report). |
| ST | Appearance sample rows | The report renderer binds both rows with inactive Sell and Buy actions. No trade, list write, scan or consumption of preset Undo. |
| CV | `/cvn preview` with notice, hud or prompt | A focused notice does not navigate. The existing `/cvn demo` uses real routes in game. The controller and native provider are exercised against a simulated map, including tracked state, completion, early exit, restart and a replacement waypoint. |

## Evidence for adoption

**Pass** below means a specific offline assertion ran with its stated inputs. **Fail** means a pinned defect was reproduced. **Unverified** applies to every native or untested path. Green CI requires the known defects to remain visible until the consumer pin changes. Fixtures do not certify an installed addon.

| Clause | Reference and offline result | Follow-up or limitation |
| --- | --- | --- |
| UX-1 · #51 | Pass · [single approval, guarded orders and settlement](MERCHANT-REVIEW.md) | Fail · CV #115, DDT #121 and ST #102 remain [host regressions](COMMUNICATIONS.md#transaction-evidence). ST #92 passes. |
| UX-2 · #52 | Pass · [exact amounts and missing sources](../tests/release/test_decisions.lua) | Host wording, link wrapping and final rounding need review. |
| UX-3 · #53 | Pass · [protection and tooltip order](ITEM-PARITY.md#protection-before-price--53) | Repeat on supported bag providers with real comparison tooltips and stationary Shift. |
| UX-4 · #54 | Pass · [silent migration, sound routing and identity](NOTICES.md) | Fail · DDT can substitute a default for an unresolved selection. Test actual channel audibility. |
| UX-5 · #55 | Pass · [paired layouts, bursts, expiry and decision priority](NOTICES.md#bounds-report) | Fail · original center overlaps and DDT sample-after-live replacement. DDT #122 owns positioning. |
| UX-6 · #56 | Pass · [scope, typed settings and Ace3 fallback](SETTINGS-RETURN.md) | Host rollout and full settings parity stay with #1 and #4. |
| UX-7 · #57 | Pass · [interrupted Move and both merchant orders](../tests/release/test_scope.lua) | Check native drag, wheel, cursor, clamping and protected input. |
| UX-8 · #58 | Pass · [pinned previews](../tests/communications/test_preview.lua), [practice](../tests/release/test_practice.lua) and [existing guide](../tests/ct/test_embeds.lua) | Native tour coexistence and host-specific fallback remain unverified. |
| UX-9 · #59 | Pass · [48 browser tasks](VISUAL-ROLES.md) plus combined Lua traversal | Browser checks include contrast, grayscale, clipping, exit and focus failures. Verify actual fonts and Escape dispatch on both clients. |
| UX-10 · #50 | Pass · [frozen and revised plans](COMMUNICATIONS.md#frozen-checkthat-replay), [copy scope](../tests/copy.lua) and [confirmed clear](../tests/ct/test_logging.lua) | DDT trainer step applies to Forever only. No changes to the harness. Unmigrated command differences remain in [the baseline](COMMUNICATIONS.md#expected-results). |

Repeat with `make test`, `make test-consumers`, `make test-ace ACE_LIBS=../wow-keepthat/KeepThat/Libs` and [browser checks](VISUAL-ROLES.md). Use [CI](../.github/workflows/verify.yml) for exact pinned sources, UI source setup, prior harness and package checks. Public CI excludes private ST sources. Owner CI includes them. Boot and mixed-version fixtures are separate from the individual host preview cases.

## Native results

The owner tested the combined build from [#67](https://github.com/NullStatBonus/wow-libthatthat/pull/67) and reported no corrections. All 15 files matched the [verified package](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50430498405/artifacts/17286975057) on installation for both Classic Era and WoW Forever. The report did not identify the client, tabs or scenarios exercised. Individual native results remain **unverified** for each client. Production addon reviews and release decisions remain separate.

Record each failure with client and build, locale, dimensions, scale, tab, installed hosts and revisions, winning LibStub minor, steps, expected result and actual result. Keep account and character identities out of shared reports. Check sound and silent operation, ordinary gameplay keys and Escape outside combat, pointer and wheel routing, frame layering, translated fonts, 0% background, extreme scales and idle performance.
