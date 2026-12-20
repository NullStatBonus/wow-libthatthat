# 1.0.17 qualification

20 December 2026 · [Owner review](mockups.md#combined-review) · [Audit](audit.md) · [Evidence by task](coverage.json) · [Measurements](measurements.md#m6-and-qualification) · [Milestones](reviews.md#milestone-reviews)

**Decision pending.** Runtime and samples froze at `fabdba45a88638f0dce2ccd057dc994760a40aab`. The combined test ZIP and 40-flow capture use `94b5f0700a1de9cbb853b4e28a427aa5b18fc2e7`. Only tests, author guidance and review records changed between them. Compare with `git diff fabdba4 94b5f07 -- LibThatThat-1.0.lua samples vendor`. Runtime SHA-256 is `13f4f196b31dfd5687f0ed2f5fa2d698f5fbd35e9c7c705cae1b481430321239`.

The merge needs the owner’s combined review and green public and owner CI. Leave #91 separate. No tag. After merge, use the reviewed merge commit and the same runtime digest for consumer issues. No addon repins or deployments during qualification.

## What the tests establish

| Check | Results | Limits |
| --- | --- | --- |
| [Coverage](../../tests/foundation/coverage/README.md) | 40 findings, 81 distinct named cases. Every required case passed on both simulated clients in all mapped packages. Each finding links to original source, supported composition, acceptance and residual host work. | This tests LTT. The five consuming UIs still need their own acceptance. |
| Shared and release addons | Per client, 157 Vendor, 157 Warning, 54 SettingsFixture, 91 practice without Ace and 91 with Ace. Strict runs, zero skipped tests, zero handled errors. | Core HIGH. Real Ace and practice PARTIAL. Simulator globals are incomplete. No inference of native parity. |
| [Startup, events and old versions](../../tests/starter.py) | 90 generated starter checks across both clients plus four generator checks. Three real loaders, overlapping owners, historical storage and missing CallbackHandler. The 38 input probes and 60 provider cells passed. Real Ace rollback also passed for frozen minors 8–16. | Stock CheckThat 1.5.0, enUS, Era 1.15.9.71313 and Forever 1.60.1.71427. A newer renderer supplied visual comparisons separately. |
| [Cold replacement](../../tests/starter/rebuild.py) | Three clean starts, six directional replacements and six returns per client. Each boot sees one ZIP. Tested true, false, zero, unknown state, character mappings, inactive profiles, Cancel, one refresh per external profile change and reload. | These generated projects share one storage contract. Other addons still own their migrations. |
| [Unchanged host packages](../../tests/foundation/manual-hosts/README.md) | Per client 23 stock and 7 observer installations, including 12 cold rollbacks. All 100 saved profile assignments matched across both clients. Both clients rejected a missing host and stale equal minor. | Four primary hosts had PARTIAL confidence. The isolated observer allows the actual CheckThat dependency. Its results are separate from stock. No private source or raw host data belongs in CI. |
| [Browser checks](mockups.md) | The six milestone suites and five skill examples passed. Generated Native, Ace3 and Foundry ZIPs produced identical screenshots per state and client. The six states cover Home, greeting enabled, Profiles, Reset, Cancel and reload. | The local recording shows a CheckThat replay. Some icons and checkbox textures are missing. Actual values and writes have separate assertions. No game session was recorded. |

The [release review](m6.md#corrections-from-verification) exercised stale inputs, list reuse, focus, lost parents and overlap. A deliberate missing-profile-subscription mutation initially escaped the cold rebuild test. The test now counts refreshes before and after reload and rejects the mutation on both clients. Source checks reject broken task links, blank fields, missing sign-off, handled errors, missing UI pins and one-client passes. The final sign-off check should **fail** until approval.

**Guardrails.** Conftest passed four policy tests, 16 independent observations and the existing negative mutations. Startup checks accepted seven legitimate configurations and rejected fourteen altered ones. Keep provider, dependency and inventory checks in Rego. Keep timed input, callbacks, scrolling, eligibility and failures in executable tests. Use owner review for appearance. No additional reliable static rule emerged in M6 or qualification.

## How to replay

1. Use the [pinned CI tools](../../.github/workflows/verify.yml). Run `make verify test check-startup`, then `make test-starter test-foundation test-ace`, the [guide tests](../../docs/TOOLING.md#quickstart-verification) and `python3 -B tests/release_check.py --ace "$ACE_LIBS"`. Use the Ace build for the combined rehearsal. Rebuilding without the last command overwrites the local ZIP with the smaller test package.
2. Follow the [capture instructions](../../tests/foundation/coverage/README.md) for the five raw reports and the expanded index. Retain `build/foundation/q0/94b5f0700a1de9cbb853b4e28a427aa5b18fc2e7` locally. Run the [manual comparison](../../tests/foundation/manual-hosts/README.md) separately with isolated, unmodified local archives.
3. Open `build/foundation/release-17/index.html` locally. It contains the interactive examples, 40 task links, the six-state recording, inventories, capture digests and test guide. The local review ZIP SHA-256 is `4193e25f4172b0ca9ba5f68290816b3627fa0bfc56f19b2d9bb06e887e0459ce`. Other packages include different build metadata. Verify the runtime itself every time.

## Upgrade and cold rollback

Before adoption, refresh every source audit. Replace each production package as a unit. Record both manifests and each installed embed’s revision, SHA-256 and path. At startup and on use, verify the winning minor and required methods. Any different bytes under the same active minor invalidate the test. Back up the host’s own saved data before migration. Never reset user data automatically.

On rollback disable the candidate and restore the prior complete host package. Cold start with the original version alone, then repeat alongside the other independently installed addons. Another higher minor may still win. To test a lower minor, isolate every higher embed and restart. Check profile keys, unknown values, focus and pending work before resuming. Do not replay transactions.

| Host at audit | Upgrade path to demonstrate | Recheck on return to the prior package |
| --- | --- | --- |
| KeepThat `ff82f02e` | One Settings window for all seven category routes, shared fields and Profiles, inspect materials and Shopping lists. Preview bag decoration without altering live marks. | Existing locations, saved lists and active profile. Stationary Shift, protection above price, inspection return and actual bag provider support. |
| SellThat `68b862bf` | Keep private trial data local. Replace report, navigation, history, progress, finance and copy surfaces. Test docked and standalone modes, retain game tabs and secure actions. | Existing records, stock, prices and active profile. No staged or retried sales. Preserve the original native auction and merchant behavior. |
| Closest Vendor `cedde56f` | Fitted HUD, picker, title drag, shared settings and launcher. Keep a named unpainted root for Escape. Show both destinations and revalidate each purchase. | Restore position and lock state. Test chat, movement, combat, wheel and merchant closure. Keep #87 open for live input. |
| Don’t Do That `6a7bbba4` | Keep parent and six child identities. LTT presents options, confirmations, preview, warning, redacted copy and trainer advice. Isolate lasting exceptions. | Existing rules, exceptions, mute and profile remain. No automatic purchases, training, resets, diagnostic dumps or repeated sounds. |
| CheckThat `1089772d` | Import, diagnostics, categories, lists, copy, Settings and Profiles use shared controls. Keep parsing and the secure action in the host. The later `d91cd26e` only changed tests. | Existing plans, run history, selected step and profile. Recheck import length, protected behavior in combat, scrolling, focus and return. |

Every host keeps its own writer, decisions and protected operations. LTT presents all addon-owned surfaces. Remove direct Ace rendering, duplicate windows, pooled-control patches and alternative Profiles pages. Use [the adoption audit](../../docs/ADOPTION.md) before making each host’s interactive comparison. Missing shared functionality goes upstream before implementation.
