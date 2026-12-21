# LibThatThat-1.0

**A cohesive, zero-lock-in UX framework for World of Warcraft addons (Classic Era & WoW Forever).**

**1.0.17** · [Documentation Hub](docs/index.md) · [Live Lua Playground](https://nullstatbonus.github.io/wow-libthatthat/playground/index.html) · [5-Minute Quickstart](docs/guide/getting-started.md) · [Customization Guide](docs/guide/customization.md) · [API Reference](docs/index.md#api-reference)

LibThatThat (`LTT`) gives addon authors **65 public exports**—settings windows, forms, shared Profiles, docked merchant companions, compact HUD trackers, Tree/Ledger/Gallery collection browsers, charts, sortable tables, drawers, high-stakes confirmations, toast queues, tooltip sections, bag overlays, structured logging, tutorials, and native copy windows—in **one embeddable Lua file** via LibStub.

- **Zero framework lock-in**: Runs 100% natively (`native = true`, no Ace3/AceGUI/AceConfig required), or bridges cleanly into existing **AceDB**, **AceConfigRegistry**, or **Foundry** addons without rewriting your storage or callbacks.
- **You own everything that matters**: Your addon owns its data, SavedVariables, localization, gameplay rules, timers, and protected/secure actions. LTT renders into your frames and handles layout, focus, Escape, scrolling, and safe state machines.
- **Cohesive out of the box, deeply customizable**: Dark/gold theme with automatic narrow/wide responsive layouts, author-selectable button styles (`steel`, `outline`, `gold`), primary/secondary action hierarchy, 4-channel independent opacity (`fill`, `text`, `icon`, `edge`), disclosure icon sets, scale, and custom widget slots.
- **Battle-tested on Classic Era (11509) and WoW Forever (16001)**: No standalone addon, no background event loop, no shared SavedVariables, and no Blizzard frame reskinning.

---

## Try it in your browser first

No game install required—open the **Live Lua Playground** in your browser to run real `LibThatThat-1.0.lua` code, edit snippets live, and test responsive widths (`760px` / `580px` / `360px`) and button styles (`steel` / `outline` / `gold`):

- [Live Lua Playground — Settings & Profiles](https://nullstatbonus.github.io/wow-libthatthat/playground/index.html#settings) — Zero-Ace3 `NewSettingsWindow`, `NewFormPage`, `NewProfilesPage`, and `NewAbout`
- [Live Lua Playground — Charts, Tables & Drawers](https://nullstatbonus.github.io/wow-libthatthat/playground/index.html#reports) — `NewChart`, `NewSummaryCard`, `NewDataTable`, and `NewDrawer`
- [Live Lua Playground — Collection Browser](https://nullstatbonus.github.io/wow-libthatthat/playground/index.html#collections) — Tree, Ledger, and Gallery views from one data source
- [Live Lua Playground — Trackers, Confirmations & Copy](https://nullstatbonus.github.io/wow-libthatthat/playground/index.html#tracker) — `NewTracker`, `NewConfirmation`, `NewLogger`, and native `NewCopyWindow`

---

## Your first settings window in 20 lines (no Ace3)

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

Want profiles, About diagnostics, and Slash/Game Settings launchers? Generate a complete, tested addon in one command—see [Getting Started](docs/guide/getting-started.md).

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

## Choose your starting path

1. **Starting a brand-new addon?**
   Run `python3 tools/starter.py MyAddon build/MyAddonProject` (supports Native, `--preset ace3`, `--preset foundry`, or zero-storage `--tracker`). Follow [Getting Started](docs/guide/getting-started.md) and [Tooling & Packaging](docs/TOOLING.md).
2. **Adding LTT to an existing addon?**
   Pin a reviewed commit, stage the embed with `python3 tools/embed.py build/embed --revision "$PIN"`, and resolve APIs at use time via `ns.LTTProvider(minMinor, ...)`. Follow [Getting Started — Existing Addons](docs/guide/getting-started.md#option-b-add-to-an-existing-addon) and [Architecture & Ownership](docs/guide/architecture.md).
3. **Picking components for a specific player task?**
   Use [What do you want the player to do?](skills/ltt-addon-quickstart/references/player-tasks.md) (works standalone or as an optional agent skill) or browse the [Documentation Hub](docs/index.md).

---

## Embed contract

Ship one copy of LibStub and load these three files once in both `Host_Vanilla.toc` (11509) and `Host_Camelot.toc` (16001) (or in the same order via `embeds.xml`) before your host code:

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Host.lua
```

- **Backward compatible by minor**: Integer minors only add compatible capabilities; existing signatures, dot calls, and active controllers keep working. Check capabilities at use time with `ns.LTTProvider(minMinor, "MethodName")` and degrade gracefully if an older copy won LibStub.
- **Provenance & licenses**: [SHA256SUMS](SHA256SUMS) pins exact source bytes. Original LibThatThat code is [MIT licensed](LICENSE) (NullStatBonus). `LibStub` retains its public-domain header. Never silently patch a shipped minor.

---

## Suite adoption, contributing & verification

- **Suite Adopters**: See the [UX Contract v1](docs/UX-CONTRACT.md), [Addon Adoption Guide](docs/ADOPTION.md), [Visual Roles](docs/VISUAL-ROLES.md), and [Layout Checks](docs/LAYOUT.md).
- **Contributors & Maintainers**: See [CONTRIBUTING.md](CONTRIBUTING.md) for `make verify`, `make test`, CheckThat/Ace3/Rego test gates, and in-game release candidate checks (`/lttux`, `/lttcheck`, `/lttforms`, `/ltttracker`, `/lttstyle`).
- **History & Roadmap**: See [CHANGELOG.md](CHANGELOG.md) and [ROADMAP.md](ROADMAP.md).
