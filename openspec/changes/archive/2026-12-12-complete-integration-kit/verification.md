# Minor 3 verification

The release unit is the embedded library. Run `make verify` to reproduce the offline checks without accessing other addon projects.

| Contract | Evidence |
|---|---|
| New and previous API compatibility | tests/loading.lua loads genuine minors 1 and 2, minor 3, a synthetic future minor and a separate major. Old sessions finish through upgrades. |
| Native UI behavior | tests/presentation.lua drives both packaged adapters with anonymous frame doubles. Covers no initial writes, rejected selection, profile refresh, navigation, button dispatch, wrapping, opacity, row reuse, empty snapshots, About and diagnostics. Height assertions use simulated font metrics. |
| Independent installation | tests/packages.py exercises Vanilla 11509 and Camelot 16001 with direct and XML hosts alone and in both orders. It rejects altered metadata, stale and missing Lua, case errors, unexpected files and invalid order. |
| Consumer packaging | tests/test_checkout.py uses a fresh Git clone and runs the CLI from outside the checkout, loads the verified bundle and tests pin rejection. tests/test_embed.py covers nested Ace metadata and rejected duplicate, unknown, modified or existing inputs. |
| Holdouts | Conftest checks nine independent observations. Six source mutations must fail, including the version provenance regression. An OPA batch accepted the reference and rejected 27 missing, null or numeric field variants. |

No consumer migration, external CheckThat run or live gameplay verification was performed in this change. The optional KeepThat diagnostics pilot also passed its isolated snapshot checks, including 37 export checks, 24 Python tests, the bundled AceGUI smoke test, packaging and reversal. It does not exercise the full addon redesign. Before each addon release, verify both native clients using the [release checklist](../../../../docs/INTEGRATION.md#release-checklist). The CI file defines additional automation. Local tests cannot establish GitHub Actions availability.
