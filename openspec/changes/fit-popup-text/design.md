## Context

`NewWindow` measures the heading, translated actions and status before invoking its render callback. The fourth argument already supplies the remaining viewport height. Reuse that measurement.

## Goals and non-goals

Use all available height while preserving one scroll owner for text, a reachable footer and the existing host callbacks. Preserve unconstrained inline history and the default paste height. Keep the native and AceGUI paths separate.

## Decisions

- Forward the viewport height from native copy to `Refresh(width, reason, available)`. For growing history, this height is a floor. Long content continues through the window's scrollbar.
- For a bounded editor, reserve validation and measured buttons first. Keep at least 48 pixels for text. The enclosing window can scroll if the whole control no longer fits.
- Keep the current height across typing. Recompute on refresh. A call without a height restores the configured layout.
- Test geometry and interaction in both clients. Rego can check the pin but cannot infer the visible region from a version number. Retain the existing provenance gates.

## Risks

Old builds of minor 17 ignore a third argument. LibStub keeps the first equal minor it sees. Keep the previous complete addon packages for rollback, coordinate the verified digest and restart with only one build of minor 17 installed. Native font, caret and selection behavior need owner validation.
