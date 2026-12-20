# LibThatThat

Build settings, trackers, charts and interactive windows for **WoW Classic Era and WoW Forever**. Embed LibThatThat (LTT) in your addon. Players install your addon once. You supply the data and decide what happens when a player clicks.

[**Build your first addon**](skills/ltt-addon-quickstart/references/first-addon.md) · [Add LTT to an existing addon](docs/INTEGRATION.md) · [Work with an agent](docs/AGENT-GUIDE.md) · [Browse widgets](docs/README.md)

[![TrailKit tracker showing three low supplies, the selected linen shortage and how the addon handles selection](skills/ltt-addon-quickstart/assets/images/example.png)](skills/ltt-addon-quickstart/references/player-tasks.md#supplies)

*Browser example with fictional inventory.* [Download the interactive demo](skills/ltt-addon-quickstart/assets/review.html) and open it locally. Select **Healing potion**, then **Simulate restock**. The tracker shows how many more you need and what happens when nothing is low. [See the Lua](skills/ltt-addon-quickstart/references/player-tasks.md#supplies).

## What do you want to build?

| [Compare daily totals](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [Manage settings profiles](docs/PROFILES.md) |
| --- | --- |
| [![A chart and exact totals with Tuesday selected in both views](skills/ltt-addon-quickstart/assets/images/days.png)](skills/ltt-addon-quickstart/references/player-tasks.md#days) | [![Profiles with the six standard rows for switching, resetting, creating, choosing, copying and deleting](docs/images/profiles.png)](docs/PROFILES.md) |
| Link a chart and table with one selected ID. | Use the complete Profiles page with AceDB or your own store. |

These browser previews illustrate the interaction. Check native input, text size and placement in both game clients.

- **One control** · [Show scan progress](docs/INTEGRATION.md#show-your-first-widget) without Ace3, or [choose a field, button or dropdown](docs/STANDALONE.md#mount-one-widget).
- **An entire screen** · [Build settings](docs/SETTINGS.md), [dock beside a merchant](docs/INTEGRATION.md#companion-windows) or [browse a collection](docs/COLLECTIONS.md).
- **A working project** · Generate **TrailKit** with localization, settings, profiles, diagnostics, two manifests, tests and an installable ZIP. [Follow the walkthrough](skills/ltt-addon-quickstart/references/first-addon.md).
- **A recommendation** · Use the [player task guide](skills/ltt-addon-quickstart/references/player-tasks.md) yourself or [install the optional agent skill](docs/AGENT-GUIDE.md#install-the-skill).

## Ship your addon

Use [v1.0.16](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.16), LibStub minor **16**. [Stage the files](docs/INTEGRATION.md#package-a-copy), then [verify the ZIP](docs/TOOLING.md#existing-hosts). Keep the MIT license with LTT. Include Ace3 only for features that need it.

Upgrading from an older version? **Profiles now requires `NewProfilesPage`.** An old registered or custom Profiles page shows an unavailable notice. [Migrate the page](docs/PROFILES.md#mount-once) before shipping.

[Author handbook](docs/README.md) · [Troubleshooting](docs/TOOLING.md#troubleshooting) · [Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) · [Contribute](CONTRIBUTING.md) · [MIT license](LICENSE)
