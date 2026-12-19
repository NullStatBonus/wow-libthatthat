# Player messages, diagnostics and evidence

**Roadmap baseline · 18 December 2026** · [GitHub tracker #42](https://github.com/NullStatBonus/wow-libthatthat/issues/42) · [Release roadmap](../ROADMAP.md) · [Implementation checklist](todo.md)

**Start with Closest Vendor and Don’t Do That.** Turn a 30-message typo into one useful correction. Keep debug recording on when requested and stop echoing technical entries into chat. Both changes can ship independently on existing dependencies.

**In parallel, protect support copies and verify merchant outcomes.** KeepThat’s stock report can include character names. Don’t Do That’s report can include profile names. SellThat’s Copy snapshot bypasses the visible filter. These are local copy risks. The tests found no outgoing chat.

## Decisions for review

| Decision | Recommended default | What the player experiences |
| --- | --- | --- |
| How much chat? | Quiet routine logins. One short reply to an explicit command. Up to three messages for help or status. Keep topic and full detail available. | A typo points to the right command. An unexpected scope change, actionable failure or important upgrade still gets an explanation. |
| What does debug mean? | Record locally. Keep existing opt-in settings, evidence and retention. Preserve SellThat’s continuous history. | One acknowledgement explains what is recording and where to review it. A technical chat stream would require a separate explicit choice. |
| What does Copy include? | A previewed, redacted support summary by default. Label any optional history or filtered selection explicitly. | The player can see exactly what will be copied. No automatic sharing. |
| Where does the standard live? | Document the behavior and test it across addons. Use the [per-host logger](../docs/LOGGING.md) and approved [minor 12 formatter](../docs/COMMUNICATIONS.md#local-chat-api) for shared title and link handling. | Consistent wording, prefixes and controls with independent installs. No central log, required companion or global chat interception. |

## What changed since the audit

The local research files are `~/projects/wow-research/addon-ux-audit.md` and `chat-comparison.html`. The comparison illustrates proposed copy and captured output. It has no approval status for implementation.

The repositories have advanced since the audit. The tested command behavior is unchanged. The table distinguishes GitHub default branches from open PR heads checked locally. Versions come from source manifests. Installed ZIPs and native clients were outside this review.

| Project | Default branch | Reviewed work | Consequence |
| --- | --- | --- | --- |
| LibThatThat | [1.0.11 · 9d7fd38](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.11) | [#41 merged](https://github.com/NullStatBonus/wow-libthatthat/pull/41), tag CI passed | Reuse copy, About, version reporting, status, confirmation, sound, toasts and tooltip sections. There is no common chat writer or log store. |
| Closest Vendor | 1.14.2 · 00b75ffd | [#116](https://github.com/NullStatBonus/wow-closestvendor/pull/116) · 1.14.3 · 64f26c6 | Better merchant request wording is in review. Command volume remains high. No LTT embed. |
| Don’t Do That | 1.1.0 · daf3b281 | [#120](https://github.com/NullStatBonus/wow-dontdothat/pull/120) · 1.1.1 · a14f445 | Price settlement work leaves debug echo and bundle revalidation separate. No LTT embed. |
| KeepThat | 1.0.0 · 8c759e96 · minor 6 | [#85](https://github.com/NullStatBonus/wow-keepthat/pull/85) · 1.0.0 · cbccea5 · minor 11 | Settings recovery and Profiles progressed. Keep concise help and stock detail. Shorten status and protect copied character data. |
| SellThat | 0.32.0 · 422b2f01 | [#104](https://github.com/NullStatBonus/wow-sellthat/pull/104) · 0.33.0 · 8920ee9 · minor 7 | Transaction changes do not add status/debug commands. Copy still includes hidden rows. |
| CheckThat | 1.5.0 · 2251e2de | [#1014](https://github.com/NullStatBonus/wow-checkthat/pull/1014) · c26ae92b | Runner concurrency changed. API 5 still conflicts with the API 4 contract table. Keep its own player UI and CLI independent. |

### Measured replies

Local messages per action before visual wrapping. Both simulated clients agreed. The first column describes the earlier login capture, corroborated by the combined run. The standalone checks measure commands.

| Addon | First login | Help | Status | Typo | Debug on / off |
| --- | ---: | ---: | ---: | ---: | ---: |
| Closest Vendor | 0 | 32 | 27 | 30 | 1 / 1 |
| Don’t Do That | 4 | 5 | 4 | 2 | 2 / 2 |
| KeepThat | 0 | 1 | 14 | 1 | 1 / 1 |
| SellThat | 0 | 3 | 3 | 3 | 3 / 3 |
| CheckThat reference | 1 | 1 | 7 | 1 | 1 / 1 |

SellThat returns general help for status, typos and both debug requests. A three-line budget alone would miss that failure. Test the meaning and actual state of every reply. Keep CheckThat’s own messages unchanged in this work.

## What players should see

| Situation | Proposed behavior or example |
| --- | --- |
| Unknown command | `[Closest Vendor] Unknown command. Type /cvn help.` Omit pasted input. Invalid arguments give the specific valid syntax. No mutation. |
| Recording starts | `[Don't Do That] Debug recording on. Repeat the issue, then type /ddt log.` Preserve the original internal marker exactly once. |
| Recording is continuous | `[SellThat] The latest 200 entries are always recorded. Type /st log to review them.` A request for off must never claim recording stopped. |
| Incomplete stock | `[KeepThat] Bank stock is incomplete. Open your bank to refresh it.` Keep character detail in the local stock view. |
| Partial sale | `[SellThat] Sold 3 of 5 stacks for 42s. Prices changed. Review the remaining 2.` Use only confirmed quantities, totals and known causes. |
| Several addons respond | Closest Vendor reports a request. Don’t Do That asks the configured question. KeepThat explains a protection. SellThat reports confirmed sales. Each decision has one responsible addon. |

Use the localized display title once in brackets and normal chat color for the body. Express severity in words. Localize complete sentences, plurals and units. Preserve valid game links and escape untrusted text once. Never send a local notice to a party, guild or public channel. Opening, refreshing, polling and successful routine edits should update the visible surface quietly.

Use the same terms in Settings, tooltips, help, warnings, receipts and support reports. Distinguish **requested**, **confirmed**, **estimated**, **unknown**, **unavailable** and **stale**. Use exact amounts for decisions, signed changes for differences and explicit units. Zero is a measured value. A warning gives the reason, consequence and safe next step. Respect existing recap choices, mute settings and moved anchors.

## Proposed delivery sequence

| Boundary | Scope and exit decision |
| --- | --- |
| **Baseline and documentation** | Preserve the current tests as repeatable fixtures. Correct CheckThat’s API and clock documentation separately. No runtime release. |
| **First independent addon PRs** | Closest Vendor compact commands and Don’t Do That quiet recording. Verify one useful correction and one acknowledgement with unchanged evidence. Review both examples before extracting shared code. |
| **Support and transaction safety, starting immediately** | Fix copy scope and redaction in each host. Reproduce the linked merchant and auction risks independently of chat polish. A failed transaction test blocks that host’s affected behavior. |
| **Remaining addon PRs** | KeepThat compact status and SellThat truthful commands, unified title and confirmed clear. Apply the standard to approved Settings, alert, tooltip and copy surfaces through existing adoption issues. |
| **LTT 1.0.12 candidate** | The owner approved building the formatter first. Test real adoption in both pilots with the [minor 12 API](../docs/COMMUNICATIONS.md#local-chat-api). Keep all host policy local. |
| **Later evidence-driven work** | Consider shared report layout after two real redacted reports need it. Revisit screen reservations only if default placement trials still fail. Evaluate separate audio, visual and recap preferences with migration tests. Keep the three-choice item popup native. |

### Four outputs with different rules

1. **Player chat** answers a command or gives an actionable outcome. The host owns policy, localization, timing, cooldowns and gameplay.
2. **Support copy** starts with version, client/build, scope category, test mode, recording and data freshness. Follow with disabled features, reasons, last failure, relevant state, active and embedded libraries, then explicitly selected sanitized history. Build from allowed fields. Exclude names, raw chat, unrelated settings and unreviewed history. Keep run evidence and trading exports separate. Use [LTT copy and version APIs](../docs/INTEGRATION.md) where embedded.
3. **Maintainer history** stays local. Use `HH:MM:SS [Addon] [LEVEL] [Area] message` on new writes. Keep existing storage, enablement, marker text, clocks, limits, ordering and clear semantics. Redact a copy at export time. A failed, cancelled or closed copy must never clear the local history.
4. **CheckThat evidence** keeps existing match text, cases, facts, command registrations and return values. Use current-state observations for state and run-scoped facts for outcomes. Missing evidence stays unverified. Never derive a verdict from localized chat.

| Owner | Local source to preserve | Clock and retention |
| --- | --- | --- |
| Closest Vendor | `ClosestVendorCharDB.log.entries` | Opt-in, 1,000 timestamped entries, elapsed `GetTime()` |
| Don’t Do That | `DontDoThatDB.global.log.entries` | Opt-in, 500 default, epoch seconds |
| KeepThat | `KeepThatDB.global.log` | Opt-in, 300 strings. Session failures remain available when off |
| SellThat | `SellThatDB.log` | Always on, 200 strings |
| CheckThat | `CheckThatDB.global.log.entries` | 300 timestamped entries, independent of runs and facts |

### Verification and limits

The following measurements describe the original comparison. The [repeatable suite](../docs/COMMUNICATIONS.md) pins one command baseline per addon, adds a legacy KeepThat case and expands transaction coverage. Its totals are separate.

- **78 offline checks passed.** Reused the audit’s synthetic CheckThat fixtures on Era and Forever. Ten command-count runs on default branches, ten on PR heads, 56 on PR heads simulating CheckThat missing, late and APIs 1–5, plus two combined login/reload runs. The combined fixture adds a test-only dependency order. No external chat in the checked paths. Simulated API surfaces do not prove compatibility with every historical binary.
- **10/10 plans passed** `ct validate --strict` and `ct lines --strict`. The current plans contain 152 debug source references (previously 149), 39 facts and 12 errors. The scan found 157 source patterns, zero missing and 12 partial matches. Counts measure different things. No timed `within` keys appeared. No live verdicts inferred.
- Keep both client tracks, independent install, older/equal/newer LibStub providers in both load orders, rollback and unchanged saved state in scope. Exercise log rollover, repeated lines, reload, clock reversal, interrupted runs and copy cancellation. Recheck current PR heads before implementation.
- **Visual approval remains required.** Generate a working host-specific HTML mock with realistic synthetic data, open it in a browser and obtain explicit owner approval before changing visual presentation. Cover error, empty, cancel, narrow, long translation and keyboard paths. Reapprove material changes. No walkthroughs or routine per-row resets. Native wrapping, font, sound, protected actions, redirects and copy shortcuts need separate in-game verification.

**Next review** · Compare the two pilot implementations against the baseline. Use the [implementation checklist](todo.md) to review the affected files, existing issues and test cases. Record the net production code change in each host after adoption.
