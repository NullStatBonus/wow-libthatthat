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

When you are ready to implement one of these interactions, copy the [tested Lua recipe](../skills/ltt-addon-quickstart/references/player-tasks.md). For your own UI changes, duplicate `review.html` outside your shipping addon folder, swap in fictional data for your screen and get explicit owner approval before writing visual Lua. Browser mockups validate layout and flow only, so always check font metrics, native input and protected actions in both game clients. See the [author handbook](README.md) for current APIs.
