# Build, verify and troubleshoot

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

Run these three commands before handing a ZIP to players. They inspect your staged addon's load order and hashes, package a clean player archive and confirm the ZIP matches your stage byte for byte. Set `LTT` to your reviewed checkout, `ADDON` to the folder containing both `.toc` manifests and `ZIP` to a destination outside `ADDON`.

```sh
LTT=/absolute/path/to/ltt-source
ADDON=/absolute/path/to/stage/TrailKit
ZIP="$PWD/TrailKit-review.zip"
python3 "$LTT/tools/inventory.py" "$ADDON"
python3 "$LTT/tools/inventory.py" "$ADDON" --package "$ZIP"
python3 "$LTT/tools/inventory.py" "$ADDON" --verify "$ZIP"
```

1. **Inventory check.** Follows direct TOC lines and nested XML on both clients to verify declared libraries, load order and hashes. LTT 1.0.20 reports minor `20` and runtime SHA-256 `7363634936363227896186e21ef75b9200c0dec35592a9af5addcd3b1e03effc`.
2. **Clean packaging.** Writes one top-level addon folder inside the ZIP. Keep `tests/`, `tools/`, `.agents/` and browser mockups outside `ADDON` so they never ship to players.
3. **Archive verification.** Compares the ZIP against `ADDON` for paths, filename case and exact bytes. Re-run `--verify` **after** any downstream packager. To check an archive you already built, skip `--package` and point `ZIP` at that file.

For an addon with CheckThat tests, run `"$CT" test "$ADDON" --tests /absolute/path/to/tests --client both --strict --ui-source` ([set up CheckThat](../skills/ltt-addon-quickstart/references/first-addon.md#generate-an-approved-starter) if needed). Always test your addon **alone** on both native clients to verify upgrades, `/reload`, focus, Escape and saved preferences before testing alongside other addons. [Release CI and optional manual checks](VERIFICATION.md#release-candidate-checks) are tracked separately.

## Catch mistyped options

LTT ignores unknown options in game and never rejects them. To catch typos during development, each generated starter project includes:

- `tests/ltt_options.lua` — a development-only checker that reports unknown options, for example `NewWindow: unknown option "heigth", did you mean "height"?`
- `tests/test_options.lua` (or `tests/test_tracker_options.lua` with `--tracker`) — a starter test that watches LTT while opening each screen
- `LibThatThat.types.lua` — Lua Language Server editor annotations read from the project root

The checker also covers form rows, pages, tabs, and footer actions. It does not check fields inside other tables, such as `choices`.

Keep `ltt_options.lua`, the option tests, and `LibThatThat.types.lua` outside the addon folder so they never enter the player ZIP.

In an existing project, copy `samples/starter/ltt_options.lua` into your `tests/` folder. Call `watch` before opening each screen, then assert the returned list is empty. Only options passed after `watch()` runs are checked. Pass a second table to allow your own extra fields:

```lua
local watch = require("ltt_options").watch
local unknown = watch(LibStub("LibThatThat-1.0"), {myField = true})
-- Open each screen here so its LTT calls run after watch().
assert(#unknown == 0, table.concat(unknown, "\n"))
```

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
4. Record exactly what you tested, keeping [the reference docs](index.md) and [adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1) separate from host rollouts.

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

### 1.0.17

The two timed exercises cover a greeting and a linen tracker. An independent agent used the skill. Automation replayed the human instructions. Both produced working packages on Era and Forever simulations with cached dependencies and no generated source edits. Human setup time and in-game checks remain unverified.

### Historical 1.0.15 run

Tested at [9e3978dd](https://github.com/NullStatBonus/wow-libthatthat/commit/9e3978dd36114f9219e91eaf58131620127b7ffc) with the CI Ace3 and CheckThat 1.5.0 inputs already available. The first passing full run took 3.0 seconds through generation, ZIP verification and four starter checks. It finished in 7.1 seconds including all five examples, both simulated clients and repackaging. A repeat with a clean skill installation took 10.1 seconds for the starter and 24.6 seconds overall. Starter ZIP 187,830 bytes. Expanded test ZIP 188,486 bytes. Native rendering and human setup time are unmeasured.

A fresh agent given only the installed skill, five prompts and the [LegacyStock fixture](../tests/quickstart/LegacyStock) reached its first recommendation in 4.6 seconds. Its answers agreed with all five guide choices. It kept a frozen export separate from live history, preserved AceDB ownership and distinguished a real multi-step scan from a single synchronous count. It found the duplicate buttons and private row access, retained the native count and threshold, and chose the existing text label for the partial provider. File hashes before and after the advice run matched.

Two pitfalls surfaced. Old provider helpers may check only one method, and a partial provider may have no status widget. Check each method or keep the native fallback. The first copy example also exposed a Lua multiple-return trap. Assign AceGUI to a local before calling the copy constructor.

### Independent human walkthrough pending

Start in an empty workspace with the five [issue prompts](https://github.com/NullStatBonus/wow-libthatthat/issues/81), [the README](../README.md) and prerequisites. Use no agent. Record time to first decision and to the first passing starter run, excluding dependency downloads. For each prompt record the chosen API, owner, fallback and observable result. Audit LegacyStock, then compare with the task guide and the agent findings. Record any disagreements and confusing steps. Run the approved example on both native clients separately. No recommendation requires changing the workspace.

</details>
