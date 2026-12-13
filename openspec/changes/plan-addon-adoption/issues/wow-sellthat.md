# Integrate LibThatThat while retaining SellThat’s settings and trading workflows

Reference snapshot 6cde7cd under SellThat/. Preserve the existing visual reference and trading logic. Exclude prototypes and companion code.

- [ ] Keep UI/Settings.lua and UI/SettingsPane.lua as the settings reference. Retain descriptive buttons for consequential decisions and offer optional separate background and text opacity. Check UI/Preview.lua against actual views.
- [ ] Review UI/Window.lua, UI/View.lua, UI/Rows.lua and UI/Report.lua. Keep Today task-oriented, use split list and inspector, label result rows and show price history as line plus range. Keep UI/SellBar.lua compact and lead UI/Minimap.lua tooltips with status.
- [ ] Add a copy snapshot to UI/LogWindow.lua. Preserve /st log live refresh, scroll position, appearance and clear behavior. Verify the snapshot stays stable during refresh.
- [ ] Load via embeds.xml. Run make check check-policy and native tests. Preserve trading holdouts, fees, price calculations and auction actions. Compare screenshots and results on the same fixture before and after.

## Shared implementation contract
- [ ] Use an addon-local OpenSpec change. Recheck paths against current HEAD. Reference the approved preview.html in the tracker. Keep profiles, localizations, SavedVariables, commands, integrations and existing gameplay intact.
- [ ] Use a SellThat-style tree and pane, neutral title and secondary text, gold section labels, visible scope, charcoal panels, 80% black surface default, fine edges and 8-unit spacing. Keep saved opacity values. Use large selectable buttons only for key decisions, with outcome descriptions and a clear selected edge. Keep simple controls compact. Place preview by its action and move controls below the surface. Include lock and reset help.
- [ ] Wait for the approved release pin before embedding. Record tag, full commit, license and file SHA-256 values. Reject drift in CI. Load the existing LibStub once, then LibThatThat-1.0 before its callers. Bundle everything needed for independent install. Use ApplySurface, NewMove and NewCopyWindow where applicable. Settings layout stays host-owned. Handle missing or outdated helpers safely. No new standalone dependency.
- [ ] Show addon version and LibThatThat embedded version, active version and status directly on About. Add expandable **Library versions** with a row per Ace3 module actually used, including nested modules. Show embedded and active minors, status and known source revision for each. Include the same information with full known pins in diagnostics.
- [ ] Generate embedded metadata from packaged files. Query LibStub:GetLibrary(major, true) on each open/export. Distinguish missing, older, matching and newer active versions. Show unknown for unavailable provenance. Never attribute the embedded SHA to a different active build. Test reopening after a later load, with both load orders and with a missing module.

## Evidence and rollback
- [ ] Run native regression and packaging checks, strict OpenSpec validation and existing CheckThat offline tests when available. Record skipped coverage. Leave CheckThat sources untouched. Add independent Conftest/Rego holdouts using package and runtime observations. Demonstrate rejection of wrong pins, missing version fields and an active version incorrectly copied from the embed.
- [ ] Verify Vanilla and Camelot alone and with mixed embeds. Capture real fixture data, About and matching redacted report, keyboard and mouse behavior, UI scales and long localized labels. Report host lines changed separately from vendored bytes and measured overhead. Distinguish offline evidence from live checks.
- [ ] Release independently with a distinct addon version and changelog. Test restoring the previous package and pin with unchanged profiles. Reload with and without other providers since a newer active minor may remain.
