# Browser examples

Start with the [interactive TrailKit examples](../skills/ltt-addon-quickstart/assets/review.html). Download the file and open it locally. GitHub displays the HTML source. The examples use fictional data and run offline.

## Try the controls

| Choose | Try | What to check |
| --- | --- | --- |
| Inspect supplies | Select Healing potion, then Simulate restock | The shortage changes to four. An empty list explains why there are no rows. |
| Compare days | Select Thu in the table | Both views select Thursday and the total reads 24. |
| Copy diagnostics | Open snapshot, then press Escape | Only the short report is selected. Focus returns to the button. |
| Switch profiles | Clear Show greeting, switch to Raid, then return to Default | Each profile keeps its own preference. |
| Follow a scan | Start, advance, cancel | The bar appears when the total is known and disappears on cancellation. |

See [tested Lua for these interactions](../skills/ltt-addon-quickstart/references/player-tasks.md). Browser examples illustrate behavior. Check font metrics, native input and protected actions in game.

## Design archive

The studies below preserve earlier design decisions. Use the [current widget guide](README.md) for implementation. The [shared Profiles page](PROFILES.md) supersedes older mockups.

### Choices and tutorials

Compare [SellThat and KeepThat choice cards](../choice-cards.html) locally. The proposed shared style is a browser mockup.


Open [SellThat tutorials](../tutorials.html) locally. Choose Sell Your Bags, Buy to Vendor or Buy to Resell. Use Next and Finish in the tooltip. Highlighted controls also advance the tour. Back, Skip and Restart are available. Escape skips. These offline mockups use invented prices and a practice-only Check profit button. See [NewTutorial](INTEGRATION.md#tutorials) for the in-game API.

Open [walkthrough.html](../walkthrough.html) directly in a browser. Compare three options per element, add notes, then use **Review & copy**. **Fill unanswered** keeps your existing votes. Paste the summary into chat. The preview runs offline and never changes game settings.

### Selected preview

Open [preview.html](../preview.html) directly. **45 selections** jumps to a chosen treatment. **Copy tweaks** gathers notes across the 31 scenes. The preview uses an offline snapshot. The illustrations, example progress and layout approximate the game. No game API calls, profile writes or connections to the source folders.

Choose any addon and press **Settings** to see a representative SellThat-style page. Strategy and notification styles use large explanatory buttons. Other controls stay compact. Pages without implemented examples appear as muted labels. **Diagnostics** in Don’t Do That, **Copy item ID** in KeepThat Materials and **Export results** in CheckThat Summary preview the three copy formats.

The real examples combine separate sources and dates. They do not describe one character or session.

- Closest Vendor uses a recorded sell trigger with 0 free slots, 87% durability and 2,541 bullets. Alternative names, coordinates and capabilities come from Data/Vendors.lua for Stormwind, map 1453. The checkmark identifies the preview default. No nearest-vendor computation runs here.
- KeepThat uses the exact UI/Toast.lua demo stack, material IDs 12360, 14047 and 12359. Counts of 1, 20 and 5 are demo quantities. Data/Catalog_Era.lua provides recipe inputs for 16660 and 18401. The tooltip examples do not claim current inventory.
- Don’t Do That uses UI/Demo.lua and Data/TrainerPrices.lua for spells 10059, 7322 and 130. The copy box reformats two recorded projections from the saved ledger. They are separate from the trainer scenario.
- SellThat uses the Auctionator posting archive for IDs 14409, 10940, 2589 and 2771. The [Stonecloth Cape item record](https://legacyofwarcraft.com/db/classic/item/14409.html) identifies 14409. Dates are UTC. Each observation is a posting, including repeat listings. Listed totals equal asking price times quantity. No completed sale, current opportunity or collected proceeds can be inferred.
- CheckThat uses the WoW Forever version of plans/keepthat.display.yaml, including both Do and all three Expect lines for kt.s3.1. The independent summary uses the saved 0.17 run with digest fd7df5ec. Its 22 final step records include 14 passed, 1 partial, 2 failed, 1 skipped, 3 deselected and 1 inapplicable. Attempts are excluded from totals.

Saved examples are limited to selected fields from the local shared-addon-resources/saved archive. No account names, character names, entire logs or SavedVariables files are included.
