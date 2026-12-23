# Getting Started with LibThatThat

> [Capabilities Showcase](https://nullstatbonus.github.io/ltt/) · [Documentation Hub](../index.md) · [Agent Skill](../../skills/ltt-addon-quickstart/SKILL.md)

You can adopt LibThatThat in three ways: **install the `ltt-addon-quickstart` agent skill** if you build with an AI coding assistant, **generate a fresh addon** in one command, or **embed it into an existing addon** while keeping your current startup, SavedVariables, and framework (Native, Ace3, or Foundry).

---

## Optional: Install the `ltt-addon-quickstart` Agent Skill

If you use Codex, Claude Code, Gemini, or Antigravity, install the [ltt-addon-quickstart](../../skills/ltt-addon-quickstart/SKILL.md) skill in your **addon repository root** (never inside the player-shipped addon folder). It gives your agent exact minor-20 APIs, ownership rules, and copyable Lua recipes—defaulting to read-only recommendations until you approve edits.

**Option 1 — Install with the Skills CLI:**

```sh
npx skills add NullStatBonus/wow-libthatthat --skill ltt-addon-quickstart
```

**Option 2 — Copy from a local clone:**

```sh
mkdir -p .agents/skills
cp -R /absolute/path/to/wow-libthatthat/skills/ltt-addon-quickstart \
  .agents/skills/ltt-addon-quickstart
```

For a user-level install, run `make install-skill` from a LibThatThat checkout ([Install the skill](../AGENT-GUIDE.md#install-the-skill)).

Start a fresh agent session in your addon repo and try a read-only prompt (invoke `$ltt-addon-quickstart`, or point your agent at `.agents/skills/ltt-addon-quickstart/SKILL.md`):

```text
$ltt-addon-quickstart Show low supplies on screen and let me inspect one without blocking chat. Advice only.
$ltt-addon-quickstart Audit our Settings and Profiles entry points against LTT minor 20. Cite exact files and symbols. No edits.
```

See [Working with an Agent](../AGENT-GUIDE.md) for full audit workflows.

---

## Option A: Start a brand-new addon (60 seconds)

Prerequisites: Git and Python 3.9+. Players only install the resulting addon folder.

### 1. Settings + Profiles addon (Native startup + AceDB)

```sh
python3 tools/starter.py FirstThat build/FirstThatProject
cd build/FirstThatProject
python3 ../../tools/inventory.py FirstThat --verify FirstThat.zip
```

This creates a ready-to-install `FirstThat/` addon with:
- Dual-client manifests (`FirstThat_Vanilla.toc` for 11509 and `FirstThat_Camelot.toc` for 16001)
- A native `NewSettingsWindow` (`native = true`, no AceGUI/AceConfig/AceDBOptions)
- Working Home page, shared `NewProfilesPage`, About diagnostics, and `/firstthat` slash command
- Optional offline CheckThat tests under `tests/`

Need a different startup framework? Pass `--preset ace3` (AceAddon + optional `--events`) or `--preset foundry` (Foundry Lifecycle/Events). All presets share the exact same LTT UI code.

### 2. Zero-storage temporary HUD tracker

```sh
python3 tools/starter.py ClothKit build/ClothKitProject --tracker
```

Creates a minimal native tracker addon with **zero** SavedVariables and **zero** Ace3 dependencies—just LibStub + LibThatThat + your `Main.lua`.

Edit `Main.lua` and `Locales.lua` to build your feature. See [Tooling & Packaging](../TOOLING.md) for offline caching, rebuilding from `starter.json`, and ZIP verification.

---

## Option B: Add to an existing addon

Keep your existing event handlers, SavedVariables, slash commands, and localization.

### 1. Stage a pinned embed

Choose a reviewed 40-character commit SHA from this repository (never track a moving branch during packaging):

```sh
git checkout --detach "$PIN"
python3 tools/embed.py build/embed --revision "$PIN"
```

If your addon already ships Ace3 modules, pass `--ace /path/to/host/Libs` so the generated `Versions.lua` records the exact loaded Ace3 inventory alongside LibThatThat.

### 2. Merge and set TOC load order

Copy the staged `Libs/` files into your addon (keeping one copy of `LibStub` and the MIT `LICENSE` file). Load these three scripts in order in both `Host_Vanilla.toc` and `Host_Camelot.toc` (or inside `embeds.xml`) **before** your host files:

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
Host.lua
```

### 3. Resolve capabilities at use time

The generated `Versions.lua` attaches `ns.LTTProvider(minMinor, ...)` to your addon's private namespace `ns`. Always check the active LibStub provider when opening a surface:

```lua
local _, ns = ...

function ns.OpenMyWindow()
    local lib, why = ns.LTTProvider(17, "NewWindow", "NewForm")
    if not lib then
        -- Graceful fallback: keep your old UI or show a localized status message
        return nil, why
    end

    if not ns.win then
        ns.win = assert(lib.NewWindow({
            title = L.Title,
            width = 460,
            height = 380,
            render = ns.RenderMyBody,
        }))
    end
    return ns.win.Open()
end
```

---

## Choosing your settings backend

LTT supports every common WoW addon storage pattern with one unified `NewSettingsWindow`:

| Your addon's current setup | Recommended LTT path | Dependencies needed |
| --- | --- | --- |
| Plain table / custom SavedVariables | `NewSettingsWindow({native = true})` + `NewFormPage` direct `get`/`set` callbacks | LibStub + LTT only |
| New AceDB addon | `NewSettingsWindow({native = true})` + `NewFormPage` + `NewProfilesPage` | + CallbackHandler + AceDB |
| Existing AceConfigRegistry tree | `NewSettingsWindow({native = true})` + `NewSettingsRegistry` + `NewFormPage` (`bind = {...}`) | + AceConfigRegistry |
| Existing Foundry addon | Same native `NewSettingsWindow` + `NewFormPage` | + Foundry (your existing setup) |

No AceGUI, AceConfigDialog, or AceDBOptions is needed on minor 17.

---

## Next steps

- Learn how LTT's ownership and versioning model keeps multi-addon installs safe: [Architecture & Ownership](architecture.md)
- Tailor button styles, opacity, icons, and custom widgets: [Customization Guide](customization.md)
- Copy a complete pattern from one of the five proven archetypes: [Recipes](../index.md#addon-archetype-recipes)
