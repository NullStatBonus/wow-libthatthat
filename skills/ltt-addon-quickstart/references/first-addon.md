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

Copy the **entire** skill folder from your local LTT checkout into your consumer repository, outside the addon folder you package for players. Keep the latest documentation aligned with the runtime pin above.

```sh
SOURCE=/absolute/path/to/wow-libthatthat/skills/ltt-addon-quickstart
DEST=.agents/skills/ltt-addon-quickstart
mkdir -p .agents/skills
test ! -e "$DEST" && test ! -L "$DEST" && cp -R "$SOURCE" "$DEST"
```

If `.agents/skills/ltt-addon-quickstart` already exists, inspect it before replacing anything. Start a fresh session and try `$ltt-addon-quickstart Audit my addon and suggest a widget for low supplies. Advice only.` Expect a concrete public API, cited evidence, a safe fallback and an observable check with zero file edits.
