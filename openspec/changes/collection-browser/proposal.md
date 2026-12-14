## Why
KeepThat Materials needs a shared presentation for profession browsing and item inspection. Issue #6 reports a visual break when settings enters the stock tree or opens a separate detail window.

## What Changes
Implement the three approved alternatives with a shared switcher. Tree is the default. A pairs a profession tree with a persistent inspector. B organizes materials by profession with sortable quantities and inline marking. C uses an icon gallery with a movable inspector. All three keep separate profession paths for shared items, independent category marks, query and stock completeness. Keep the detached detail renderer reusable across views.

## Impact
KeepThat owns classification, amounts, inventory, saved preferences and actions. Preserve the current AceConfig tree as fallback. Verify an isolated pilot on Era and Forever before adoption. Keep mockups and comparison captures local.
