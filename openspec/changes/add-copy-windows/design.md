## Context
KeepThat, Closest Vendor, Don’t Do That and CheckThat already use AceGUI. SellThat owns a refreshable log. The host provides its GUI, translated strings, immutable content and fallback.

## Goals / Non-Goals
One reusable copy surface per controller. Preserve reports verbatim and never collect, persist, clear or send data. Keep configuration in each addon.

## Decisions
Use the supplied AceGUI Frame with scrollable MultiLineEditBox for reports and EditBox for short values. Scope temporary scripts to the widget lease. Release the frame and its children once even on reentrant hide. Fail explicitly so each host can use its own fallback. Test real prior registration and independent controllers. Preview SellThat’s dark sidebar, warm selected edge and help hierarchy. Reserve large buttons for decisions with meaningful tradeoffs.

## Risks / Trade-offs
AceGUI pools widgets. Restore scripts and remove payloads before release. A host without compatible Ace widgets keeps its current route. Verify real client selection, resize and keyboard handling before pilots.

## Migration Plan
Pilot KeepThat first after separate approval. Keep CheckThat verification independent until last.
