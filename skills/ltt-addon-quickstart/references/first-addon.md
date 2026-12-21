# Build your first addon with LibThatThat

**TrailKit** is a complete working starter addon. It opens a settings window, saves a separate greeting preference per profile and reports its embedded library versions. By the end of this walkthrough you will have one verified ZIP that loads cleanly on Classic Era and WoW Forever, plus offline tests that catch regressions before you launch the game.

Have an addon already? [Connect one widget](integration.md). Want help from an agent? [Install the skill](#optional-agent-setup). Neither an agent nor a game install is needed to try the [offline examples](../assets/review.html).

## Review before coding

Previewing interactions in a browser catches layout, Cancel, Escape and focus issues in seconds before you touch Lua.

Open `assets/review.html` from the skill folder in a browser. On GitHub, download the raw file first. Choose **Switch profiles** and turn off **Show greeting** on Home. Open **Profiles** and choose **Raid** under **Existing Profiles**.

![TrailKit browser preview showing the confirmation dialog when switching from Default to Raid with Cancel first](../assets/images/switch.png)

Choose **Cancel** first and confirm **Default** stays active. Repeat the selection and approve the switch. You should see one confirmation per attempt. Switch back to **Default** and open **Home** to confirm its greeting is still off. Reloading the page resets the fictional data.

When designing your own screen, [audit the player task](player-tasks.md#audit-first) first. Copy `review.html` outside the addon folder you plan to ship, swap in fictional data for your addon and make every visible control work. Test short and long names, empty lists, errors, Cancel, Escape and typing in another field across 340, 580 and 940 px widths plus a short window. Open the working mock for the owner and get explicit approval before writing visual Lua. Repeat the review for material design changes.

## Generate an approved starter

Use a fresh working folder and one shell session. These commands run in a POSIX shell with Git, Python 3.9+, curl, tar and shasum, plus read access to the [LTT repository](https://github.com/NullStatBonus/wow-libthatthat). Stop immediately if any command fails. Nothing here modifies existing addons.

### 1. Get the library

Cloning the pinned tag gives you the reviewed LTT runtime and the packaging scripts.

```sh
PIN=617f688f80f56a14695883863dc699a361852948
LTT="$PWD/ltt-source"
OUT="$PWD/TrailKitProject"
git clone --branch v1.0.16 --depth 1 https://github.com/NullStatBonus/wow-libthatthat.git "$LTT"
git -C "$LTT" rev-parse HEAD
```

The printed commit hash must match `PIN`. The starter generator verifies both that commit and the runtime bytes. If you already have a clean checkout at that exact revision, set `LTT` to its absolute path and skip the clone.

### 2. Prepare Ace3

TrailKit uses AceDB for saved profiles and Ace3 for ordinary registered settings pages. Staging the pinned Ace3 archive gives you the exact modules and license tested in [release CI](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/.github/workflows/verify.yml). If you already have those vetted modules alongside `VERSIONS.txt` and `LICENSE-Ace3.txt`, set `ACE_LIBS` to that directory and skip the download.

```sh
ACE_LIBS="$PWD/Ace3"
ACE_PIN=ac3d1225037e0dc74e025a72342c0f7824aae147
curl -fsSL --retry 3 "https://codeload.github.com/WoWUIDev/Ace3/tar.gz/$ACE_PIN" -o ace3.tar.gz
echo 'b7e14bfe7c73c6b3f38af285d7916905c8298f3779012c8430180e770c2968d1  ace3.tar.gz' | shasum -a 256 -c -
mkdir "$ACE_LIBS"
tar -xzf ace3.tar.gz --strip-components=1 -C "$ACE_LIBS"
cp "$ACE_LIBS/LICENSE.txt" "$ACE_LIBS/LICENSE-Ace3.txt"
echo "Commit: $ACE_PIN" > "$ACE_LIBS/VERSIONS.txt"
```

Expect `ace3.tar.gz: OK` from `shasum` before unpacking.

### 3. Build and verify the ZIP

This step generates the dual-client addon folder, starter tests and player archive, then checks that every packaged file matches the stage.

```sh
python3 "$LTT/tools/starter.py" TrailKit "$OUT" --revision "$PIN" --ace "$ACE_LIBS"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/TrailKit.zip"
```

Confirm both commands exit cleanly and produce this layout.

```text
TrailKitProject/
  TrailKit.zip                 give this file to players
  TrailKit/
    TrailKit_Vanilla.toc       Classic Era
    TrailKit_Camelot.toc       WoW Forever
    Main.lua                   commands, settings and profile operations
    Locales.lua                strings
    Libs/                      runtime copies, versions and licenses
  tests/test_settings.lua      development only
```

## Test both clients

Running CheckThat offline verifies both Classic Era and WoW Forever load paths, profile persistence and upgrade behavior without opening the game. Install LuaJIT and `unzip` first. If you already have CheckThat 1.5.0 configured with both UI source variables, set `CT` to its absolute executable path. Otherwise run this setup once from the same folder.

<details>
<summary>Set up the standalone CheckThat toolkit</summary>

```sh
curl -fsSL --retry 3 https://github.com/NullStatBonus/wow-checkthat/releases/download/v1.5.0/CheckThat-toolkit-1.5.0.zip -o toolkit.zip
echo '953a8581f3def0ffb407f3357ffd5c9ca5b2a9648b46a2bc53f170298bdb0e35  toolkit.zip' | shasum -a 256 -c -
unzip -q toolkit.zip 'ct-test-plan/ct/*'
RUNNER="$PWD/ct-test-plan/ct"
CT="$RUNNER/tools/ct"
chmod +x "$CT"
python3 -m venv "$RUNNER/.venv"
"$RUNNER/.venv/bin/pip" install -r "$RUNNER/requirements.txt"
"$RUNNER/.venv/bin/python" "$RUNNER/tools/ui_source.py" --prepare era --helper GameTooltipMixin.OnLoadGameTooltip
"$RUNNER/.venv/bin/python" "$RUNNER/tools/ui_source.py" --prepare forever
export CT_UI_SOURCE_ERA="$RUNNER/build/wus-classic_era"
export CT_UI_SOURCE_FOREVER="$RUNNER/build/wus-forever"
```

</details>

```sh
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
```

Expect **three tests per client**, six passes total. The suite checks the unavailable notice when Profiles is missing, preference isolation across profile switches and reload, and safe upgrades over existing saved values. See [the starter tests](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/samples/starter/test_settings.lua).

## Native checks

Offline tests verify logic, while native clients verify fonts, sizing, focus and taint. On an authorized test installation, extract `TrailKit.zip` into `Interface/AddOns` so `TrailKit/TrailKit_Vanilla.toc` sits one folder below `AddOns`. Restart the client and enable **only** TrailKit.

1. Type `/trailkit`. **Home** opens. Clear **Show greeting**.
2. Open **Profiles**, enter `Gathering` under **New** and click **Okay**. Switch to **Home** and confirm the new profile starts with **Show greeting** enabled.
3. Return to **Profiles** and select **Default** under **Existing Profiles**. Accept the single named confirmation and confirm **Show greeting** is still off.
4. Click **Reset Profile**, choose **Cancel**, then run `/reload`. Confirm your preference survived and compare **About** with `/trailkit diagnostics`.
5. Repeat on the other client. Close the window and type in chat to confirm keyboard focus returned cleanly. Record these live results separately from simulated runs.

## Make your first change

Edit the greeting to confirm your edit-test-package loop works end to end. For a German client, update the translation of `Hello!` in `Locales.lua`. For English, edit the greeting text in `Main.lua` and update its matching key in `Locales.lua`.

To add another interaction, pick a [tested recipe](player-tasks.md), bind it to a real event or button and add a matching assertion under `tests/`. The original `TrailKit.zip` is a snapshot from generation, so re-run tests and build a fresh verified ZIP after every edit.

```sh
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --package "$OUT/review.zip"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/review.zip"
```

Extract `review.zip` into your test client, reload and run `/trailkit` to see your updated greeting live.

## Troubleshooting

| Symptom | First check |
| --- | --- |
| Generator refuses the output folder | Pick a new directory that does not exist yet so any prior project stays intact. |
| `/trailkit` does nothing in game | Verify `TrailKit/TrailKit_Vanilla.toc` or `TrailKit_Camelot.toc` sits one level below `AddOns`, check filename case and look for Lua load errors. |
| Blank settings page or double writes | Register the AceConfig tree once, keep one writer and never mutate saved data during render. |
| Progress meter stays invisible | Anchor it to a visible parent with nonzero dimensions, and call `Render` before `Update` and again after `Clear`. |
| CheckThat reports `expected commit` | The exported UI source belongs to a different toolkit version. Run the matching toolkit setup above in a fresh folder and export both paths again. |
| Tests cannot load tooltip helpers | Confirm `$CT`, `CT_UI_SOURCE_ERA`, `CT_UI_SOURCE_FOREVER` and the Era `--helper GameTooltipMixin.OnLoadGameTooltip` step all completed cleanly. |
| Library missing, older or partial | [Check the provider](integration.md#check-the-provider) and test with only your addon enabled so another addon cannot mask a packaging error. |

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

1. Complete the [audit](player-tasks.md#audit-first). Check the [UX contract](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/UX-CONTRACT.md) and [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50). Record findings and any unknowns.
2. After authorization to prototype, copy [review.html](../assets/review.html) outside the addon. From the installed skill use `cp .agents/skills/ltt-addon-quickstart/assets/review.html ./trail-review.html`. Keep the affected task, edit its sample data and handlers, and make every visible control work with fictional data. Simulate any write, transaction or protected action locally.
3. Open `trail-review.html` in a browser by double-clicking it or running `open ./trail-review.html` on macOS. Try a click, Tab, Enter, Escape and typing in another field. Exercise success, empty, invalid, unavailable and cancelled states at widths 340, 580 and 940 and a short height. For example, choose Scan, advance from unknown to known counts and cancel. Check that the meter disappears.
4. Ask the owner to approve the exact file revision, states and changes. Record explicit approval in the authorized issue or PR. **Wait before implementing visual changes.** Reopen material changes for review. This example and offline tests alone grant no approval.

## Generate an approved starter

**Remember a preference per profile.** The generated Home page includes a working Show greeting toggle. Toggle it on, create a second profile, check that it starts off and switch back. Cancel Reset, reload, then verify the original preference. The default needs no service choice or handwritten profile code.

Use Git, Python 3.9+, LuaJIT, a fresh working folder and [CheckThat 1.5.0](https://github.com/NullStatBonus/wow-checkthat/tree/806f51ec482719320e281de100aca0445d0fbcfd) with its Python environment and both UI sources prepared. See [the pinned CI setup](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/.github/workflows/verify.yml) for exact sources, Ace modules, licenses and `CT_UI_SOURCE_ERA` / `CT_UI_SOURCE_FOREVER`. The commands use a POSIX shell. Set absolute paths, including the executable in `CT`. Access to the private LTT source is required. No development tools ship to players.

Use an isolated checkout of the approved 1.0.17 build or its verified successor. Pin the full reviewed commit. The starter defaults to native startup and fetches only checksum-pinned archives. Set `LTT` and `CT` to absolute paths. Start in a blank workspace. Stop if a command fails.

```sh
LTT=/absolute/path/to/reviewed/wow-libthatthat
CT=/absolute/path/to/ct
PIN=7972b4f810c4d2cb2d15b9388f729ea57778a6a2
test "$(git -C "$LTT" rev-parse HEAD)" = "$PIN" || exit 1
OUT="$PWD/TrailKitProject"
python3 "$LTT/tools/starter.py" TrailKit "$OUT" --revision "$PIN"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/TrailKit.zip"
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
```

Expect a single installable `TrailKit/` folder, `TrailKit_Vanilla.toc` and `TrailKit_Camelot.toc`, a ZIP and separate tests. CheckThat should pass the generated tests **on both clients** using simulated frames. The starter has a visible settings window already. To add another approved task, copy its [recipe](player-tasks.md) into `TrailKit/Main.lua`. Bind it to the approved host action. Add strings to `Locales.lua` and checks under `tests/`. Re-run CheckThat, package into a **new** ZIP and verify the final bytes.

```sh
"$CT" test "$OUT/TrailKit" --tests "$OUT/tests" --client both --strict --ui-source
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --package "$OUT/review.zip"
python3 "$LTT/tools/inventory.py" "$OUT/TrailKit" --verify "$OUT/review.zip"
```

**Existing addon?** Skip generation. Follow [embedding and inventory](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/TOOLING.md) and the [load order](https://github.com/NullStatBonus/wow-libthatthat/blob/7972b4f810c4d2cb2d15b9388f729ea57778a6a2/docs/INTEGRATION.md). Stage `python3 "$LTT/tools/embed.py" new-stage --revision "$PIN"`. For an existing Ace host add `--ace` with the path to its audited libraries. Preserve the host's single LibStub, Ace3 modules, licenses, localized strings, both manifests, version pins, diagnostics, profile handlers and data. Verify the actual packaged addon. Try it alone and with older and newer providers in both load orders.

## Temporary tracker

**Show linen on login without saving anything.** With the same tools and reviewed checkout, use a fresh output directory. This is an independent addon. Use the same `LTT`, `PIN` and `CT` values as above.

```sh
TRACK="$PWD/ClothKitProject"
python3 "$LTT/tools/starter.py" ClothKit "$TRACK" --revision "$PIN" --tracker
python3 "$LTT/tools/inventory.py" "$TRACK/ClothKit" --verify "$TRACK/ClothKit.zip"
"$CT" test "$TRACK/ClothKit" --tests "$TRACK/tests" --client both --strict --ui-source
```

Expect a visible Linen cloth row, no stored settings and no idle keyboard capture. Disable and re-enable it. The same row must return. Adapt `items` and `select` in the generated `Main.lua` for real supplies. The [supplies example](player-tasks.md#supplies) adds counts and inspection to an existing screen.

For other loaders or a migration, use the [existing addon notes](player-tasks.md#existing-addons-on-17).

## Native checks

Only after deployment authorization, extract the verified ZIP into a test client's `Interface/AddOns`. Restart and type `/trailkit`. Expect Home with Show greeting. Toggle it, switch Profiles, switch back and reload. The preference must persist. Compare About with `/trailkit diagnostics`. Verify real keyboard focus in chat, Escape, scrolling and clipboard use on **both** clients. These checks are separate from CheckThat simulation.

## Troubleshooting

- **No command** — check the ZIP root, client manifest, load order, errors, case and duplicate LibStub embeds.
- **Missing, older or method name** — compare diagnostics to the shipped hash. Test alone, then reverse load order. An active minor alone cannot identify a build.
- **Blank settings or double writes** — check page renderers and callback ownership. For legacy Ace pages also check registration and paths. Keep one writer. Avoid setters during layout.
- **Nothing visible** — anchor to a shown parent, check dimensions and handle returned reasons. Render again after clearing a progress view.
- **Checkout or package mismatch** — use a clean source at the full commit, a new output path and both license files. Rebuild and verify the final ZIP.
- **Tooltip setup fails in simulation** — prepare both matching UI sources, export absolute paths and use the pinned CheckThat runner. Report incomplete tests honestly.
