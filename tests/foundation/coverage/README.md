# Audit coverage for 1.0.17

[Finding numbers and acceptance](../../../tasks/ux-foundation/audit.md) map to
[real, named cases](../../../tasks/ux-foundation/coverage.json). These exercises
use inert host data. A passing case covers a shared composition or boundary.
The consuming addon, native client and owner review each need their own evidence.

Run `python3 -B tests/test_ux_coverage.py` for the same source checks as
`make test`. No sibling checkout, game install or external service is required.
Run `python3 -B tests/foundation/coverage/check.py` to expand the map into
`build/foundation/q0/index.json`, including source links, acceptance, dates,
test line numbers and report paths.

## Capture a candidate locally

Start at the committed candidate with the usual pinned `CT`, `ACE_LIBS`,
`CT_UI_SOURCE_ERA` and `CT_UI_SOURCE_FOREVER` environment. Set `OPERATOR` to
the tester or automation identity. Use an isolated shell so other runs keep
their default CT command.

```sh
(
  set -eu
  export CT_REAL="${CT:-ct}"
  export CT="$PWD/tests/foundation/coverage/capture.py"
  make test test-ace
  python3 -B tests/release_check.py --ace "$ACE_LIBS"
  python3 -B tests/foundation/coverage/check.py --record "${OPERATOR:?}"
)
```

If a later commit changes only documentation, pass `--candidate <full SHA>`
with `--record` to identify the original build. A changed runtime, test or
sample requires a fresh capture.

Keep all five raw reports in `build/foundation/q0/<candidate SHA>/` for local
replay. Each row inherits the candidate, operator, runtime digest, builds, locale,
harness and per-suite run dates. For each mapped file and case name, recording
requires both simulated clients in every applicable installation. Core cases
run under Vendor and Warning, settings cases under SettingsFixture, and release
cases with and without Ace. Refreshing the record clears combined approval.
Do not publish raw captures or include them in the addon ZIP.

## Close the review

Only after owner acceptance, set `combinedApproval` to `approved` and append
a line to [reviews.md](../../../tasks/ux-foundation/reviews.md) using
`**Qualification · <day month year>.** The owner approved the combined review for`
followed by the candidate SHA in backticks and a period. Run
`python3 -B tests/foundation/coverage/check.py --ready` to verify the dated
decision, replay all report checks and compare their digests.

Both native clients remain `unverified` until a tester supplies a row-specific
`native` object with `era` and `forever`. Keep untested clients `unverified`.
For each tested client supply `status` (`pass` or `fail`), `owner`, ISO `date`,
`candidate`, `build`, `locale` and an `evidence` Markdown filename under
`tasks/ux-foundation/`. An `inapplicable` exception requires the same named
owner, date and evidence plus a reason. It carries no pass.
