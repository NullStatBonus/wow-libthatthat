# LibThatThat-1.0

![LibThatThat — Polished Windows for WoW Addons](docs/images/banner.jpg)

Embeddable UI library for World of Warcraft addons on Classic Era (`11509`) and WoW Forever (`16001`). Ships as one Lua file via LibStub with 68 public exports and no required Ace3 dependency.

**1.0.22** · [Homepage & Showcase](https://nullstatbonus.github.io/ltt/) · [Getting Started](docs/guide/getting-started.md) · [Documentation Hub](docs/index.md) · [API Reference](docs/index.md#api-reference)

See the [homepage](https://nullstatbonus.github.io/ltt/) for rendered previews of settings, charts, tables, companion docking, collection browsers, trackers, confirmations, alerts, and copy windows.

![Your addon brings its data and rules. LibThatThat is one Lua file. Your players get clear, matching windows.](docs/images/explainer.jpg)

---

## Your first settings window (no Ace3)

```lua
local lib, why = ns.LTTProvider(17, "NewFormPage", "NewSettingsWindow")
if not lib then return nil, why end

local home = assert(lib.NewFormPage({
    id = "home", title = L.Home,
    scope = function() return store.current end,
    items = {
        {kind = "check", title = L.ShowGreeting,
            get = function() return store.current.greet end,
            set = function(on) store.current.greet = on end},
        {kind = "money", arrows = true, title = L.MinProfit,
            get = function() return store.current.minCopper end,
            set = function(c) store.current.minCopper = c end},
    },
}))

local win = assert(lib.NewSettingsWindow({
    native = true, app = addonName, title = L.Title, pages = {home},
}))
win.Open("home")
```

See [Getting Started](docs/guide/getting-started.md) to generate a complete, tested addon with profiles, About diagnostics, and Slash/Game Settings launchers.

---

## Built from five real addon archetypes

Every primitive in LTT was extracted from and proven in production WoW addons. Pick the cookbook closest to what you are building:

| Archetype | Proven In | What You Can Build | Cookbook |
| --- | --- | --- | --- |
| **Economy, Reports & Merchant Companion** | *SellThat* | Docked `MerchantFrame` panel, bar/line/sparkline charts, sortable tables, summary cards, drill-down drawers, currency inputs, strategy cards, tutorials | [Merchant & Reports](docs/recipes/merchant-and-reports.md) |
| **Collection Browser, Overlays & Tooltips** | *KeepThat* | Tree/Ledger/Gallery browser with shared cross-group marks, bag icon overlays, priority-ordered `GameTooltip` sections with Shift details, toast queues | [Collections & Items](docs/recipes/collections-and-items.md) |
| **Compact HUD Tracker & Smart Alerts** | *Closest Vendor* | Auto-fitting HUD that never steals chat focus, explicit `Move`/`Done`/`Cancel` drag-and-drop with screen clamping, 0% backdrop opacity, sound pickers | [HUD Trackers & Alerts](docs/recipes/hud-trackers-and-alerts.md) |
| **Safety Guards & High-Stakes Confirmations** | *Don't Do That* | Single-slot confirmations with exact copper totals, stale-state invalidation, severity banners, silent vs. visual alert separation, safe previews | [Guards & Confirmations](docs/recipes/guards-and-confirmations.md) |
| **Checklists, Diagnostics & Structured Logs** | *CheckThat* | Expandable/paged row trackers (Jump/Expand/More), structured local logger with `/log` commands, native copy windows, About version diagnostics | [Checklists & Logs](docs/recipes/checklists-and-logs.md) |

---

## Install

### New addon

Generate a ready-to-install addon with dual-client `.toc` files, settings, Profiles, About diagnostics, and tests (requires Git and Python 3.9+):

```sh
python3 tools/starter.py MyAddon build/MyAddonProject
```

Supports native startup (default), `--preset ace3`, `--preset foundry`, or a zero-storage HUD via `--tracker`. See [Getting Started](docs/guide/getting-started.md#option-a-start-a-brand-new-addon-60-seconds) and [Tooling & Packaging](docs/TOOLING.md).

### Existing addon

Pin a reviewed commit and stage the embed into a fresh directory (add `--ace /path/to/Libs` if your addon loads Ace3 modules):

```sh
git checkout v1.0.22
PIN="$(git rev-parse v1.0.22^{commit})"
python3 tools/embed.py build/embed --revision "$PIN"
```

See [Adding to an existing addon](docs/guide/getting-started.md#option-b-add-to-an-existing-addon) and [Architecture & Ownership](docs/guide/architecture.md).

### Optional agent skill

If you work with an AI coding assistant, install `ltt-addon-quickstart` in your addon repository root (outside the packaged addon folder):

```sh
npx skills add NullStatBonus/wow-libthatthat --skill ltt-addon-quickstart
```

Or copy `skills/ltt-addon-quickstart` into `.agents/skills/ltt-addon-quickstart`. See [SKILL.md](skills/ltt-addon-quickstart/SKILL.md) and [Getting Started](docs/guide/getting-started.md#optional-install-the-ltt-addon-quickstart-agent-skill).

---

## Embed contract

Ship one copy of `LibStub` and load these three files in order in both `Host_Vanilla.toc` (`11509`) and `Host_Camelot.toc` (`16001`) — or via `embeds.xml` — before your host scripts:

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Host.lua
```

- **Resolve at use time**: `Versions.lua` attaches `ns.LTTProvider(minMinor, ...)` and `ns.LibThatThatPins` to your addon's private namespace. Check the active provider before calling LTT and fall back cleanly if an older copy won LibStub.
- **Compatibility**: Integer minors only add compatible capabilities; existing dot calls, return values, and active controllers keep working. Breaking changes use a new major version.
- **Provenance and license**: [SHA256SUMS](SHA256SUMS) pins exact source bytes. Original code and docs use the [MIT license](LICENSE); `LibStub` retains its public-domain notice. Never silently patch a shipped minor.

---

## Documentation & community

- **Guides & recipes**: [Documentation Hub](docs/index.md) · [Task-to-API map](skills/ltt-addon-quickstart/references/player-tasks.md) · [Addon archetype recipes](docs/index.md#addon-archetype-recipes) · [Customization Guide](docs/guide/customization.md) · [Shared Guide](docs/GUIDE.md)
- **Suite & quality contracts**: [UX Contract v1](docs/UX-CONTRACT.md) · [Addon Adoption Guide](docs/ADOPTION.md) · [Visual Roles](docs/VISUAL-ROLES.md) · [Layout Checks](docs/LAYOUT.md)
- **Project**: [Contributing](CONTRIBUTING.md) · [Support](SUPPORT.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md)
