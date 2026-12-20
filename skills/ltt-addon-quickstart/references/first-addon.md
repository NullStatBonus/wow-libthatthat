# From a player task to a tested addon

Start with [the task guide](player-tasks.md). It works without an agent. You need only a browser for the examples. The skill and review files stay outside the shipping addon.

## Optional agent setup

From the **consumer repository root**, outside the packaged addon directory, point `SOURCE` at a checkout containing this skill. The runtime commit predates the author tools. Copy the whole directory so the guide and offline example travel with it. Use a fresh path. If already installed, compare versions before replacing your local copy.

```sh
SOURCE=/absolute/path/to/wow-libthatthat/skills/ltt-addon-quickstart
DEST=.agents/skills/ltt-addon-quickstart
mkdir -p .agents/skills
test ! -e "$DEST" && test ! -L "$DEST" && cp -R "$SOURCE" "$DEST"
```

Start a fresh Codex session in the consumer repository. Invoke the skill by name. Try one of these requests.

- `$ltt-addon-quickstart Show low supplies on screen and let me inspect one. Advice only.`
- `$ltt-addon-quickstart Audit /stock and the packaged provider. What should I remove? No changes.`
- `$ltt-addon-quickstart Show progress as I scan. We still ship 1.0.14. Compare the candidate.`

Expect one choice per player task, the supporting evidence, callback and ownership, safe fallback and verification step. A recommendation grants no permission to write, post, deploy or release.

## Review before coding

1. Complete the [audit](player-tasks.md#audit-first). Check the [UX contract](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/UX-CONTRACT.md) and [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50). Record findings and any unknowns.
2. After authorization to prototype, copy [review.html](../assets/review.html) outside the addon. From the installed skill use `cp .agents/skills/ltt-addon-quickstart/assets/review.html ./trail-review.html`. Keep the affected task, edit its sample data and handlers, and make every visible control work with fictional data. Simulate any write, transaction or protected action locally.
3. Open `trail-review.html` in a browser by double-clicking it or running `open ./trail-review.html` on macOS. Try a click, Tab, Enter, Escape and typing in another field. Exercise success, empty, invalid, unavailable and cancelled states at widths 340, 580 and 940 and a short height. For example, choose Scan, advance from unknown to known counts and cancel. Check that the meter disappears.
4. Ask the owner to approve the exact file revision, states and changes. Record explicit approval in the authorized issue or PR. **Wait before implementing visual changes.** Reopen material changes for review. This example and offline tests alone grant no approval.

## Generate an approved starter

Use Git, Python 3.9+, LuaJIT, a fresh working folder, a verified Ace3 Libs directory and [CheckThat 1.5.0](https://github.com/NullStatBonus/wow-checkthat/tree/806f51ec482719320e281de100aca0445d0fbcfd) with its Python environment and both UI sources prepared. See [the pinned CI setup](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/.github/workflows/verify.yml) for exact sources, Ace modules, licenses and `CT_UI_SOURCE_ERA` / `CT_UI_SOURCE_FOREVER`. The commands use a POSIX shell. Set absolute paths, including the executable in `CT`. Access to the private LTT source is required. No development tools ship to players.

From a blank directory, use the precise 1.0.15 candidate in a separate checkout. If you already have this exact clean revision set `LTT` to that path and skip cloning. Do not switch a working consumer checkout or assume a release tag exists.

```sh
PIN=9e3978dd36114f9219e91eaf58131620127b7ffc
LTT="$PWD/ltt-source"
git clone --no-checkout https://github.com/NullStatBonus/wow-libthatthat.git "$LTT"
git -C "$LTT" fetch origin pull/82/head
git -C "$LTT" checkout --detach "$PIN"
```

After approval, set the two local paths below and run from the blank workspace. `TrailKitProject` must not exist. Stop if any command fails.

```sh
ACE_LIBS=/absolute/path/to/KeepThat/Libs
CT=/absolute/path/to/wow-checkthat/tools/ct
OUT="$PWD/TrailKitProject"
python3 "$LTT/tools/starter.py" TrailKit "$OUT" --revision "$PIN" --ace "$ACE_LIBS"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/TrailKit.zip"
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
```

Expect a single installable `TrailKit/` folder, `TrailKit_Vanilla.toc` and `TrailKit_Camelot.toc`, a ZIP and separate tests. CheckThat should pass two starter tests **per client** using simulated frames. The starter has a visible settings window already. To add another approved task, copy its [recipe](player-tasks.md) into `TrailKit/Main.lua`. Bind it to the approved host action. Add strings to `Locales.lua` and checks under `tests/`. Re-run CheckThat, package into a **new** ZIP and verify the final bytes.

```sh
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --package "$OUT/review.zip"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/review.zip"
```

**Existing addon?** Skip generation. Follow [embedding and inventory](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/TOOLING.md) and the [load order](https://github.com/NullStatBonus/wow-libthatthat/blob/9e3978dd36114f9219e91eaf58131620127b7ffc/docs/INTEGRATION.md). Stage `python3 "$LTT/tools/embed.py" new-stage --revision "$PIN" --ace "$ACE_LIBS"`. Preserve the host's single LibStub, Ace3 modules, licenses, localized strings, both manifests, version pins, diagnostics, profile handlers and data. Verify the actual packaged addon. Try it alone and with older and newer providers in both load orders.

## Native checks

Only after deployment authorization, extract the verified ZIP into a test client's `Interface/AddOns`. Restart and type `/trailkit`. Expect Home with Show greeting. Toggle it, switch Profiles, switch back and reload. The preference must persist. Compare About with `/trailkit diagnostics`. Verify real keyboard focus in chat, Escape, scrolling and clipboard use on **both** clients. These checks are separate from CheckThat simulation.

## Troubleshooting

- **No command** — check the ZIP root, client manifest, load order, errors, case and duplicate LibStub embeds.
- **Missing, older or method name** — compare diagnostics to the shipped hash. Test alone, then reverse load order. An active minor alone cannot identify a build.
- **Blank settings or double writes** — check Ace modules, tree registration, option paths and callbacks. Keep one writer. Avoid setters during layout.
- **Nothing visible** — anchor to a shown parent, check dimensions and handle returned reasons. Render again after clearing a progress view.
- **Checkout or package mismatch** — use a clean source at the full commit, a new output path and both license files. Rebuild and verify the final ZIP.
- **Tooltip setup fails in simulation** — prepare both matching UI sources, export absolute paths and use the pinned CheckThat runner. Report incomplete tests honestly.
