## Decisions
Create one UIPanelCloseButton per window and expose view.close. Route clicks to view.Close. Keep Blizzard textures and sizing. Dismiss only tooltips owned by the button. Preserve header action spacing and the existing keyboard handler.

## Navigation
Normalize page IDs once without sorting the caller's list. Require home for standalone windows, and return a construction error so the original opener remains available if missing. Respect localized Addon headings, optional Advanced and hosts without profiles. Keep legacy fixed panes usable with their existing IDs.
