# Browser examples

Try five working LTT interactions in your browser without launching WoW. Download [review.html](../skills/ltt-addon-quickstart/assets/review.html) and open it locally (GitHub displays the raw HTML source instead of running it). Every control runs offline on fictional TrailKit data.

## Try the controls

| Choose | Try | What to confirm |
| --- | --- | --- |
| Inspect supplies | Select **Healing potion**, then click **Simulate restock** | The shortage updates to 4, and clearing all items shows the empty state explanation. |
| Compare days | Select **Thu** in the table | Both the bar chart and data table highlight Thursday with a total of 24. |
| Copy diagnostics | Open the snapshot, then press **Escape** | Only the short redacted report is selected, and keyboard focus returns to the button. |
| Switch profiles | Clear **Show greeting**, switch to **Raid**, then return to **Default** | Each profile keeps its own preference, and Cancel on a switch writes nothing. |
| Follow a scan | Click **Start scan**, **Advance**, then **Cancel** | Text shows while the total is unknown, the bar appears once known, and Cancel clears it. |

When you are ready to implement one of these interactions, copy the [tested Lua recipe](../skills/ltt-addon-quickstart/references/player-tasks.md). For your own UI changes, duplicate `review.html` outside your shipping addon folder, swap in fictional data for your screen and get explicit owner approval before writing visual Lua. Browser mockups validate layout and flow only, so always check font metrics, native input and protected actions in both game clients.

## Design archive

The local HTML studies below preserve earlier design explorations. Use the [author handbook](README.md) for current APIs. The [shared Profiles page](PROFILES.md) supersedes older profile mockups.

### Choices and tutorials

Compare [SellThat and KeepThat choice cards](archive/mockups/choice-cards.html) locally. The proposed shared style is a browser mockup.

Open [SellThat tutorials](archive/mockups/tutorials.html) locally. Choose Sell Your Bags, Buy to Vendor or Buy to Resell. Use Next and Finish in the tooltip, or click highlighted controls to advance the tour. Back, Skip and Restart are available, and Escape skips. These offline mockups use invented prices and a practice-only Check profit button. See [NewTutorial](INTEGRATION.md#tutorials) for the in-game API.

Open [walkthrough.html](archive/mockups/walkthrough.html) directly in a browser. Compare three options per element, add notes, then use **Review & copy**. **Fill unanswered** keeps your existing votes. Paste the summary into chat. The preview runs offline and never changes game settings.

### Selected preview

Open [preview.html](archive/mockups/preview.html) directly. **45 selections** jumps to a chosen treatment, and **Copy tweaks** gathers notes across the 31 scenes. The preview uses an offline snapshot that approximates in-game layout and progress with no game API calls, profile writes or connections to source folders.

Choose any addon and press **Settings** to see a representative SellThat-style page. Strategy and notification styles use large explanatory buttons while other controls stay compact. Pages without implemented examples appear as muted labels. **Diagnostics** in Don’t Do That, **Copy item ID** in KeepThat Materials and **Export results** in CheckThat Summary preview the three copy formats.

The archived examples combine separate sources and dates rather than one character or session.

- Closest Vendor uses a recorded sell trigger with 0 free slots, 87% durability and 2,541 bullets. Alternative names, coordinates and capabilities come from `Data/Vendors.lua` for Stormwind, map 1453. The checkmark identifies the preview default with no nearest-vendor computation running.
- KeepThat uses the exact `UI/Toast.lua` demo stack with material IDs 12360, 14047 and 12359 and demo quantities 1, 20 and 5. `Data/Catalog_Era.lua` provides recipe inputs for 16660 and 18401, and tooltip examples do not reflect current inventory.
- Don’t Do That uses `UI/Demo.lua` and `Data/TrainerPrices.lua` for spells 10059, 7322 and 130. The copy box reformats two recorded projections from the saved ledger, separate from the trainer scenario.
- SellThat uses the Auctionator posting archive for IDs 14409, 10940, 2589 and 2771. The [Stonecloth Cape item record](https://legacyofwarcraft.com/db/classic/item/14409.html) identifies 14409. Dates are UTC, each observation is a posting including repeat listings, and listed totals equal asking price times quantity with no completed sale or proceeds implied.
- CheckThat uses the WoW Forever version of `plans/keepthat.display.yaml`, including both Do and all three Expect lines for `kt.s3.1`. The independent summary uses the saved 0.17 run with digest `fd7df5ec`, where 22 final step records include 14 passed, 1 partial, 2 failed, 1 skipped, 3 deselected and 1 inapplicable, excluding attempts from totals.

Saved archive examples use only selected fields from the local `shared-addon-resources/saved` archive, with no account names, character names, entire logs or SavedVariables files included.
