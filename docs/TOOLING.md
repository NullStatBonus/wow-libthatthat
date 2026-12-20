# Build, verify and troubleshoot

Starting a new addon? [Build TrailKit from an empty directory](../skills/ltt-addon-quickstart/references/first-addon.md) for a complete settings window, dual manifests, Ace3 and offline tests. Looking for your next widget? Browse the [player task recipes](../skills/ltt-addon-quickstart/references/player-tasks.md). Integrating an existing project? [Stage the library first](INTEGRATION.md#package-a-copy).

## Existing hosts

Run these three commands before handing a ZIP to players. They inspect your staged addon's load order and hashes, package a clean player archive and confirm the ZIP matches your stage byte for byte. Set `LTT` to your reviewed checkout, `ADDON` to the folder containing both `.toc` manifests and `ZIP` to a destination outside `ADDON`.

```sh
LTT=/absolute/path/to/ltt-source
ADDON=/absolute/path/to/stage/TrailKit
ZIP="$PWD/TrailKit-review.zip"
python3 "$LTT/tools/inventory.py" "$ADDON"
python3 "$LTT/tools/inventory.py" "$ADDON" --package "$ZIP"
python3 "$LTT/tools/inventory.py" "$ADDON" --verify "$ZIP"
```

1. **Inventory check.** Follows direct TOC lines and nested XML on both clients to verify declared libraries, load order and hashes. LTT 1.0.16 reports minor `16` and runtime SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.
2. **Clean packaging.** Writes one top-level addon folder inside the ZIP. Keep `tests/`, `tools/`, `.agents/` and browser mockups outside `ADDON` so they never ship to players.
3. **Archive verification.** Compares the ZIP against `ADDON` for paths, filename case and exact bytes. Re-run `--verify` **after** any downstream packager. To check an archive you already built, skip `--package` and point `ZIP` at that file.

For an addon with CheckThat tests, run `"$CT" test "$ADDON" --tests /absolute/path/to/tests --client both --strict --ui-source` ([set up CheckThat](../skills/ltt-addon-quickstart/references/first-addon.md#test-both-clients) if needed). Always test your addon **alone** on both native clients to verify upgrades, `/reload`, focus, Escape and saved preferences before testing alongside other addons. [Release CI and optional manual checks](VERIFICATION.md#release-candidate-checks) are tracked separately.

## Troubleshooting

| Symptom | What to check and fix |
| --- | --- |
| The builder rejects the pin | Run `git -C "$LTT" rev-parse HEAD`. Pass that exact full commit, keep runtime bytes unmodified and choose an output directory that does not exist yet. |
| `ns.LTTProvider` is nil | Check both `.toc` manifests and ensure `Libs/LibThatThat-1.0/Versions.lua` loads in your addon's namespace before your first caller. |
| Provider returns `missing`, `older` or a method name | Verify `LibStub.lua` loads first, check the minimum minor, and check every required method name. Compare the active provider against `ns.LibThatThatPins` with only your addon enabled. |
| Inventory reports stale metadata | Re-run `embed.py` pointing `--ace` only at modules your manifests actually load. Check nested XML order, licenses, filename case and duplicate entries, then regenerate `Versions.lua`. |
| A control never appears | Anchor it to a visible parent with nonzero width and height, and print any `nil, reason` return. After `meter.Clear()`, call `Render` again before `Update`. |
| Profiles displays an unavailable notice | Verify you pass [the minor 16 `NewProfilesPage` descriptor](PROFILES.md#mount-once) directly, and check your host lock or `read()` return. Registered Ace groups cannot render Profiles. |
| Profiles opens two confirmations | Delete any Ace confirmation wrapper or custom dialog around profile actions. Keep validation in `apply` and call raw AceDB or host methods once after LTT approval. |
| `NewCopyWindow` returns `"options"` | Store `local gui = LibStub("AceGUI-3.0", true)` in a local variable before calling `lib.NewCopyWindow(gui)` so the minor is not passed as options. |
| It works only when another addon is enabled | Test your ZIP alone first, then compare packaged SHA-256 and observed minor in both load orders. When two addons ship the same minor, the first one loaded wins. |

## Quickstart verification

When maintaining the author guides, use the [release test setup](../.github/workflows/verify.yml) and the [installed skill](AGENT-GUIDE.md#install-the-skill). With `CT`, `ACE_LIBS`, both UI sources and Playwright configured, run these checks from LTT's root.

```sh
make verify
CT="$CT" python3 -B tests/quickstart/check.py "$ACE_LIBS"
node tests/quickstart/browser.cjs
```

`make verify` checks the documentation pin, links and library contracts. `check.py` generates TrailKit, runs all guide snippets on both simulated clients and exercises the no-Ace3 progress walkthrough in a separate host. `browser.cjs` tests all five interactive tasks across seven widths using fictional TrailKit data. Complete native client runs and unaided human walkthroughs are recorded separately.

### Refresh on release

1. Verify the tag, full Git revision, runtime SHA-256 hash, feature floors and dependency pins, then update the author walkthroughs and installed skill together.
2. Re-run the three verification commands above, open the guides and compare each mockup image against the live example. Recapture changed visuals with fictional data only.
3. Validate the skill, install a fresh copy and run the [audit exercise](AGENT-GUIDE.md#audit-an-existing-addon). With Codex skill-creator and PyYAML installed, run `python3 "$CODEX_HOME/skills/.system/skill-creator/scripts/quick_validate.py" skills/ltt-addon-quickstart`.
4. Record exactly what you tested, keeping the versioned reference and [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) separate from host rollouts.

<details>
<summary>Historical setup times and previous trials</summary>

### Clean checkout measurement

```text
$ make test-starter CT=../wow-checkthat/tools/ct ACE_LIBS=../wow-keepthat/KeepThat/Libs
FirstThat generated, verified and tested in 3.3s, 162746 bytes
SecondThat generated, verified and tested in 3.2s, 162855 bytes
test: 2 passed, 0 failed
```

Local run at a179b51 with dependencies available. Each independent run passed four checks across Era and Forever, followed by one coexistence check per client. Timing covers generation, package verification and offline testing. Measure human setup time separately through the first custom feature. Runtime Lua grew from 168,700 to 179,156 bytes (+6.2%). Consumer code reduction and in-game refresh timings remain adoption measurements.

The [task guide](../skills/ltt-addon-quickstart/references/player-tasks.md) is the source for both paths. Distribute the whole `skills/ltt-addon-quickstart/` directory. Only the generated addon folder belongs in a player ZIP.

### Candidate run

Tested at [9e3978dd](https://github.com/NullStatBonus/wow-libthatthat/commit/9e3978dd36114f9219e91eaf58131620127b7ffc) with the CI Ace3 and CheckThat 1.5.0 inputs already available. The first passing full run took 3.0 seconds through generation, ZIP verification and four starter checks. It finished in 7.1 seconds including all five examples, both simulated clients and repackaging. A repeat with a clean skill installation took 10.1 seconds for the starter and 24.6 seconds overall. Starter ZIP 187,830 bytes. Expanded test ZIP 188,486 bytes. Native rendering and human setup time are unmeasured.

A fresh agent given only the installed skill, five prompts and the [LegacyStock fixture](../tests/quickstart/LegacyStock) reached its first recommendation in 4.6 seconds. Its answers agreed with all five guide choices. It kept a frozen export separate from live history, preserved AceDB ownership and distinguished a real multi-step scan from a single synchronous count. It found the duplicate buttons and private row access, retained the native count and threshold, and chose the existing text label for the partial provider. File hashes before and after the advice run matched.

Two pitfalls surfaced. Old provider helpers may check only one method, and a partial provider may have no status widget. Check each method or keep the native fallback. The first copy example also exposed a Lua multiple-return trap. Assign AceGUI to a local before calling the copy constructor.

### Independent human walkthrough pending

Start in an empty workspace with the five [issue prompts](https://github.com/NullStatBonus/wow-libthatthat/issues/81), the README and prerequisites. Use no agent. Record time to first decision and to the first passing starter run, excluding dependency downloads. For each prompt record the chosen API, owner, fallback and observable result. Audit LegacyStock, then compare with the task guide and the agent findings. Record any disagreements and confusing steps. Run the approved example on both native clients separately. No recommendation requires changing the workspace.

</details>
