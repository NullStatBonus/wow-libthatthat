# Start and verify an addon

For a new addon, [audit the planned player tasks](ADOPTION.md#start-with-an-audit) before generating the starter. For an existing addon, begin with its actual source and package.

Run from a clean LTT checkout with Python 3, Git, CheckThat and an audited Ace3 Libs folder. The examples use sibling clones. Pin the Ace3 source as in [CI](../.github/workflows/verify.yml). The starter copies the required modules and license locally. Players need only the generated addon.

```sh
pin=$(git rev-parse HEAD)
ace=../wow-keepthat/KeepThat/Libs
python3 tools/starter.py FirstThat build/FirstThatProject --ace "$ace" --revision "$pin"
cd build/FirstThatProject
../../../wow-checkthat/tools/ct test FirstThat --tests tests --client both
python3 ../../tools/inventory.py FirstThat --verify FirstThat.zip
```

Choose a fresh project path. Extract FirstThat.zip to Interface/AddOns. Open /firstthat, change the greeting, switch profiles and reload. Check /firstthat diagnostics against About. Customize Main.lua and the locale table and retain the generated tests outside the shipping folder. The host owns FirstThatDB and all actions.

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
