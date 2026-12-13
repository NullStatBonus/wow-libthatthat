# Retrofit Closest Vendor settings, tracker and vendor selection

Reference snapshot 00b75ff under ClosestVendor/. Preserve discovery, ranking, routing, triggers and saved waypoint preferences.

- [ ] In Options.lua put labels above controls and use descriptive cards for key notification choices. Prefer compact toasts while respecting existing profiles. In Toast.lua wrap long messages in place.
- [ ] In Status.lua and Tracker.lua align values in 18-unit rows. Keep an accessible right-arrow button beside every line with alternative vendors, including long names. Verify that it opens alternatives for that exact row and that cancelling leaves the destination unchanged. Use explicit waypoint actions.
- [ ] Review Move.lua and Presentation.lua for shared positioning and appearance. In Report.lua adapt only the Ace copy path for /cvn log. Preserve Log.lua retention, diagnostic-only clearing, native and chat fallback.
- [ ] Add the embed directly to both client TOCs. Run make test-lua test-py check. Capture multi-vendor selection, long translated text, waypoint cancellation and no-provider operation.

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
