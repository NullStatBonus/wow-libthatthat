# LibThatThat-1.0 · minor 2 · local release candidate

Three helpers in [one Lua file](LibThatThat-1.0.lua). No standalone TOC, events, SavedVariables, frame discovery, downloads or mandatory Ace dependency. Only the copy window uses the host’s existing AceGUI. Each host owns frames, settings, strings, policy, animation, persistence and game actions.

Run `make test` from this directory with LuaJIT (Lua 5.1), Python 3.9+, make, OpenSpec, CheckThat 1.4.0 (ct) and Conftest 0.71.1 (Rego v1) on PATH. Tests use local files and temporary packages. No sibling checkout or game client required. `make samples` writes two inspectable sample trees to a new `build/` and refuses to overwrite it. Use `python3 tests/packages.py another-directory` for a fresh copy.

## Test gates

`make test` runs all four gates. Missing tools and incomplete test matrices fail the run. CheckThat and Conftest are offline development dependencies only.

| Target | Evidence |
|---|---|
| `make test-standard` | LuaJIT contracts, genuine minor 1 upgrade, compatible synthetic revisions and pinned sample installs |
| `make test-ct` | CheckThat level 9 fake clients on fresh direct and XML installs, strict and HIGH confidence. Override the toolkit with `make test-ct CT=/path/to/ct`. |
| `make check-policy` | Conftest unit tests, independent runtime traces and five temporary source mutations |
| `make check-specs` | Strict OpenSpec validation |

[CheckThat cases](tests/ct/test_embeds.lua) cover missing runtime CheckThat, reload, hidden surfaces, late text, stale clicks, combat, text edits and release. The copy test uses a small widget adapter over a fake-client EditBox. CheckThat dispatches key-down and key-up only, so the test invokes the installed Escape script directly. The optional [real AceGUI check](RETROFIT.md#verification) exercises widget pooling separately. No in-game plan, player logs or CheckThat addon install are needed.

[Holdout observations](tests/holdout/observe.lua) run in a fresh process without importing the standard fixtures or reading their results. [Rego](policy/embed.rego) owns the expected traces for revision, duplicate registration, rendering, invalid inputs, transactions, copy selection, cleanup and side effects. The gate rejects missing or extra fields and malformed values. It verifies each intentional regression fails its designated rule using a temporary copy. Review trace changes with the contract. Never regenerate the expected policy from a candidate run. The holdout is separate and visible in this repository.

## Embed contract

Copy the pinned files below into **each** host. In both Host_Vanilla.toc (11509) and Host_Camelot.toc (16001), use this order directly, or list embeds.xml then Host.lua and place the two libraries in XML Script elements in the same order. See [package builder](tests/packages.py) and [host examples](samples/).

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Host.lua
```

[SHA256SUMS](SHA256SUMS) pins the exact source bytes. LibStub minor 2 comes unchanged from SellThat 0.23.0, base 6cde7cd, SellThat/Libs/LibStub/LibStub.lua. Its [source header](vendor/LibStub.lua) declares public domain and retains author credits. All five reviewed copies matched. LibThatThat-1.0 minor 2 is original project source in this directory, unpatched, identified by digest pending a release revision. No redistribution license supplied for original code. Keep local until the owner specifies terms. Record source revision, license, digest and patch history with every pin. Verify terms before copying third-party code. Never silently patch a shipped minor.

Increase integer minor for every compatible change. Preserve signatures, return conventions and existing controllers. Breaking changes require a different major. Validate dependencies before NewLibrary because registration has no rollback. Equal or older copies return immediately. Retain the library table and look up functions at call time. Newer copies replace functions in place. Old controllers finish using their original closures.

Check capabilities before binding, as in [Vendor](samples/Vendor.lua#L1) and [Warning](samples/Warning.lua#L1). Missing or insufficient copies leave sample hooks unset. A real host should retain its existing local path or disable the affected feature and report through its own UI. Never depend on another addon loading first. Verify the package independently even when runtime lookup succeeds.

## Copy windows

Minor 2 adds [NewCopyWindow](LibThatThat-1.0.lua#L133). See the [retrofit guide](RETROFIT.md) for the host adapter, version checks, fallback, staged rollout and in-game tests. Surface and movement APIs are unchanged.

## Surface

```lua
local ok, reason = lib.ApplySurface({
    fill = frame.fill, edge = frame.border,
    text = frame.label, icon = frame.icon,
}, cfg.backgroundPercent / 100, cfg.textPercent / 100, cfg.iconPercent / 100)
if not ok then report(reason) end
```

All three levels must be finite numbers in [0,1]. Resolve defaults, legacy units and percentages locally. Every role is optional. Pass a plain table keyed by fill, edge, accent, text and icon. Only named roles run, in that order. Direct decoration requires SetAlpha, Hide and Show. Zero hides it, positive sets alpha then shows it. Ink only receives SetAlpha. Supply dedicated layers only. Never pass a parent, an optional indicator or both a group and its children for the same alpha.

A role may instead be a function of (alpha, visibleDecoration). The second argument is false for ink. Handle backdrop restoration, texture tint, static accent factors, lists and semantic visibility locally. Return false or throw to signal failure. All direct methods are checked before dispatch. Errors inside renderers can leave partial changes. Repaint from authoritative settings on recovery and on attachment of new rows, even at unchanged levels. No caching or implicit retry.

## Move

[Vendor.bind](samples/Vendor.lua#L23) shows explicit restart. [Warning.bind](samples/Warning.lua#L18) keeps the same preview on repeated Begin. Each controller takes eight synchronous callbacks, called without a receiver.

```lua
local move, reason = lib.NewMove(callbacks)
if not move then return report(reason) end
local id, err = move.Begin()
if not id then return report(err) end
-- Bind these closures to this preview only.
local function done() return move.Done(id) end
local function cancel() return move.Cancel(id) end
```

Use pure owner() and locked() queries. Return a fresh opaque generation object on every profile transition, reset, copy or storage replacement, even A → B → A. Return the same object while stable. Missing ownership refuses entry. Only literal false unlocks. Include combat restrictions. The host signals Cancel on Escape, hide, lock, profile change or real warning. Switch authoritative state before restoration on profile change. Capture the original id in delayed handlers. Never resolve a late click against the latest id.

preview(id) builds disposable UI. stop() ends dragging. candidate() reads and validates the stopped anchor, point names, finite offsets, scale and clamping. Return a complete fresh placement or nil. The controller checks generation and lock again immediately before commit(point, generation). Validate before mutation and replace one saved slot atomically. Keep these checks synchronous. apply() restores current saved state. finish(success) discards preview references and handlers even after partial setup. Make cleanup safe after any failure.

Begin returns the session, Done and Cancel return true on success. Failures return nil and a reason. Stale or nested transitions have no effect. Action callbacks may return nothing on success, false on rejection or throw. Cleanup attempts each remaining step once and reports the first failure. finish receives true only for confirmation successful through apply. A failed confirmation may already have written. Read back storage, never retry automatically. No rollback guarantee after mutation.

See [fixture results and adoption gates](EVIDENCE.md).

## Visual review

Open [walkthrough.html](walkthrough.html) directly in a browser. Compare three options per element, add notes, then use **Review & copy**. **Fill unanswered** keeps your existing votes. Paste the summary into chat. The preview runs offline and never changes game settings.

## Selected preview

Open [preview.html](preview.html) directly. **45 selections** jumps to a chosen treatment. **Copy tweaks** gathers notes across the 31 scenes. The preview uses an offline snapshot. The illustrations, example progress and layout approximate the game. No game API calls, profile writes or connections to the source folders.

Choose any addon and press **Settings** to see a representative SellThat-style page. Strategy and notification styles use large explanatory buttons. Other controls stay compact. Pages without implemented examples appear as muted labels. **Diagnostics** in Don’t Do That, **Copy item ID** in KeepThat Materials and **Export results** in CheckThat Summary preview the three copy formats.

The real examples combine separate sources and dates. They do not describe one character or session.

- Closest Vendor uses a recorded sell trigger with 0 free slots, 87% durability and 2,541 bullets. Alternative names, coordinates and capabilities come from Data/Vendors.lua for Stormwind, map 1453. The checkmark identifies the preview default. No nearest-vendor computation runs here.
- KeepThat uses the exact UI/Toast.lua demo stack, material IDs 12360, 14047 and 12359. Counts of 1, 20 and 5 are demo quantities. Data/Catalog_Era.lua provides recipe inputs for 16660 and 18401. The tooltip examples do not claim current inventory.
- Don’t Do That uses UI/Demo.lua and Data/TrainerPrices.lua for spells 10059, 7322 and 130. The copy box reformats two recorded projections from the saved ledger. They are separate from the trainer scenario.
- SellThat uses the Auctionator posting archive for IDs 14409, 10940, 2589 and 2771. The [Stonecloth Cape item record](https://legacyofwarcraft.com/db/classic/item/14409.html) identifies 14409. Dates are UTC. Each observation is a posting, including repeat listings. Listed totals equal asking price times quantity. No completed sale, current opportunity or collected proceeds can be inferred.
- CheckThat uses the WoW Forever version of plans/keepthat.display.yaml, including both Do and all three Expect lines for kt.s3.1. The independent summary uses the saved 0.17 run with digest fd7df5ec. Its 22 final step records include 14 passed, 1 partial, 2 failed, 1 skipped, 3 deselected and 1 inapplicable. Attempts are excluded from totals.

Saved examples are limited to selected fields from the local shared-addon-resources/saved archive. No account names, character names, entire logs or SavedVariables files are included.
