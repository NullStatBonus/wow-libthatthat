# Coverage for the 40 addon UX findings

[Release sequence](plan.md) · [Work and evidence](todo.md) · [Mockups](mockups.md)

**Source baseline.** All 40 findings have [simulated LTT evidence](qualification.md). Each consuming addon still needs its own audit and tests. The numbers match the interactive source audit from 19 December 2026. All five source trees contained LTT 1.0.16 at these revisions. This is a review of paths reachable from the two client manifests. Native gameplay and installed copies were unverified because the WoW mount disconnected. CheckThat advanced to d91cd26e after this snapshot. Its runtime directory was unchanged in that comparison. Recheck every head before requesting adoption.

[KT · ff82f02e](https://github.com/NullStatBonus/wow-keepthat/tree/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat) · [ST · 68b862bf](https://github.com/NullStatBonus/wow-sellthat/tree/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat) · [DDT · 6a7bbba4](https://github.com/NullStatBonus/wow-dontdothat/tree/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat) · [CT · 1089772d](https://github.com/NullStatBonus/wow-checkthat/tree/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat) · [CV · cedde56f](https://github.com/NullStatBonus/wow-closestvendor/tree/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor)

Use the linked file and first relevant line as an entry point. Private links require repository access. An Ace storage call, a host-owned secure button and a direct AceGUI editor represent different responsibilities. The disposition is the proposed action for **LTT**. Host hours are the original, overlapping migration ranges, excluded from the LTT budget. They give context only. Never run destructive validation on production data.

**Prove** means demonstrate an existing supported composition and fix any reproduced gap. **Extend** means a specific missing behavior needs a failing fixture. **Recover** means validate a degraded route without duplicate UI. **Retain** means document and test the native or protected boundary. A row closes only after all listed milestones have evidence, including the combined review. The final milestone named owns the row. Fixture IDs below are planned test names, not claims of existing coverage. Every fixture needs an Era and Forever result, evidence link, owner and acceptance date in the qualification record. All results start unverified.

## First pass

### 01 · CT · Import a plan

**Prove · [M1](todo.md#m1)** · Fixture UX01 · Tasks M1d, M1e · Direct Ace · 6–10 host hours · [Core/Slash:115][r01a] · [Debug/Export:147][r01b] · [UI/Card:587][r01c]

/ct import → Choose a plan if choices exist → paste an invalid string, then cancel. AceGUI creates the entire editor and an optional dropdown. Failure exposes a second hand-built editor.

**Pass** · Compose NewWindow, NewControl and NewMultiline in paste mode. Invalid text remains editable, submit fires once, Close returns focus, and no direct AceGUI or duplicate plain editor is required.

### 02 · CT · Settings and run actions

**Extend · [M3](todo.md#m3)** · Fixture UX02 · Tasks M3b, M3c, M3e, M3f · Ace in LTT · 12–20 host hours · [Options/Options:430][r02a] · [LTT:2293][r02b]

/ct settings home → Open run or Delete run. Try /ct settings plans → Remove plan and /ct settings advanced. Cancel every prompt. Home, Plans and Advanced have paths but no renderer. Ace draws their fields and eligible action prompts. Appearance, About and Profiles have renderers.

**Pass** · Bind Home, Plans and Advanced to LTT. Reopen, delete run and remove plan use the right guard, one prompt and no writes on Cancel. The current Profiles page is unchanged.

### 03 · KT · Which bags get a tint

**Extend · [M3](todo.md#m3)** · Fixture UX03 · Tasks M3c, M3d · Ace in LTT · 4–7 host hours · [Options/Options:145][r03a] · [LTT:1904][r03b]

/kt settings home → Show marks in. Inspect the choices below the mode cards. Home supplies cards plus registered options. The cards do not replace the Ace multiselect underneath them.

**Pass** · Each location is independent, exactly one setter runs per click, refresh preserves hidden choices and the group wraps without moving the mode cards.

### 04 · KT · Provider options and diagnostics

**Extend · [M3](todo.md#m3)** · Fixture UX04 · Tasks M3a, M3d, M3g · Ace in LTT · 7–12 host hours · [Options/Options:1250][r04a] · [LTT:4062][r04b]

/kt settings integrations → Auctionator on Forever. Inspect the Era unavailable state. Then /kt settings advanced → Record debug information. Forever has an LTT index, but provider children inherit Ace paths. Era uses a registered message page. Advanced remains registered on both.

**Pass** · Render every provider child, inline help, dynamic Auctionator state and Advanced with LTT. Era shows an unavailable explanation. Toggle debug once without reopening.

### 05 · CV · HUD and Other vendors

**Extend · [M1](todo.md#m1) → [M4](todo.md#m4)** · Fixture UX05 · Tasks M1a, M4a, M4b · Widget internals · 6–10 host hours · [Tracker:106][r05a] · [Shared:272][r05b]

Show live HUD with alternate sellers → secondary action → Other vendors. Type a search, clear it, close, type in chat, move, reopen. /cvn preview hud checks appearance only. Rows are LTT. The addon reads pooled secondary buttons, hides the scrollbar on show, measures its child, hooks search, mutates selection and conditionally disables keyboard input.

**Pass** · Measure a no-scroll HUD, anchor an alternative to a stable row and reset search and selection through supported methods. Verify typing, move cancellation and combat reuse without child hooks.

### 06 · CT · Category tracker and keyboard

**Extend · [M1](todo.md#m1) → [M4](todo.md#m4)** · Fixture UX06 · Tasks M1a, M4a, M4b · Widget internals · 6–10 host hours · [UI/Tracker:262][r06a]

Start a disposable multi-category plan → /ct tracker → filter, expand and jump. Wheel over rows, close, then type in chat. CT disables keyboard on the LTT root, hooks the internal scroll frame and computes height and paging from its child. Its text trigger and category actions are partly custom.

**Pass** · All three actions are reachable. Expansion and More preserve the selected step and page. Mouse-only operation and deliberate focus both release keyboard capture.

### 07 · ST · Main report and navigation

**Prove · [M2](todo.md#m2) → [M5](todo.md#m5)** · Fixture UX07 · Tasks M2a, M2d, M5a, M5b · Custom · 12–20 host hours · [UI/Window:50][r07a] · [UI/Report:559][r07b]

/st → Today → Sell → Buy to Resell. Resize and reopen. Switch between large cards and the narrow selector. The standalone window, resize grip, drag layer, overview tiles and Today card edges are custom. LTT already supplies movement and many controls.

**Pass** · A shared shell and cards fit the same host in standalone and mounted views. Preserve filters, scroll, resize, movement and last selection without hand-painted controls.

### 08 · ST · Opportunity search, sort and rows

**Prove · [M4](todo.md#m4) → [M5](todo.md#m5)** · Fixture UX08 · Tasks M4b, M5b, M5c · Custom · 16–28 host hours · [UI/Report:733][r08a] · [UI/Widgets:271][r08b]

/st → Sell or Buy to Resell → type in search, sort by profit, filter quality, scroll and select an item. Do not execute a trade. The input and sort header are native. W.List implements a ScrollBox and a second faux list. This is active code even when dropdowns and charts are LTT.

**Pass** · Use NewControl plus NewList or NewDataTable. Filtering and sorting preserve row identity and the detail target after rescan. Wheel works over children. No trading action fires.

## Visible follow-ups

### 09 · KT · Game settings categories

**Extend · [M3](todo.md#m3)** · Fixture UX09 · Tasks M3a, M3b · Launcher · 3–5 host hours · [Options/Options:1488][r09a]

Game Settings → AddOns → KeepThat → Materials, then another page. Follow its launch action. AceConfigDialog builds launcher categories. LTT then displays the target. These are separate from the registered page bodies above.

**Pass** · One localized launcher opens Materials once. Repeat registration, then open a different page through the same window. No second settings tree.

### 10 · DDT · Game settings categories

**Extend · [M3](todo.md#m3)** · Fixture UX10 · Tasks M3a, M3b · Launcher · 3–6 host hours · [Options/Options:1680][r10a]

Game Settings → AddOns → Don’t Do That → choose a child category and follow its launcher. Ace builds root and child launchers, plus a full registered fallback when shared support is missing. Current standalone pages use LTT renderers.

**Pass** · Preserve parent and child app names, deep links and class-dependent updates. Repeat registration and change a skip revision without stale groups or duplicate callbacks.

### 11 · CT · Game settings category flash

**Extend · [M3](todo.md#m3)** · Fixture UX11 · Tasks M3a, M3b · Launcher · 3–5 host hours · [Options/Options:500][r11a]

Game Settings → AddOns → CheckThat → Plans. Compare Profiles. Close, then open the category again. Non-Profile categories attach to AceConfigDialog before a deferred redirect to LTT. Profiles already uses a host launcher. A visible flash requires native confirmation.

**Pass** · One category dispatch, zero visible transitional Ace bodies and one LTT window even after failure or repeated visits. Profiles always stays on its own descriptor.

### 12 · CT · Checklist header and note

**Extend · [M2](todo.md#m2) → [M4](todo.md#m4)** · Fixture UX12 · Tasks M2d, M2e, M4c, M4e · Custom · 8–14 host hours · [UI/Card:58][r12a]

/ct → Menu, Categories, expand setup and + Add note. Open the note, press Escape and resume the run. Custom card frame, text actions, disclosure, note box and close button live beside LTT commands. The secure execution button is a protected boundary.

**Pass** · Use a compact trigger, disclosure, shared note field and Close. Keep the verdict visually primary. Escape, Tab and a secure control remain independent.

### 13 · CT · Checklist progress

**Prove · [M5](todo.md#m5)** · Fixture UX13 · Tasks M5d, M5e · Custom · 4–8 host hours · [UI/Card:331][r13a]

/ct with a plan → advance a step, inspect single and multiple category progress, hover each segment. A plain bar and segmented bars use separate texture and hit-area drawing. Category colors encode outcomes.

**Pass** · Use NewProgress for a single fraction. For multiple outcomes verify totals and keyboard-accessible labels with an equivalent table or host-owned segments. Never flatten outcome meaning.

### 14 · ST · Settings disclosure and provider cards

**Prove · [M2](todo.md#m2) → [M3](todo.md#m3)** · Fixture UX14 · Tasks M2d, M3d · Custom · 6–10 host hours · [UI/Settings:434][r14a] · [UI/Preview:31][r14b]

/st settings → Vendors → Junk protection. Open Integrations and a provider. Compare Appearance → Preview. The shell and many fields are LTT. The disclosure and integration cards are hand-drawn. The preview deliberately reuses the production row in its own frame.

**Pass** · Reuse shared disclosure and feature navigation. Match the production row in an inert preview. Preserve collapsed state, dark backgrounds and direct navigation.

### 15 · ST · Merchant scan and rows

**Prove · [M5](todo.md#m5)** · Fixture UX15 · Tasks M5a, M5c, M5e, M5p · Custom · 8–14 host hours · [UI/Merchant:50][r15a]

Open a merchant with the vendor feature enabled. Watch price checks and switch between item tabs. Scroll over a row. No sale needed. NewCompanionWindow hosts manual row hit targets, headers and an independent progress texture. The host manually places the scroll and detail areas.

**Pass** · Use the companion’s supported content and detail areas, NewProgress and shared rows. Fit the Blizzard host and keep status legible at zero background. Never sell on review.

### 16 · ST · Finance history comparison

**Prove · [M5](todo.md#m5)** · Fixture UX16 · Tasks M5d · Custom · 10–18 host hours · [UI/Report:497][r16a] · [UI/Twin:37][r16b] · [UI/Widgets:684][r16c] · [UI/FinanceOverview:175][r16d]

/st → Finance → open full history with existing records → Chart and Daily values. Switch scope and time range. The overview uses shared charts and tables. History still has Twin comparison cards, paired bars, a custom graph path and hand-built rows.

**Pass** · Use shared series, chart and table where exact values, signed baselines, gaps and hit targets survive. Document any necessary host-only comparison geometry. Totals match by ID.

### 17 · CV · Tracker title and settings gear

**Prove · [M2](todo.md#m2) → [M4](todo.md#m4)** · Fixture UX17 · Tasks M2d, M4b · Custom · 3–6 host hours · [Tracker:41][r17a]

/cvn preview hud → inspect the title, gear, border and background. On the live HUD, open Settings from the gear and try moving while locked. A custom background, draggable title and icon button wrap the shared tracker.

**Pass** · Use panel and compact action styles. Check locked, unlocked and Shift drag, accessible gear and hit area at smallest and largest supported scales.

### 18 · CV · Route and diagnostic prompts

**Prove · [M1](todo.md#m1) → [M6](todo.md#m6)** · Fixture UX18 · Tasks M1s, M6a, M6b · Native dialog · 5–9 host hours · [Core:29][r18a]

/cvn preview prompt and /cvn log clear → Cancel. Compare a real one-destination route with a map-versus-distance choice if available. A family of StaticPopup dialogs serves samples, clear-log and two- or three-way navigation.

**Pass** · Use NewConfirmation for eligible two-way choices. Verify one question and correct destination. While A is pending, open B for another owner. Explicitly defer B or settle A as cancelled before showing B. A displaced request receives one non-approval result. Reject stale clicks and perform zero writes on cancellation. Keep alternatives explicit even if a native three-way prompt remains.

### 19 · DDT · Clear diagnostic history

**Prove · [M1](todo.md#m1) → [M6](todo.md#m6)** · Fixture UX19 · Tasks M1s, M6a · Native dialog · 2–4 host hours · [Core/Slash:36][r19a] · [Intercepts/Adapter:524][r19b] · [Options/Options:2045][r19c]

/ddt log clear → Cancel. Compare the Settings debug action. Avoid the separate /ddt clear shortcut. The command builds a native popup through Adapter.ShowDialog. Settings already opens shared confirmation for eligible actions.

**Pass** · Use NewConfirmation for the command and settings path. Cancel, Escape and stale approval preserve diagnostics. One accepted action clears the authorized scope only.

### 20 · DDT · Trainer explanation and banner

**Prove · [M2](todo.md#m2) → [M6](todo.md#m6)** · Fixture UX20 · Tasks M2d, M6c, M6d · Custom · 5–9 host hours · [UI/InfoBubble:16][r20a] · [UI/AlertBanner:53][r20b] · [UI/Badge:29][r20c]

/ddt preview explanation, /ddt preview warning and /ddt preview mark. Inspect a trainer row’s information button and pinned explanation. A hand-built information button and pinned text panel coexist with NewPanel. The banner uses NewStatus plus its own detail text and timing. Marks use shared overlay support.

**Pass** · Combine a quiet action, anchored panel, status and overlay. Preserve tier meaning, trainer anchors, tooltip lifetime and any real pinned explanation when the demo ends.

### 21 · DDT · Class search, item entry and toast preview

**Extend · [M4](todo.md#m4) → [M6](todo.md#m6)** · Fixture UX21 · Tasks M4c, M6c · Widget internals · 4–8 host hours · [Options/Options:2149][r21a] · [Options/ClassLedger:203][r21b] · [Intercepts/Adapter:544][r21c] · [UI/Toast:259][r21d]

/ddt settings classes → search and clear. Shift-click an item link into the relevant item field. Preview a toast during a real notification. The addon reaches through form rows to the edit box, clears search focus via inputs.value and queries a queue’s first row to detect visibility.

**Pass** · Move focus and insert one item link without indexing controls. Prevent the demonstration from replacing an active notice using supported state or a host token.

### 22 · CT · Choose categories and tracker shell

**Prove · [M2](todo.md#m2) → [M4](todo.md#m4)** · Fixture UX22 · Tasks M2e, M4a, M4b · Custom · 5–9 host hours · [UI/Card:465][r22a] · [UI/Picker:54][r22b] · [UI/Tracker:79][r22c]

/ct → Choose categories with a plan loaded. Scroll a long selection, then compare the Categories window. Both windows still construct native shells and close controls. Shared panels, checks and scrolling are active. Manual paginated rows remain on fallback.

**Pass** · Compose checks and scrolling inside the shared shell. Keep selected categories through reorder, resize and paging. Close only the active layer.

### 23 · ST · Background and selection cues

**Extend · [M2](todo.md#m2) → [M5](todo.md#m5)** · Fixture UX23 · Tasks M2b, M2c, M5d · Widget internals · 5–9 host hours · [UI/Settings:1803][r23a] · [UI/Widgets:69][r23b] · [UI/LogWindow:292][r23c]

/st settings → Appearance → test a black background at 0% and 100%. Compare a focused control, selected item and /st log. Restore values. Settings makes the shared surface transparent and paints an extra full-frame background. The button adapter also forwards clicks and enabled state through a second native button.

**Pass** · Remove dependence on an extra background and click proxy. Independently vary background, text and icon. Selection, focus and disabled reason survive on history and graph controls.

## Cleanup and fallbacks

### 24 · KT · Materials to Shopping lists

**Prove · [M4](todo.md#m4)** · Fixture UX24 · Tasks M4d · Widget internals · 2–4 host hours · [Options/Options:993][r24a]

On Forever with the shopping integration available, open Materials, type a search, inspect a row, then open Shopping lists and go Back. The host closes the internal inspector and clears the browser’s search field directly before opening an LTT drawer.

**Pass** · Suspend the collection through a documented transition. Close its inspector, return to the same filtered item and restore typing without an implicit export.

### 25 · KT · Sample tint panel

**Prove · [M6](todo.md#m6)** · Fixture UX25 · Tasks M6d, M6g · Custom · 2–3 host hours · [Core/Slash:139][r25a] · [Core/Adapter:286][r25b] · [UI/Overlay:70][r25c] · [UI/Tooltip:194][r25d]

/kt demo → look at the four-second sample, then compare a real bag mark. The isolated sample uses a hand-placed icon and caption inside a panel. The normal bag tint already uses NewIconOverlay. A raw texture remains on the older-provider path.

**Pass** · An isolated sample shares live tint behavior. Preserve bag count, icon layering and stationary Shift updates. Show protection before price in both load orders. Reject stale replies and never scan on hover. Record the native bag-provider matrix separately.

### 26 · ST · Auction House reminder and action strip

**Prove · [M2](todo.md#m2) → [M5](todo.md#m5)** · Fixture UX26 · Tasks M2e, M5e, M5f · Custom · 3–6 host hours · [UI/SellBar:13][r26a] · [UI/AHTab:281][r26b]

Open the Auction House with reminders enabled. Inspect the scan reminder and dismiss control without posting an item. The band, resize geometry and dismissal are native. Primary commands already use LTT through W.Button.

**Pass** · Reuse compact Close and action styling. The strip docks or hides safely, remembers a dismissal for the visit and cannot post an auction.

### 27 · CV · Find supplies

**Extend · [M4](todo.md#m4)** · Fixture UX27 · Tasks M4c · Widget internals · 1–3 host hours · [Shared:181][r27a]

/cvn config → Home → Find supplies. Enter an item and run the search with the field still focused. The action commits a particular child of form.rows by index.

**Pass** · Submit the current text through a supported field or form operation. Enter and click each commit once even with focus in the field.

### 28 · CV · Registry refresh and launcher glue

**Extend · [M3](todo.md#m3)** · Fixture UX28 · Tasks M3a, M3b · Registration · 2–4 host hours · [Options:13][r28a] · [Adapter:919][r28b]

Game Settings → AddOns → Closest Vendor → open each settings page and change a harmless preference. The launcher button and pages already render with LTT. The host manually registers and refreshes Ace tables and wires Blizzard categories.

**Pass** · Use one supported registration and refresh entry. Check slash access with no category API, all localized routes when present and one refresh per edit.

### 29 · ST · Game settings entry

**Prove · [M3](todo.md#m3)** · Fixture UX29 · Tasks M3b · Launcher · 1–3 host hours · [UI/Settings:1808][r29a]

Open SellThat through Game Settings → AddOns and compare /st settings. A custom Blizzard canvas launches the shared settings window. It is separate from the normal in-addon page renderers.

**Pass** · Both launch paths reach Home in one window. Preserve host aliases and targeted commands. No duplicate category at reload.

### 30 · CT · Results copy and key guard

**Extend · [M1](todo.md#m1)** · Fixture UX30 · Tasks M1d · Widget internals · 2–4 host hours · [Debug/Export:79][r30a] · [UI/Card:582][r30b]

/ct export with a completed run or /ct log → copy → Escape. Verify typing and verdict hotkeys afterwards. Read-only copy uses NewCopyWindow but an AceGUI proxy observes acquire and release to identify the active frame. This differs from the direct import editor.

**Pass** · Expose copy visibility or a close notification without a GUI proxy. Guard verdict keys until Escape or close, release once and restore the previous valid focus.

### 31 · KT · Debug report fallback

**Recover · [M1](todo.md#m1) → [M6](todo.md#m6)** · Fixture UX31 · Tasks M1d, M6e · Fallback · 2–4 host hours · [Debug/Export:12][r31a] · [UI/Overlay:91][r31b]

/kt log. In a disposable test harness fail NewCopyWindow. Compare the normal copy UI. Do not modify the installed library. The normal route hands AceGUI to LTT. On failure it manually creates an Ace frame and edit box. The older overlay is covered under the tint panel.

**Pass** · Use the shared read-only path or an explicit local recovery response. No manual Ace frame and no accidental echo of private text. Overlay fallback is covered in 25.

### 32 · DDT · Diagnostic copy and toast

**Recover · [M1](todo.md#m1) → [M3](todo.md#m3) → [M6](todo.md#m6)** · Fixture UX32 · Tasks M1d, M3a, M6c, M6e · Fallback · 3–6 host hours · [Debug/Export:264][r32a] · [UI/Toast:167][r32b] · [Options/Options:1680][r32c]

/ddt log and /ddt preview toast. Compare with controlled missing helper and renderer failure in tests. Direct AceGUI frame and multiline copy controls are fallback-only. Toast also has a native fallback. Primary routes use NewCopyWindow and NewToastQueue or NewToastStack.

**Pass** · Simulate a failed window and notification. Deliver a single useful response, preserve the warning and redaction rules and never create a second Ace editor.

### 33 · ST · Old settings and log windows

**Recover · [M1](todo.md#m1) → [M3](todo.md#m3) → [M5](todo.md#m5) → [M6](todo.md#m6)** · Fixture UX33 · Tasks M1d, M3b, M5f, M6e · Fallback · 6–12 host hours · [UI/Settings:1590][r33a] · [UI/SettingsPane:33][r33b] · [UI/LogWindow:172][r33c] · [UI/Widgets:192][r33d]

Use /st settings and /st log on the pinned build. In tests exercise a failed helper and compare the result. Fallback frame, inputs, scroll areas, history and menu paths coexist with LTT. An old settings pane has a constructor but no other caller found in the scanned runtime.

**Pass** · Demonstrate a failed helper, missing minor and retry. Keep drafts and redacted log access without a second settings frame. Verify any unused pane against both manifests before removal.

### 34 · CT · Legacy settings and lists

**Recover · [M1](todo.md#m1) → [M3](todo.md#m3) → [M4](todo.md#m4) → [M6](todo.md#m6)** · Fixture UX34 · Tasks M1d, M3b, M4b, M6e · Fallback · 4–7 host hours · [Options/Options:398][r34a] · [UI/Tracker:53][r34b] · [UI/Picker:43][r34c] · [Debug/Export:12][r34d]

Simulate an unavailable settings constructor, missing shared lists and a failed copy window separately. Repeat /ct settings, /ct tracker and /ct log. originalOpen can still open stock Ace for ordinary pages. Tracker, picker and copy retain custom controls. Profiles rejects the fallback.

**Pass** · Exercise missing shell, partial list and failed copy. Preserve recoverable actions without legacy Profiles or duplicate views. Never replace a usable page with a silent failure.

### 35 · CV · Diagnostic copy and old HUD

**Recover · [M1](todo.md#m1) → [M2](todo.md#m2) → [M4](todo.md#m4) → [M6](todo.md#m6)** · Fixture UX35 · Tasks M1d, M2d, M4b, M6e · Fallback · 3–6 host hours · [Report:13][r35a] · [Tracker:109][r35b] · [Toast:15][r35c] · [Presentation:86][r35d]

/cvn log and /cvn preview hud. Simulate an older or failed provider in a test harness. NewCopyWindow, NewTracker and NewToastStack are preferred. Local report, HUD rows and buttons are still present on degraded paths.

**Pass** · A missing helper leaves supported diagnostic and navigation recovery. An active provider never produces two report, HUD or toast surfaces.

## Native boundaries

### 36 · DDT · Three-way item purchase and resets

**Retain · [M1](todo.md#m1) → [M6](todo.md#m6)** · Fixture UX36 · Tasks M1s, M6b, M6n · Native boundary · 6–12 host hours · [UI/ConfirmPopup:44][r36a] · [Intercepts/ItemGuard:455][r36b] · [Intercepts/Resets:31][r36c] · [UI/Demo:175][r36d]

Inspect a guarded item prompt on a disposable test fixture, then Cancel. Compare /ddt preview prompt, which tests a different two-action flow. Always Allow is a separate action on an addon-defined native popup. Trainer prompts already use NewConfirmation. Reset warning paths can leave Blizzard in control.

**Pass** · Distinguish one-time acceptance from Always Allow. Cancel and dismissal do nothing. Retain native purchases and reset warnings until safe alternate semantics are independently proven.

### 37 · CV · Ammo and reagent purchase prompts

**Retain · [M1](todo.md#m1) → [M6](todo.md#m6)** · Fixture UX37 · Tasks M1s, M6a · Native boundary · 5–9 host hours · [Core:29][r37a]

Use a disposable merchant test with Ask enabled. Inspect the purchase question and Cancel. No purchase required. Native prompts are tied to merchant state and transaction callbacks. Navigation also has a distinct three-way choice.

**Pass** · Host rechecks stock, merchant identity and current request. Stale or dismissed actions never buy. Test only with inert callbacks and keep the native purchase boundary.

### 38 · ST · Minimap, Auction House tab and actions

**Retain · [M5](todo.md#m5)** · Fixture UX38 · Tasks M5f · Native boundary · 0 host hours · [UI/Minimap:75][r38a] · [UI/AHTab:102][r38b] · [UI/Overlay:30][r38c] · [Core/ActionQueue:203][r38d]

Hover the minimap launcher, inspect the Auction House tab and existing bag mark. Do not trigger a trade. These controls attach to game surfaces. The overlay uses LTT on a host-owned anchor. The action button is tied to the host workflow.

**Pass** · Reuse supported visual components around native attachment. Preserve tab lifecycle, minimap drag and host action dispatch. No trade from a sample, layout or focus change.

### 39 · CT · Secure action

**Retain · [M2](todo.md#m2) → [M4](todo.md#m4)** · Fixture UX39 · Tasks M2e, M4e · Native boundary · 0 host hours · [UI/Card:105][r39a]

Use a test step that offers a secure action. Inspect placement outside combat and during lockdown. The checklist creates a SecureActionButtonTemplate separate from ordinary commands.

**Pass** · The protected button stays host-owned. Styling, focus and layout never set secure attributes or simulate clicks. Test transition into and out of combat.

### 40 · DDT · Trainer filter and buy interception

**Retain · [M6](todo.md#m6)** · Fixture UX40 · Tasks M6n · Native boundary · 0 host hours · [Intercepts/TrainerFilter:66][r40a] · [Intercepts/Confirm:194][r40b]

Inspect the trainer filter, disabled rows and trainer warning. Cancel any prompt. These alter Blizzard-owned trainer presentation. Moving the interception layer to a generic widget risks changing protected behavior.

**Pass** · Leave row filtering, interception and purchases in the host. Adjacent standard explanations never re-enable or activate a protected control.

[r01a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Core/Slash.lua#L115
[r01b]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Debug/Export.lua#L147
[r01c]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L587
[r02a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Options/Options.lua#L430
[r02b]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L2293
[r03a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Options/Options.lua#L145
[r03b]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L1904
[r04a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Options/Options.lua#L1250
[r04b]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L4062
[r05a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Tracker.lua#L106
[r05b]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Shared.lua#L272
[r06a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Tracker.lua#L262
[r07a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Window.lua#L50
[r07b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Report.lua#L559
[r08a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Report.lua#L733
[r08b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Widgets.lua#L271
[r09a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Options/Options.lua#L1488
[r10a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Options/Options.lua#L1680
[r11a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Options/Options.lua#L500
[r12a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L58
[r13a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L331
[r14a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L434
[r14b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Preview.lua#L31
[r15a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Merchant.lua#L50
[r16a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Report.lua#L497
[r16b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Twin.lua#L37
[r16c]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Widgets.lua#L684
[r16d]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/FinanceOverview.lua#L175
[r17a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Tracker.lua#L41
[r18a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Core.lua#L29
[r19a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Core/Slash.lua#L36
[r19b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Adapter.lua#L524
[r19c]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Options/Options.lua#L2045
[r20a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/InfoBubble.lua#L16
[r20b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/AlertBanner.lua#L53
[r20c]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/Badge.lua#L29
[r21a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Options/Options.lua#L2149
[r21b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Options/ClassLedger.lua#L203
[r21c]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Adapter.lua#L544
[r21d]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/Toast.lua#L259
[r22a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L465
[r22b]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Picker.lua#L54
[r22c]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Tracker.lua#L79
[r23a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1803
[r23b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Widgets.lua#L69
[r23c]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L292
[r24a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Options/Options.lua#L993
[r25a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Core/Slash.lua#L139
[r25b]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Core/Adapter.lua#L286
[r25c]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/UI/Overlay.lua#L70
[r25d]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/UI/Tooltip.lua#L194
[r26a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/SellBar.lua#L13
[r26b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/AHTab.lua#L281
[r27a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Shared.lua#L181
[r28a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Options.lua#L13
[r28b]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Adapter.lua#L919
[r29a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1808
[r30a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Debug/Export.lua#L79
[r30b]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L582
[r31a]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/Debug/Export.lua#L12
[r31b]: https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/KeepThat/UI/Overlay.lua#L91
[r32a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Debug/Export.lua#L264
[r32b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/Toast.lua#L167
[r32c]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Options/Options.lua#L1680
[r33a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1590
[r33b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/SettingsPane.lua#L33
[r33c]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L172
[r33d]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Widgets.lua#L192
[r34a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Options/Options.lua#L398
[r34b]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Tracker.lua#L53
[r34c]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Picker.lua#L43
[r34d]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/Debug/Export.lua#L12
[r35a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Report.lua#L13
[r35b]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Tracker.lua#L109
[r35c]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Toast.lua#L15
[r35d]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Presentation.lua#L86
[r36a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/ConfirmPopup.lua#L44
[r36b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/ItemGuard.lua#L455
[r36c]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Resets.lua#L31
[r36d]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/Demo.lua#L175
[r37a]: https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Core.lua#L29
[r38a]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Minimap.lua#L75
[r38b]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/AHTab.lua#L102
[r38c]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Overlay.lua#L30
[r38d]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/Core/ActionQueue.lua#L203
[r39a]: https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L105
[r40a]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/TrainerFilter.lua#L66
[r40b]: https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Confirm.lua#L194
