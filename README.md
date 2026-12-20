# LibThatThat

Build clean settings windows, trackers, charts, progress bars and profile pages for **WoW Classic Era** and **WoW Forever**. Embed LibThatThat (LTT) inside your addon so players install one package with no extra downloads. Your addon keeps its own data, rules and saved settings while LTT draws the controls and reports what the player clicked.

[![TrailKit supplies tracker showing three low items, Linen cloth selected at 2 of 8, and the selection callback note](skills/ltt-addon-quickstart/assets/images/example.png)](skills/ltt-addon-quickstart/references/player-tasks.md#supplies)

*Illustrative browser mockup using fictional TrailKit inventory.* [Download review.html](skills/ltt-addon-quickstart/assets/review.html) and open it locally to try five interactive controls without launching the game. Select **Healing potion**, then click **Simulate restock** to watch the list update and empty out.

## Pick a starting point

- **New to LTT?** [Build TrailKit](skills/ltt-addon-quickstart/references/first-addon.md), a complete working addon with settings, profiles, dual-client tests and a verified ZIP.
- **Have an existing addon?** [Add one progress bar](docs/INTEGRATION.md) in a few minutes with no Ace3 dependency.
- **Using a coding agent?** [Install the optional quickstart skill](docs/AGENT-GUIDE.md) to audit your addon, build a browser preview and verify the packaged ZIP.
- **Looking for a specific widget?** [Open the author handbook](docs/README.md) or browse the [player task recipes](skills/ltt-addon-quickstart/references/player-tasks.md).

## See what it takes

After you [embed LTT v1.0.16 and load `Versions.lua`](docs/INTEGRATION.md#package-a-copy), a working supplies tracker fits in one short block inside your addon file. Your addon supplies the filtered rows and click action while LTT handles layout, selection and idle keyboard focus.

```lua
local _, ns = ...
local lib, why = ns.LTTProvider(15, "NewTracker")
if not lib then print("Tracker unavailable", why) return end

local rows = {
    {id = "linen", title = "Linen cloth", trailing = "2 / 8"},
}
local list = assert(lib.NewTracker(UIParent, {
    search = false,
    rowHeight = 20,
    empty = "Stocked up",
    items = function() return rows end,
    select = function(id) print("Inspecting", id) end,
}))
list.frame:SetPoint("CENTER")
assert(list.Refresh(300, 80))
```

Clicking **Linen cloth** passes `"linen"` once to your callback. When `rows` is empty, LTT shows **Stocked up**, and typing still goes to chat when the tracker is idle. [Read the full Supplies recipe](skills/ltt-addon-quickstart/references/player-tasks.md#supplies).

## More built-in screens

| [Compare daily totals](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [Manage settings profiles](docs/PROFILES.md) |
| --- | --- |
| [![TrailKit daily bar chart and matching totals table with Tuesday selected at 18 items in both views](skills/ltt-addon-quickstart/assets/images/days.png)](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [![TrailKit settings Profiles page showing the six standard rows for switching, resetting, creating, choosing, copying and deleting profiles](skills/ltt-addon-quickstart/assets/images/skill-profile.png)](docs/PROFILES.md) |
| Link a bar chart and data table with one shared row ID. | Mount the shared six-row Profiles page over AceDB or your own store. |

Browser mockups illustrate layout and interaction only. Always check fonts, sizing, focus and native input in both game clients before shipping.

## Target version and upgrade note

Embed [v1.0.16](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.16) (LibStub minor **16**). Keep the [MIT license](LICENSE) beside LTT and [verify your ZIP](docs/TOOLING.md#existing-hosts). Add Ace3 only for features that need it, such as Ace-registered settings pages or `NewCopyWindow`.

Upgrading from an older LTT release? **Profiles now requires `NewProfilesPage`.** Any Ace-rendered or custom Profiles page shows an unavailable notice on minor 16. [Migrate your Profiles page](docs/PROFILES.md#mount-once) before releasing.

[Settings windows](docs/SETTINGS.md) · [Standalone controls](docs/STANDALONE.md) · [Collections](docs/COLLECTIONS.md) · [Build and troubleshoot](docs/TOOLING.md) · [Browser examples](docs/EXAMPLES.md) · [Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Contribute](CONTRIBUTING.md) · [MIT license](LICENSE)
