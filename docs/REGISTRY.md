# Reuse callbacks from registered settings

[Settings windows](SETTINGS.md#rendered-pages) · [Blizzard entry](LAUNCHERS.md) · [Interactive example](foundation/settings.html#kt/compare)

Use this bridge when an existing addon already describes settings in AceConfig tables. LTT draws the page. The original getter, setter, validator and action functions keep ownership of the data. For a new page with host callbacks, skip registration and use LTT fields directly.

## Connect an existing group

Load LibStub, CallbackHandler-1.0 and AceConfigRegistry-3.0 before creating the bridge on minor 17. This path needs neither AceGUI nor AceConfigDialog. Remove the previous call to `RegisterOptionsTable` for each app you move. Keep the original case-sensitive app names.

This example assumes `lib` is the active provider, `L` contains localized strings and `Options.Tree` returns the existing group. Its Home fields are a toggle called `tint` and a multiselect called `locations`. The host supplies a stable key for the current editing scope.

```lua
local registry, why = lib.NewSettingsRegistry()
if not registry then return nil, why end

local app = "TrailKit"
local ok, reason = registry.Register(app, Options.Tree)
if not ok then return nil, reason end

local home = assert(lib.NewFormPage({
    id="home", title=L.Home, registry=registry, app=app,
    scope=Options.ActiveKey,
    items={
        {bind={"home", "tint"}},
        {bind={"home", "locations"}, order={"bags", "bank", "merchant"},
            reason=L.EnableIconTint},
    },
}))
local window = assert(lib.NewSettingsWindow({
    native=true, app=app, title=L.Title, pages={home},
}))
window.Open("home")
```

The array in `bind` starts at the root group's `args`. Each element is an option key. Keep the keys stable across translations. Declare the group heading and each child separately for inline sections. Use `NewProfilesPage` for [Profiles](PROFILES.md), including native profile stores.

## Keep the tree current

Create one registry controller per addon. Register each of its app names once. For a stable tree pass the table itself. For changing fields pass the provider function itself. Ace supplies `"dialog"`, `"LibThatThat-1.0"` and the app name when LTT first requests that tree. Give every root group a name. Ace's validator can supply the app name on an unnamed root.

- Registering the same app and source object again succeeds without a second registration. A different source, another active owner or an existing external registration returns `nil, "conflict"`.
- A class change, profile switch or external edit that changes the available options calls `registry.Notify(app)` once per affected app. The next read obtains a fresh tree. An accepted form edit already notifies once, including when the setter notified Ace itself.
- The form subscribes while visible. For another view, `local stop = assert(registry.Subscribe(app, refresh))` calls `refresh(app)` when that app changes. Reusing the same callback returns the same unsubscribe function. Call `stop()` when the view leaves. A nested notification for the same app during delivery is suppressed.
- Close the window and call `registry.Release()` on addon teardown. A released controller rejects new registrations. Ace provides no public unregister operation. Its original getter remains registered. A new controller can resume ownership with the identical source object.

## Binding contract

Use `NewFormPage` to present fields and decisions. The following describes the underlying adapter for tests and troubleshooting.

`registry.Resolve(app, path)` returns a binding or `nil, reason`. It accepts a dense array of string keys. An ambiguous plugin key, missing option, unsupported type or path through Profiles fails before presentation. Registered fields require both a getter and a setter. A confirmed setter needs a separate explicit action. Tristate controls are unsupported.

The binding exposes the original `option` and a snapshot of `info`. Every callback receives fresh path data, the original options and option objects, `arg`, the nearest handler, `appName`, `info[0]`, `type`, `uiType` and `uiName`. Named methods receive their handler as `self`. Keep the option and metadata read-only.

- `Read(member, ...)` returns `true, value` with up to four values for a color, or `nil, reason`. A missing confirmation returns `true, nil`. A string in `confirm` names a method. Use `confirm=true` with literal `confirmText` for a fixed question.
- `Commit("set", ...)` or `Commit("func")` dispatches an already authorized operation. This low-level call never asks for confirmation. Route UI actions through the form. Supply the action's stable `target` and the page's `scope` so LTT can guard the decision. Never connect a destructive button directly to `Commit`.
- `Current()` checks the binding against the current revision, ancestors and callback identities. `CommitIf(guard, member, ...)` additionally requires a successful guard after validation. LTT forms use it to recheck the original owner and selected record immediately before writing.
- Validation checks input patterns and registered validators. A validator returning nil, false or a string rejects the edit. Literal `validate=false` disables inherited validation. An execute action ignores inherited field validation and honors an explicit validator on that action.
- A notification invalidates previous bindings even if the keys stay the same. An option, handler or callback replaced during a decision also prevents dispatch. On `nil, "stale"` refresh for a new decision. Never retry a write automatically.

The bridge returns `nil, "AceConfigRegistry-3.0"` when its dependency is missing. On an older provider, keep supported entry points available and explain missing capabilities through the host's recovery path. Profiles always requires the shared descriptor.
