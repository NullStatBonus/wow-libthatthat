# Work with an agent on your addon

Want to choose the components yourself? Use the [same task guide](../skills/ltt-addon-quickstart/references/player-tasks.md). The optional `ltt-addon-quickstart` skill helps an agent trace an existing implementation, recommend widgets and prepare a review. It stays in your development workspace.

## Install the skill

From your **addon repository root**, point `LTT_DOCS` at the LTT checkout containing this guide. Keep the skill outside your packaged addon directory.

```sh
LTT_DOCS=/absolute/path/to/wow-libthatthat
DEST=.agents/skills/ltt-addon-quickstart
mkdir -p .agents/skills
test ! -e "$DEST" && test ! -L "$DEST" && cp -R "$LTT_DOCS/skills/ltt-addon-quickstart" "$DEST"
```

If it already exists, compare the installed copy before updating it. Copy the whole directory. The agent needs the recipes, browser examples and [offline integration notes](../skills/ltt-addon-quickstart/references/integration.md). Start a fresh session in your addon repository. In a tool without skill discovery, point the agent at [SKILL.md](../skills/ltt-addon-quickstart/SKILL.md) and the relevant reference.

## Try a recommendation

```text
$ltt-addon-quickstart I want to see low supplies and inspect a row without
blocking chat. Recommend the smallest working solution. No file changes.
```

A useful answer identifies [`NewTracker`](../skills/ltt-addon-quickstart/references/player-tasks.md#supplies) and explains what you must provide. For example, your addon filters inventory and returns `{id="linen", title="Linen cloth", trailing="2 / 8"}`. The tracker sends `"linen"` to your selection callback. Verify the callback fires once, the empty state appears after restock and typing still reaches chat. Require minor 15 or later for idle keyboard release.

## Audit an existing addon

```text
$ltt-addon-quickstart Audit every entry point into Settings and Profiles.
Compare source, both manifests and our ZIP against 1.0.16. Show evidence
for each recommendation and flag anything you cannot verify. No edits.
```

Give the agent your repository and a staged ZIP if available. It should report the exact file and symbol, embedded revision and hash, active provider if observed, duplicated code to remove, host responsibilities and a test for each change. An unavailable ZIP or live client stays marked unknown.

**Practice without a real addon.** Point the agent at [LegacyStock](../tests/quickstart/LegacyStock). In `Main.lua`, `/stock` checks one item synchronously. The right result is to keep its final count label, remove the duplicated button loop when the tracker is available and stop recoloring private rows. `Provider.lua` checks one method at a time. An agent should catch that limitation, avoid assuming an active version and reserve progress bars for a multi-step scan on minor 15 or later.

For example, a registered Profiles group can have valid AceDB callbacks and still render the wrong UI. Require [the shared page](PROFILES.md), retain the store and safety checks, and verify that Reset opens one named LTT confirmation. Cancel must leave the data untouched.

## Review before implementation

```text
$ltt-addon-quickstart Build a local, interactive HTML mock for the audited
scan flow with fictional bags. Show unknown totals, progress, cancellation
and errors. Open it for review and wait before changing Lua.
```

Agree on the visible states. Ask the agent to show the exact file, list any simulations and record the approved scope. Request a new review for material changes.

```text
$ltt-addon-quickstart Implement only the approved scan flow. Keep my
scan scheduler and cancellation rules. Test both clients and verify the
ZIP. Report remaining native checks. Do not deploy, post or release.
```

## Review the result

- Compare code with the [public API](README.md). Check the minimum minor **and** required methods. An older helper may check only the first method.
- Expect one handler per accepted action. Rejected, stale or cancelled actions must have no side effects. Check unavailable capabilities and isolated installs.
- Ask for the exact [verification commands](TOOLING.md), results by client, untested native behavior and any remaining workaround. Keep credentials and real player records out of examples.
- If a shared feature is missing, request a reproduction and suggested acceptance test. Review the draft before authorizing publication.

For agent maintainers, [verify the installed skill](TOOLING.md#quickstart-verification) after updating its pin, examples or review assets.
