# Start and verify an addon

[What do you want the player to do?](../skills/ltt-addon-quickstart/references/player-tasks.md) starts with a task, shows the interaction and gives copyable Lua. Follow [the walkthrough](../skills/ltt-addon-quickstart/references/first-addon.md) with or without the optional agent skill.

For a new addon, [audit the planned player tasks](ADOPTION.md#start-with-an-audit) before generating the starter. For an existing addon, begin with its actual source and package.

## Remember a preference per profile

Use a reviewed LTT checkout, Python 3.9+, Git and the [pinned CheckThat setup](../.github/workflows/verify.yml). Set `CT` to the toolkit executable. The generator downloads and checks the pinned dependencies on first use. Players install one addon folder.

```sh
python3 tools/starter.py FirstThat build/FirstThatProject
cd build/FirstThatProject
python3 ../../tools/inventory.py FirstThat --verify FirstThat.zip
"$CT" test FirstThat --tests tests --client both --strict --ui-source
```

Choose an unused output path. Open `/firstthat` and enable the greeting. Switch to a different profile with `/firstthat settings profiles`, switch back and reload. Confirm that the value follows the profile. Compare `/firstthat diagnostics` with About. The host owns FirstThatDB. Only ship the verified FirstThat folder from the ZIP.

## Show a temporary supply tracker

From the LTT checkout in a fresh shell, keep the same `CT` and UI source paths. No storage or framework selection is required.

```sh
python3 tools/starter.py ClothKit build/ClothKitProject --tracker
cd build/ClothKitProject
python3 ../../tools/inventory.py ClothKit --verify ClothKit.zip
"$CT" test ClothKit --tests tests --client both --strict --ui-source
```

Linen cloth appears on login. Click it to print the name. Disable and re-enable the addon. The row should return and the keyboard should remain available to chat. For real data, change the list and selection callback in `ClothKit/Main.lua`. Keep localization in `Locales.lua`. [See how to add quantities and a detail action](../skills/ltt-addon-quickstart/references/player-tasks.md#supplies).

## Startup and migration reference

### What gets installed

| Author option | Startup | Additional modules | Storage |
| --- | --- | --- | --- |
| None | Native addon load and login | None | AceDB |
| `--preset ace3` | AceAddon | AceEvent with `--events` | AceDB |
| `--preset foundry` | Foundry 1.0.118 | Events and Lifecycle | AceDB |
| `--tracker` | Temporary native tracker | None | None |

All builds embed LibStub and LTT. Managed builds add CallbackHandler and AceDB and share the same Home, Profiles and About code. No AceGUI, AceConfig, AceDBOptions or Foundry.DB is needed. `--events` adds a practice merchant-close cancellation. It cannot buy anything. Choose startup at build time. Keep an existing addon's startup and database owner when integrating.

Edit `Main.lua` and `Locales.lua` to change the feature. Add tests outside the addon. Keep the generated loader and dependency scripts intact. `starter.json` records the setup, reason, writer and module pins. Replay the original setup in a fresh directory with `--project path/to/starter.json`. Use `--cache path` or `LTT_CACHE` to choose the package cache and `--offline` to prohibit downloads. `--ace path` accepts a local source at the exact pinned commit. `--foundry path` accepts the packaged release ZIP.

### Verify an author build

`tools/inventory.py FirstThat --startup` reports expanded scripts for Vanilla and Camelot, including nested XML. Check packaging from the reviewed LTT checkout with the embedded commit available locally. Verification refuses changed dependencies, a mismatched loader or a missing source revision. To replace a loader with your own startup, follow the existing-host workflow. Never apply the starter generator over a working addon.

From the LTT root with the [CI dependencies](../.github/workflows/verify.yml) and cached archives, run `make check-startup test-starter test-foundation`. The policy tests the actual starter manifests. The client simulations exercise independent installs, mixed versions and swaps on disposable data. Real consumer checkouts stay manual.

## Existing hosts

Run these commands from the LTT checkout with a trusted, staged addon. Include both client manifests, embedded dependencies, license files and version metadata. Use the actual folder name.

```sh
python3 tools/inventory.py build/FirstThatProject/FirstThat
python3 tools/inventory.py build/FirstThatProject/FirstThat --package build/FirstThat.zip
python3 tools/inventory.py build/FirstThatProject/FirstThat --verify build/FirstThat.zip
```

Check manifest order and nested XML before packaging. Verify the final distribution ZIP against the stage to catch case changes, duplicate entries, missing or extra files and byte changes. Repeat after any packaging step. Compare declared libraries against real registrations with `make test-inventories CT=../wow-checkthat/tools/ct` using the five pinned sibling repositories.

## Clean checkout measurement

```text
$ make test-starter CT=../wow-checkthat/tools/ct ACE_LIBS=../wow-keepthat/KeepThat/Libs
FirstThat generated, verified and tested in 3.3s, 162746 bytes
SecondThat generated, verified and tested in 3.2s, 162855 bytes
test: 2 passed, 0 failed
```

Local run at a179b51 with dependencies available. Each independent run passed four checks across Era and Forever, followed by one coexistence check per client. Timing covers generation, package verification and offline testing. Measure human setup time separately through the first custom feature. Runtime Lua grew from 168,700 to 179,156 bytes (+6.2%). Consumer code reduction and in-game refresh timings remain adoption measurements.

## Quickstart verification

The [task guide](../skills/ltt-addon-quickstart/references/player-tasks.md) is the source for both paths. Distribute the whole `skills/ltt-addon-quickstart/` directory. Only the generated addon folder belongs in a player ZIP.

### 1.0.17 candidate

The [two timed exercises](../tasks/ux-foundation/measurements.md#getting-started) cover a greeting and a linen tracker. An independent agent used the skill. Automation replayed the human instructions. Both produced working packages on Era and Forever simulations with cached dependencies and no generated source edits. Human setup time and [in-game checks](../tasks/ux-foundation/qualification.md) remain unverified.

### Historical 1.0.15 run

Tested at [9e3978dd](https://github.com/NullStatBonus/wow-libthatthat/commit/9e3978dd36114f9219e91eaf58131620127b7ffc) with the CI Ace3 and CheckThat 1.5.0 inputs already available. The first passing full run took 3.0 seconds through generation, ZIP verification and four starter checks. It finished in 7.1 seconds including all five examples, both simulated clients and repackaging. A repeat with a clean skill installation took 10.1 seconds for the starter and 24.6 seconds overall. Starter ZIP 187,830 bytes. Expanded test ZIP 188,486 bytes. Native rendering and human setup time are unmeasured.

A fresh agent given only the installed skill, five prompts and the [LegacyStock fixture](../tests/quickstart/LegacyStock) reached its first recommendation in 4.6 seconds. Its answers agreed with all five guide choices. It kept a frozen export separate from live history, preserved AceDB ownership and distinguished a real multi-step scan from a single synchronous count. It found the duplicate buttons and private row access, retained the native count and threshold, and chose the existing text label for the partial provider. File hashes before and after the advice run matched.

Two pitfalls surfaced. Old provider helpers may check only one method, and a partial provider may have no status widget. Check each method or keep the native fallback. The first copy example also exposed a Lua multiple-return trap. Assign AceGUI to a local before calling the copy constructor.

### Independent human walkthrough pending

Start in an empty workspace with the five [issue prompts](https://github.com/NullStatBonus/wow-libthatthat/issues/81), the README and prerequisites. Use no agent. Record time to first decision and to the first passing starter run, excluding dependency downloads. For each prompt record the chosen API, owner, fallback and observable result. Audit LegacyStock, then compare with the task guide and the agent findings. Record any disagreements and confusing steps. Run the approved example on both native clients separately. No recommendation requires changing the workspace.

### Refresh on release

1. Inspect the target source, released pin, SHA-256, gallery, UX contract and open gaps. Change the guide's target, pinned links, feature floors and fallbacks together. Keep the install and review references portable. Update the interactive example only when its behavior changes.
2. Run `make verify`. With the [CI environment](../.github/workflows/verify.yml) prepared, run `CT="$CT" python3 -B tests/quickstart/check.py "$ACE_LIBS"` and `node tests/quickstart/browser.cjs` with Playwright Core on `NODE_PATH`. The former uses the checkout under test and extracts the guide's Lua into a disposable project. The latter checks the standalone HTML offline.
3. Run `python3 "$CODEX_HOME/skills/.system/skill-creator/scripts/quick_validate.py" skills/ltt-addon-quickstart` with PyYAML available. Install a clean copy using [the instructions](../skills/ltt-addon-quickstart/references/first-addon.md#optional-agent-setup), repeat the five prompts and compare before/after file hashes. Record timing, discrepancies and any missing native evidence.
