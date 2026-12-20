# Build, verify and troubleshoot

Creating a new addon? [Build TrailKit from an empty directory](../skills/ltt-addon-quickstart/references/first-addon.md). It includes a working settings page, both manifests, Ace3 and tests. To choose your next interaction, see the [player task recipes](../skills/ltt-addon-quickstart/references/player-tasks.md). For an existing project [stage the library first](INTEGRATION.md#package-a-copy).

## Existing hosts

Verify the exact folder you plan to ship. Set `LTT` to the reviewed checkout and `ADDON` to the folder containing the two manifests. Use a fresh destination outside that folder.

```sh
LTT=/absolute/path/to/ltt-source
ADDON=/absolute/path/to/stage/TrailKit
ZIP="$PWD/TrailKit-review.zip"
python3 "$LTT/tools/inventory.py" "$ADDON"
python3 "$LTT/tools/inventory.py" "$ADDON" --package "$ZIP"
python3 "$LTT/tools/inventory.py" "$ADDON" --verify "$ZIP"
```

1. The inventory follows direct and XML entries on both clients. Check the declared libraries, order and hashes. LTT 1.0.16 reports minor `16` and runtime SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.
2. The package contains one top-level addon folder. Keep adjacent `tests/`, `tools/`, `.agents/` and mockups outside that folder.
3. Verification compares the ZIP with the stage, including paths, case and bytes. Repeat it **after** any downstream packaging step. For an existing ZIP, skip the package command and point `ZIP` at the existing file.

For a trusted addon with its own CheckThat tests, run `"$CT" test "$ADDON" --tests /absolute/path/to/tests --client both --strict --ui-source`. [Prepare the toolkit](../skills/ltt-addon-quickstart/references/first-addon.md#test-both-clients) if necessary. Test the addon alone on both native clients. Verify upgrade, reload, focus, Escape and retained preferences. Run cross-addon checks separately when relevant. [Release CI and optional manual checks](VERIFICATION.md#release-candidate-checks) are independent.

## Troubleshooting

| Symptom | What to inspect |
| --- | --- |
| The builder rejects the pin | Run `git -C "$LTT" rev-parse HEAD`. Use the chosen full commit, unchanged runtime bytes and an output folder that does not exist. |
| `ns.LTTProvider` is nil | In both manifests check that `Versions.lua` runs in your addon's namespace before the first caller. |
| Provider returns `missing`, `older` or a method name | Check LibStub first, then minimum minor, then every method. Compare the active provider with `ns.LibThatThatPins`. A second addon can hide a packaging error. |
| Inventory reports stale metadata | Rebuild using only the loaded modules. Check nested XML order, licenses, case and duplicate declarations. Regenerate `Versions.lua`. |
| A control never appears | Anchor it to a visible parent with usable dimensions. Check return reasons. A cleared progress meter needs `Render` before `Update`. |
| Profiles says unavailable | Check [the minor 16 descriptor](PROFILES.md#mount-once), host lock and `read` result. Registered Ace groups cannot supply this page. |
| Profiles opens two confirmations | Remove the host or Ace confirmation wrapper. Keep validation and call the raw operation once after LTT approval. |
| Copy returns `options` | Store `LibStub("AceGUI-3.0", true)` in one local before calling `NewCopyWindow(gui)`. |
| It only works alongside another addon | Verify your ZIP alone first. Compare the packaged hash and observed minor in both load orders. Equal minors keep the first copy. |

## Quickstart verification

When maintaining the author guides, use the [release test setup](../.github/workflows/verify.yml) and the [installed skill](AGENT-GUIDE.md#install-the-skill). With `CT`, `ACE_LIBS`, both UI sources and Playwright configured, run from LTT's root.

```sh
make verify
CT="$CT" python3 -B tests/quickstart/check.py "$ACE_LIBS"
node tests/quickstart/browser.cjs
```

The first command checks the documentation pin, links and library contracts. The Python check runs TrailKit and the guide snippets on both simulated clients, then the first-widget walkthrough in a separate addon without Ace3. The browser test covers five tasks at seven widths. All sample data is fictional. A complete native or unaided human walkthrough is separate evidence.

### Refresh on release

1. Check the tag, full revision, runtime hash, feature floors and dependency pins. Update the author walkthroughs and the installed skill together.
2. Repeat the commands above. Open the guide and check each picture against the example. When visible behavior changes, recapture that state without player data.
3. Validate the skill, install a fresh copy and run the [audit exercise](AGENT-GUIDE.md#audit-an-existing-addon). With Codex skill-creator installed and PyYAML available, use `python3 "$CODEX_HOME/skills/.system/skill-creator/scripts/quick_validate.py" skills/ltt-addon-quickstart`.
4. Record what you actually tested. Keep the versioned reference and [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) separate from host rollout.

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
