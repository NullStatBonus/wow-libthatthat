## Context

Multiple addons share a LibStub table and may load in either order. Hosts own their content and actions.

## Decisions

Use one group per host frame. Observe geometry through anchored child frames and size callbacks. Reserve horizontal space in registration order. If windows cannot share the screen, show a single window with a switch control. Suppress windows that cannot fit beside the host. Retry on layout changes.

Use the existing action row and normal WoW frames. A companion is created once and reused across visits. Closing it dismisses it for the current visit. Parent visibility controls its children.

## Risks

Other addons drawing unmanaged windows do not participate. Full-screen hosts can leave no free edge. Native UI scale and protected frame interactions require live checks.
