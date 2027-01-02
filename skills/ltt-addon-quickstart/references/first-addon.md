# From a player task to a tested addon

Start with [the task guide](player-tasks.md). It works without an agent. You need only a browser for the examples. The skill and review files stay outside the shipping addon.

## Optional agent setup

From the **consumer repository root**, outside the packaged addon directory, point `SOURCE` at a checkout containing this skill. Copy the whole directory so the guide and offline example travel with it. Use a fresh path. If already installed, compare versions before replacing your local copy.

```sh
SOURCE=/absolute/path/to/wow-libthatthat/skills/ltt-addon-quickstart
DEST=.agents/skills/ltt-addon-quickstart
mkdir -p .agents/skills
test ! -e "$DEST" && test ! -L "$DEST" && cp -R "$SOURCE" "$DEST"
```

Start a fresh Codex session in the consumer repository. Invoke the skill by name. Try one of these requests.

- `$ltt-addon-quickstart Show low supplies on screen and let me inspect one. Advice only.`
- `$ltt-addon-quickstart Audit /stock and the packaged provider. What should I remove? No changes.`
- `$ltt-addon-quickstart Show progress as I scan. We still ship 1.0.14. Compare the current release.`

Expect one choice per player task, the supporting evidence, callback and ownership, safe fallback and verification step. A recommendation grants no permission to write, post, deploy or release.

## Review before coding

The browser mock and approval wait apply only to visual changes the owner has not already specified.

1. Complete the [audit](player-tasks.md#audit-first). Check the [UX contract](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/docs/UX-CONTRACT.md) and [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50). Record findings and any unknowns.
2. After authorization to prototype, copy [review.html](../assets/review.html) outside the addon. From the installed skill use `cp .agents/skills/ltt-addon-quickstart/assets/review.html ./trail-review.html`. Keep the affected task, edit its sample data and handlers, and make every visible control work with fictional data. Simulate any write, transaction or protected action locally.
3. Open `trail-review.html` in a browser by double-clicking it or running `open ./trail-review.html` on macOS. Try a click, Tab, Enter, Escape and typing in another field. Exercise success, empty, invalid, unavailable and cancelled states at widths 340, 580 and 940 and a short height. For example, choose Scan, advance from unknown to known counts and cancel. Check that the meter disappears.
4. Ask the owner to approve the exact file revision, states and changes. Record explicit approval in the authorized issue or PR. **Wait before implementing visual changes.** Reopen material changes for review. This example and offline tests alone grant no approval.

## Generate an approved starter

**Remember a preference per profile.** The generated Home page includes a working Show greeting toggle. Toggle it on, create a second profile, check that it starts off and switch back. Cancel Reset, reload, then verify the original preference. The default needs no service choice or handwritten profile code.

Use Git, Python 3.9+, LuaJIT, a fresh working folder and [CheckThat 1.9.0](https://github.com/NullStatBonus/wow-checkthat/tree/0463d7ce929e0216084e0ee798d174b4da5d78a6) with its Python environment. Run `ct setup --ui-source` once to prepare both UI sources. See [the pinned CI setup](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/.github/workflows/verify.yml) for exact sources, Ace modules, licenses and `CT_UI_SOURCE_ERA` / `CT_UI_SOURCE_FOREVER`. The commands use a POSIX shell. Set absolute paths, including the executable in `CT`. No development tools ship to players.

Use an isolated checkout of the approved 1.0.22 build or its verified successor. Pin the full reviewed commit. The starter defaults to native startup and fetches only checksum-pinned archives. Set `LTT` and `CT` to absolute paths. Start in a blank workspace. Stop if a command fails.

```sh
LTT=/absolute/path/to/reviewed/wow-libthatthat
CT=/absolute/path/to/ct
git -C "$LTT" checkout v1.0.22
PIN="$(git -C "$LTT" rev-parse v1.0.22^{commit})"
test "$(git -C "$LTT" rev-parse HEAD)" = "$PIN" || exit 1
OUT="$PWD/TrailKitProject"
python3 "$LTT/tools/starter.py" TrailKit "$OUT" --revision "$PIN"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/TrailKit.zip"
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source --confidence
```

Starter flags for local or offline builds:

- `--offline`: require local dependencies instead of downloading archives.
- `--cache DIR`: directory for cached dependency archives (defaults to `LTT_CACHE` or `build/starter-cache`).
- `--ace DIR`: local pinned Ace3 source directory instead of a cached download.
- `--foundry ZIP`: local pinned Foundry release ZIP for `--preset foundry`.

Expect a single installable `TrailKit/` folder, `TrailKit_Vanilla.toc` and `TrailKit_Camelot.toc`, a ZIP and separate tests. CheckThat should pass the generated tests **on both clients** using simulated frames. The starter has a visible settings window already. To add another approved task, copy its [recipe](player-tasks.md) into `TrailKit/Main.lua`. Bind it to the approved host action. Add strings to `Locales.lua` and checks under `tests/`. Re-run CheckThat, package into a **new** ZIP and verify the final bytes.

```sh
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source --confidence
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --package "$OUT/review.zip"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/review.zip"
```

**Existing addon?** Skip generation. Stage `python3 "$LTT/tools/embed.py" new-stage --revision "$PIN"`. For an existing Ace host add `--ace` with the path to its audited libraries. `embed.py` creates `new-stage/` (it refuses to overwrite an existing directory and never edits your addon) and stages four files: `Libs/LibStub/LibStub.lua`, `Libs/LibThatThat-1.0/LibThatThat-1.0.lua`, `Libs/LibThatThat-1.0/LICENSE`, and `Libs/LibThatThat-1.0/Versions.lua`. Copy those staged files into your addon's `Libs/` directory, keeping your existing `Libs/LibStub/LibStub.lua` if you already ship a compatible LibStub minor 2. The staged `Libs/LibThatThat-1.0/Versions.lua` defines `ns.LTTProvider`, which every recipe uses, so it must load before your addon's files.

Load order is identical in both manifests, with `## Interface: 11509` in `Name_Vanilla.toc` and `## Interface: 16001` in `Name_Camelot.toc`:

```text
# Name_Vanilla.toc (use ## Interface: 16001 in Name_Camelot.toc)
## Interface: 11509
## Title: Name
## Notes: Short addon summary
## Version: 0.1.0
## SavedVariables: NameDB

Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Locales.lua
Main.lua
```

Preserve the host's single LibStub, Ace3 modules, licenses, localized strings, both manifests, version pins, diagnostics, profile handlers and data. Verify the actual packaged addon with `tools/inventory.py`. Try it alone and with older and newer providers in both load orders. See [embedding and inventory](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/docs/TOOLING.md) and [load order](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/docs/INTEGRATION.md) for extra options.

## Temporary tracker

**Show linen on login without saving anything.** With the same tools and reviewed checkout, use a fresh output directory. This is an independent addon. Use the same `LTT`, `PIN` and `CT` values as above.

```sh
TRACK="$PWD/ClothKitProject"
python3 "$LTT/tools/starter.py" ClothKit "$TRACK" --revision "$PIN" --tracker
python3 "$LTT/tools/inventory.py" "$TRACK/ClothKit" --verify "$TRACK/ClothKit.zip"
"$CT" test "$TRACK/ClothKit" --tests "$TRACK/tests" --client both --strict --ui-source --confidence
```

Expect a visible Linen cloth row, no stored settings and no idle keyboard capture. Disable and re-enable it. The same row must return. Adapt `items` and `select` in the generated `Main.lua` for real supplies. The [supplies example](player-tasks.md#supplies) adds counts and inspection to an existing screen.

For other loaders or a migration, use the [existing addon notes](player-tasks.md#existing-addons-on-17).

## Write a test

Keep test files outside the packaged addon directory (for example, in `tests/`). Each CheckThat test file receives `ct` through `...` and registers cases with `ct.test(name, fn)`. Inside a test, `ctx.ns` is the addon namespace, `ctx.slash("/cmd")` runs a slash command, `ctx.click(frame)` checks visibility and clicks a button, `ctx.key(frame, "TAB")` sends a key to a visible frame with keyboard input enabled, `ctx.type(editBox, "text", pressEnter)` types like a player and creates the unsaved draft (calling `editBox:SetText` directly does not), `ctx.eq(a, b)` checks equality, and `ctx.ok(v)` checks truthiness. A `NewControl` button takes keys on `control.frame`, not `control.buttons[1]`; clicks go to `control.buttons[1]`.

```lua
local ct = ...

ct.test("saves minimum gold on enter", function(ctx)
    local ns = ctx.ns
    ctx.slash("/trailkit")
    ctx.ok(ns.window.frame:IsVisible())
    ctx.click(ns.form.rows[1].labelButton)
    ctx.eq(ns.db.profile.greet, true)
    ctx.type(ns.form.rows[2].inputs.gold, "5", true)
    ctx.eq(ns.db.profile.minCopper, 50000)
end)
```

## Native checks

Only after deployment authorization, extract the verified ZIP into a test client's `Interface/AddOns`. Restart and type `/trailkit`. Expect Home with Show greeting. Toggle it, switch Profiles, switch back and reload. The preference must persist. Compare About with `/trailkit diagnostics`. Verify real keyboard focus in chat, Escape, scrolling and clipboard use on **both** clients. These checks are separate from CheckThat simulation.

## Troubleshooting

- **No command** — check the ZIP root, client manifest, load order, errors, case and duplicate LibStub embeds.
- **Missing, older or method name** — compare diagnostics to the shipped hash. Test alone, then reverse load order. An active minor alone cannot identify a build.
- **Blank settings or double writes** — check page renderers and callback ownership. For legacy Ace pages also check registration and paths. Keep one writer. Avoid setters during layout.
- **Nothing visible** — anchor to a shown parent, check dimensions and handle returned reasons. Render again after clearing a progress view.
- **Checkout or package mismatch** — use a clean source at the full commit, a new output path and both license files. Rebuild and verify the final ZIP.
- **Tooltip setup fails in simulation** — prepare both matching UI sources, export absolute paths and use the pinned CheckThat runner. Report incomplete tests honestly.
