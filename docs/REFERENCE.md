# Embedding, surfaces and movement

For a first implementation follow the [existing addon walkthrough](INTEGRATION.md). Use this page for version and callback details.

## Embed contract

Copy the pinned files below into **each** host. In both Host_Vanilla.toc (11509) and Host_Camelot.toc (16001), use this order directly, or list embeds.xml then Host.lua and place the three scripts in XML Script elements in the same order. See [package builder](../tests/packages.py) and [host examples](../samples/).

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Host.lua
```

[SHA256SUMS](../SHA256SUMS) pins the exact source bytes. LibStub minor 2 comes unchanged from SellThat 0.23.0, base 6cde7cd, SellThat/Libs/LibStub/LibStub.lua. Its [source header](../vendor/LibStub.lua) declares public domain and retains author credits. All five reviewed copies matched. Original LibThatThat code is [MIT licensed](../LICENSE), credited to NullStatBonus. Third-party code retains its own terms. Record source revision, license, digest and patch history with every pin. Verify terms before copying third-party code. Never silently patch a shipped minor.

Increase integer minor for every compatible change. Preserve signatures, return conventions and existing controllers. Breaking changes require a different major. Validate dependencies before NewLibrary because registration has no rollback. Equal or older copies return immediately. Retain the library table and look up functions at call time. Newer copies replace functions in place. Old controllers finish using their original closures.

Check capabilities before binding, as in [Vendor](../samples/Vendor.lua#L1) and [Warning](../samples/Warning.lua#L1). Missing or insufficient copies leave sample hooks unset. Disable unavailable features with a reason or keep an existing safe route. Profiles must never fall back to Ace or a custom renderer. Never depend on another addon loading first. Verify the package independently even when runtime lookup succeeds.

## Copy windows

Minor 14 adds [visible keyboard focus, disabled feedback, status tones and an optional primary footer action](BUTTONS.md#action-states). Minor 13 gives `NewCopyWindow` the [shared window and action appearance](BUTTONS.md). The original minor 2 calls still work. See [the integration guide](INTEGRATION.md) for the host adapter, version checks, fallback, single-release handoff and in-game tests. Surface and movement APIs are unchanged.

## Surface

```lua
local ok, reason = lib.ApplySurface({
    fill = frame.fill, edge = frame.border,
    text = frame.label, icon = frame.icon,
}, cfg.backgroundPercent / 100, cfg.textPercent / 100, cfg.iconPercent / 100)
if not ok then report(reason) end
```

All three levels must be finite numbers in [0,1]. Resolve defaults, legacy units and percentages locally. Every role is optional. Pass a plain table keyed by fill, edge, accent, text and icon. Only named roles run, in that order. Direct decoration requires SetAlpha, Hide and Show. Zero hides it, positive sets alpha then shows it. Ink only receives SetAlpha. Supply dedicated layers only. Never pass a parent, an optional indicator or both a group and its children for the same alpha.

A role may instead be a function of (alpha, visibleDecoration). The second argument is false for ink. Handle backdrop restoration, texture tint, static accent factors, lists and semantic visibility locally. Return false or throw to signal failure. All direct methods are checked before dispatch. Errors inside renderers can leave partial changes. Repaint from authoritative settings on recovery and on attachment of new rows, even at unchanged levels. No caching or implicit retry. Failures return nil plus `surface` for invalid arguments, the role for an invalid target or rejected callback, or the thrown error.

## Move

[Vendor.bind](../samples/Vendor.lua#L23) shows explicit restart. [Warning.bind](../samples/Warning.lua#L18) keeps the same preview on repeated Begin. Each controller takes eight synchronous callbacks, called without a receiver.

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

A missing callback returns its key. Begin reports `busy`, `owner` or `locked`. Repeated Begin returns the same session while eligible and cancels it on owner or lock failure. Completion rejects stale or nested calls with `inactive`. Action refusal returns `rejected`. Callback errors propagate as reasons.

See [verification](VERIFICATION.md) and [adoption checks](ADOPTION.md#release-checks).
