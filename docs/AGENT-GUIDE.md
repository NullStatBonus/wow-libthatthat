# Work with an agent on your addon

You can pick widgets yourself using the [player task recipes](../skills/ltt-addon-quickstart/references/player-tasks.md). When you want help tracing an existing addon, comparing APIs or drafting an interactive HTML preview, install the optional `ltt-addon-quickstart` skill in your development repository.

The skill keeps all recipes, browser mockups and offline integration rules local to your workspace so an agent can give accurate v1.0.20 advice without guessing. Keep it out of the addon folder you zip for players.

## Install the skill

Run these commands from your **addon repository root** with `LTT_DOCS` pointing at your local LibThatThat checkout.

```sh
LTT_DOCS=/absolute/path/to/wow-libthatthat
DEST=.agents/skills/ltt-addon-quickstart
mkdir -p .agents/skills
test ! -e "$DEST" && test ! -L "$DEST" && cp -R "$LTT_DOCS/skills/ltt-addon-quickstart" "$DEST"
```

Copy the entire `ltt-addon-quickstart` directory so the agent has [SKILL.md](../skills/ltt-addon-quickstart/SKILL.md), the [task guide](../skills/ltt-addon-quickstart/references/player-tasks.md), [Lua recipes](../skills/ltt-addon-quickstart/references/recipes.md), [styling limits](../skills/ltt-addon-quickstart/references/styling.md), [error reference](../skills/ltt-addon-quickstart/references/errors.md), API references, and the offline browser examples. If `.agents/skills/ltt-addon-quickstart` already exists, diff the old copy before replacing it.

Start a fresh agent session in your addon repository. If your tool does not auto-discover `.agents/skills`, point the agent directly at `.agents/skills/ltt-addon-quickstart/SKILL.md` and the reference file for your task.

To install the skill once for all projects, run `make install-skill` from your LibThatThat checkout. The command copies `ltt-addon-quickstart` into your user-level skills folder and replaces any earlier copy. It removes any local edits in that copy.

```sh
make install-skill                    # Claude Code: ~/.claude/skills/
make install-skill AGENT=codex        # Codex: ${CODEX_HOME:-~/.codex}/skills/
make install-skill AGENT=agy          # Antigravity: ~/.gemini/config/skills/
make install-skill AGENT=all          # all three
make install-skill AGENT=codex,agy    # a comma- or space-separated list
make install-skill SKILL_DIR=<dir>    # an explicit folder outside the checkout, overrides AGENT
```

## Try a recommendation

Start with a small, read-only prompt so you can judge the agent's advice before it touches any files.

```text
$ltt-addon-quickstart I want to show low TrailKit supplies and inspect a clicked
item without blocking chat. Recommend the smallest working LTT widget. No file changes.
```

### Signs of a good recommendation

- Names [`NewTracker`](../skills/ltt-addon-quickstart/references/player-tasks.md#supplies) and requires LibStub minor **15** or later for idle keyboard release.
- Explains what your addon supplies, such as filtering inventory into `{id = "linen", title = "Linen cloth", trailing = "2 / 8"}`, and shows that clicking sends `"linen"` to your `select` callback.
- States what to verify, including that clicking fires once, restocking shows the empty state and typing still reaches chat when the tracker is idle.
- Makes zero edits to your workspace.

## Audit an existing addon

Before refactoring settings, profiles or custom frames, ask the agent for a read-only audit grounded in your real files and ZIP.

```text
$ltt-addon-quickstart Audit every entry point into Settings and Profiles.
Compare source files, both TOC manifests and our staged ZIP against LTT 1.0.20.
Cite exact files and symbols, and mark anything you cannot verify as unknown. No edits.
```

### What to expect in the audit

- Exact file paths and function names for every slash command, launcher and frame.
- Embedded LTT revision and SHA-256 separated from any observed active LibStub provider. If you did not provide a ZIP or a live client, the agent must mark those unknown.
- A concrete list of duplicated UI code to remove, host logic to keep and one observable check per change.
- For Profiles, a requirement to mount [`NewProfilesPage`](PROFILES.md) directly with zero Ace-rendered Profiles or custom fallback, keeping your AceDB or native store intact and verifying that **Reset** opens one named LTT confirmation while **Cancel** writes nothing.

### Practice on LegacyStock first

Want to test your agent setup without risking a real addon? Point it at the [LegacyStock fixture](../tests/quickstart/LegacyStock) and ask for a read-only audit.

- In `Main.lua`, `/stock` counts one item synchronously. A strong audit keeps the final count label, removes the hand-built button loop when `NewTracker` is available and stops recoloring private pooled rows.
- In `Provider.lua`, the helper checks only one method at a time. The agent should spot that limit, avoid guessing the active minor and reserve `NewProgress` for multi-step scans on minor 15 or later.

## Review a browser mockup before Lua edits

For any visible UI change, have the agent build a working local HTML mockup with fictional data and stop for your approval before touching Lua.

```text
$ltt-addon-quickstart Build a local, interactive HTML mock for the audited
scan flow using fictional TrailKit bags. Show unknown totals, live progress,
cancellation and errors. Open it for my review and wait before editing Lua.
```

![TrailKit browser mockup showing a progress bar at Checked 17 of 50 with Advance and Cancel buttons](../skills/ltt-addon-quickstart/assets/images/scan.png)

*Illustrative browser mockup.* Click through every control locally, check narrow and wide widths, test **Cancel** and **Escape**, and ask the agent to list what is simulated. Only after you approve the exact mockup should you ask for Lua changes. Request a fresh review if the visible design changes later.

## Implement and verify

Once you approve the mockup, give the agent a narrow implementation prompt with explicit boundaries.

```text
$ltt-addon-quickstart Implement only the approved scan flow in Lua. Keep my
existing scan scheduler and cancellation rules. Run CheckThat on both clients
and verify the ZIP. List any native in-game checks still needed. Do not push,
tag or release.
```

## Verify the agent's output

Check four things before accepting any agent-written change.

1. **API and provider checks.** Compare every LTT call against the [author handbook](README.md). Confirm the code checks both the minimum minor **and** every required method, since older host helpers sometimes check only one method.
2. **Host ownership and safety.** Confirm one handler runs per accepted click. Rejected, stale or canceled actions must cause zero writes. Verify safe behavior when LTT is missing or older, and test with only your addon enabled.
3. **Profiles compliance.** If the change touches Profiles, confirm it inserts `NewProfilesPage` directly with no Ace-rendered Profiles, no duplicate confirmation and no fallback to legacy Profiles UI.
4. **Honest verification evidence.** Ask for the exact [verification commands](TOOLING.md#existing-hosts) that ran, pass/fail results for Classic Era and WoW Forever, and a clear list of native checks (fonts, focus, taint, reload) that still require running the real game clients. Confirm no credentials, real player data, mock HTML or `.agents/` files leaked into the ZIP.

If the agent hits a missing shared feature in LTT, ask for the closest public API, a safe fallback, a minimal reproduction and an acceptance test. Review the draft yourself before filing any issue.

Maintaining the skill itself? See [Quickstart verification](TOOLING.md#quickstart-verification).
