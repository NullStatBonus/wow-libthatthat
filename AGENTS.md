# LibThatThat testing and playtesting

Use the [layout guide](docs/LAYOUT.md#choose-focused-checks) for changes to player-facing behavior.

- Test the affected flows on simulated Classic Era and WoW Forever. Record results and confidence separately. Skip browser verification for a flow that passes with HIGH confidence on both clients. For lower confidence, investigate the gap and use the browser only where it adds evidence. Keep interactive design approval for new visual decisions.
- Once focused offline tests pass, prepare the exact candidate for in-game review immediately. For an authorized install, back up the affected addon folders, preserve saved variables, install on both clients and verify the files against the candidate. Do not wait for CI to finish or a PR to merge. Start CI in parallel.
- Tell the owner which versions to test, the short in-game checks and where the backups are. Distinguish installed builds from live results. Report any CI failure affecting the candidate.
- Keep player-facing PRs open until the owner approves the tested build and CI is green. Recheck changes that affect playtesting before asking for approval again. Do not tag or release without authorization.

## Testing by development stage

- **During development, run FOCUSED tests only.** Use `make test-fast FOCUS=...` or the smallest relevant test command. Exercise affected player flows on both simulated clients. Do not run exhaustive suites on intermediate edits, saves, pushes or playtest installs.
- `make ci` reproduces the routine automated checks. GitHub runs these on PRs and main. Keep manual full runs for independent reproduction.
- **Only after implementation and focused checks are complete**, commit the finished candidate and run `make verify-release` locally before merge. This runs CI checks and the full suite, including `make integration`. Keep logs and the exact commit. A failure blocks merge.
- Immediately before merge, require `make verify-status` on the clean PR head, green required GitHub checks and any required owner playtest approval. A different commit or dirty tree invalidates the result. Return to focused tests during fixes, then repeat full verification once work is complete. For coordinated changes verify each affected repository.

## Changelog

- Order `CHANGELOG.md` entries by `New:`, `Changed:`, `Fixed:`, and `Removed:`. Bold the main item. For each fix, say what players or addon authors saw before. Write one short line per entry in ASD-STE100 Simplified Technical English. Use active voice, simple tenses, common words, one fact per sentence, and at most 20 words per sentence. Describe what players and addon authors see. Put signatures, option lists and implementation details in the `docs/` guides and the skill reference.
- Head each release `## X.Y.Z` and add `(minor N)` for the LibStub minor.
