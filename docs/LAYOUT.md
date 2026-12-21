# Layout checks for addon authors

Use the available space for what the player reads or edits. Give commands enough room for their labels. Start from the [UX contract](UX-CONTRACT.md) and [audit](ADOPTION.md#start-with-an-audit) before changing a screen.

## Choose by role

| Player task | Use | Check on the assembled page |
| --- | --- | --- |
| Change page | `NewSettingsWindow` | The shell owns the heading. Below 580 wide or 410 high the selected page in the picker serves as the heading. Keep the description and real section labels. |
| Change a short value | `NewFieldRow` with `choice`, or `compact=true` for `number` and `money` | Choices are compact by default, including registered selects. Fields share a right edge and stack below 400 units. Number, choice and money controls use up to 80, 228 and 228 units. |
| Navigate a report | `NewList(parent,{navigation=true,selected=readPage,select=openPage})` | Render `{id,title,detail,tip}` rows. Fixed 51-unit rows with 4-unit gaps keep five destinations within 271 units. Full clipped text appears on hover or focus. Keep custom measurement, icons and extra columns on ordinary lists. |
| View diagnostics | `NewFeaturePage({},pins,strings)` | Supply both `strings.copyTitle` and `strings.onCopy`. The disclosure shows library details. The action copies the host's approved snapshot. The renderer returns height and the copy control. `NewAbout` supports the same options and `Refresh(width)`. |
| Run a command | `NewForm`, registered execute, `NewWindow` or native `NewCopyWindow` | Actions fit their labels by default. Groups wrap to fit. [Form layout options](SETTINGS.md#form-presentation) control alignment and flow. Use full-width rows for actual list entries. |
| Audition a sound | `NewSoundPicker` | Name the cue and volume channel. Place Play beside the cue when it fits. Put visual examples with the appearance controls. |
| Read or paste text | [Fill a popup](GALLERY-TEXT.md#fill-a-popup) | Subtract preceding content from available height. A short editor reaches the instructions. A long report has one scrolling region. Resizing preserves draft, focus and selection. |

Compact field widths require at least 174 units for money or 64 for a short number or choice, plus 56 for a unit and 62 for reset when present. `Layout` returns `nil,"width"` for insufficient space. The ordinary field layout keeps its reserved slots. Avoid per-row resets unless a player task needs one.

## Test the capability

Test the requested rendering, available space, activation, accessibility and state isolation. A library case can ask for an underlined tab and verify that exactly one tab is active. Which sections belong in a menu, which colors mean success, and which players use a particular route are addon decisions. Keep those assertions in the consuming project.

`NewConfirmation` accepts `reasonFirst=true` on a request. The reason then precedes an optional summary. Omit the flag for the usual summary-first order. `NewNotificationPreview` accepts additional `actions={{title=label, run=handler}}` alongside Preview. Supply a stable `scope()` for actions that can change owners.

## Turn a finding into a test

Check the visible button, its click target and its open menu at 340, 580 and 940 units. A short command should stay near its text width plus padding. Keep ordinary dropdowns at or below 228 units. Keep extra space available to descriptions, inputs and content. The `command-fit`, `sound-fit` and `trigger-fit` cases enforce these defaults on each client.

1. Capture the smallest failing interaction on Era and Forever before changing Lua. Save the selected route, data, window size, UI scale and expected result. Use synthetic values. Keep private images local.
2. Test the actual controller. Resize in both directions. Check one below and at each applicable breakpoint, then repeat with a long translation, a blank value and populated data. Assert visible text, bounds, keyboard or click behavior and write count.
3. In the addon, repeat the flow through its real entry point. Check that the page body does not repeat the shell title. A shared field test cannot tell when a host uses a full-page feature card for one command. Include open, cancel and return.
4. Review raw before and after images. Label placeholder art and missing fonts. Missing native art, approximate font metrics and unverified focus require separate evidence. Keep intentional full-width rows and style choices in visual review. Review an interactive HTML comparison before changing a visual baseline.

## What blocks merging

`make test-ct` loads the library through both direct and XML installs. [CheckThat](../tests/checkthat.py) rejects failed or skipped runs. [Rego](../policy/layout.rego) compares the passing `layout/` case IDs per client with the reviewed set. A missing or duplicate case fails even when the total test count stays constant. [Negative controls](../policy/layout_test.rego) check malformed and incomplete evidence.

Run `make check-policy` when changing the gate. Add a stable case ID to the reviewed set alongside its regression. Keep ordinary assertions in Lua. Only promote a screenshot warning to a blocking test after reproducing it with reliable geometry or interaction data. Consumer checkouts stay in the manual workflow. Live font rendering, tooltip layering and hardware actions remain owner checks.
