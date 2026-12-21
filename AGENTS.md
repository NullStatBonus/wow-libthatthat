# LibThatThat testing and playtesting

Run focused checks locally. Leave the full suites to CI. Use the [layout guide](docs/LAYOUT.md#choose-focused-checks) for changes to player-facing behavior.

- Test the affected flows on simulated Classic Era and WoW Forever. Record results and confidence separately. Skip browser verification for a flow that passes with HIGH confidence on both clients. For lower confidence, investigate the gap and use the browser only where it adds evidence. Keep interactive design approval for new visual decisions.
- Once focused offline tests pass, prepare the exact candidate for in-game review immediately. For an authorized install, back up the affected addon folders, preserve saved variables, install on both clients and verify the files against the candidate. Do not wait for CI to finish or a PR to merge. Start CI in parallel.
- Tell the owner which versions to test, the short in-game checks and where the backups are. Distinguish installed builds from live results. Report any CI failure affecting the candidate.
- Keep player-facing PRs open until the owner approves the tested build and CI is green. Recheck changes that affect playtesting before asking for approval again. Do not tag or release without authorization.
