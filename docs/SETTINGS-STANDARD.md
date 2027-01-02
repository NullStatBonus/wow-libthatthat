# Settings standard

Every addon that uses LibThatThat settings follows these rules. Each rule applies across Classic Era and WoW Forever.

## Window

- Call `NewSettingsWindow` without `width` and `height`. LTT opens the window at `940 × 620`. Do not pass another size.
- Pass `formLayout = {headings = "rule", actions = "flow", maxWidth = 600}`. It gives every page the same section lines, gaps, button rows and width.
- Pass the addon icon as `icon`. Pass the same icon as `icon` to `RegisterNotices`.
- Show the addon icon, the addon title, and, when the addon has profiles, `Profile: <name>`.

## Sidebar headings

Show sidebar headings in this order:

| Heading | Pages | When shown |
| --- | --- | --- |
| **Setup** | Home and the feature pages | Always |
| **Integrations** | One page for each other addon | Only when the addon has at least one integration |
| **Display** | Appearance | Always |
| **Addon** | Advanced, Profiles, About | Always |

Always show **Setup**, **Display**, and **Addon**, even for a short page list. Appearance pages never live in **Setup**, and feature pages never live in **Display**.

## Page line

- Every page passes `help`: one sentence, at most 100 characters, that says what the player can do on the page.
- The page body never repeats the page title or that line.

## Layout

- Build pages with `NewFormPage`, `NewTabbedPage`, or `NewForm`. Each page has one form.
- Rows are `600` wide on every page and tab. `NewFormPage` sets this width itself. A tab that draws its own content gets the full body width. Pass `math.min(width, 600)` to `NewForm` and `NewAbout`.
- LTT sets the left edge, the widths, and the gaps: `8` between rows and `24` before a section heading. Do not add your own offsets, indents, or gaps.
- A row that the addon draws itself starts at the same left edge as LTT rows. Its height is the height of what it shows.
- With this `formLayout` every heading gets a line and a gap of `24`. Do not set `rule` on single headings.
- Text below a heading is a `description` of one or two sentences.
- Text for one row is its `help` of one sentence.

## Appearance tabs

Show Appearance tabs in this order:

1. **Theme**
2. **Notices**
3. The addon's own surfaces (for example **Tracker** or **Status window**)
4. **Sound**

An addon that plays a sound always has the **Sound** tab. Sound settings live only there.

## Size and look

Use `lib.NewLookSettings` for each own surface. The **Theme** and **Notices** tabs use the same rows.

| Name | Field | Limits |
| --- | --- | --- |
| Show at once | `rows` | `1`–`20` |
| Stack direction | `grow` | By position / Up / Down |
| Size | `scale` | `25`–`250%` |
| Background color | `color` | Color picker |
| Background opacity | `opacity` | `0`–`100%` |
| Text opacity | `textOpacity` | `0`–`100%` (`20`–`100%` on the Theme tab so a window stays readable) |
| Icon opacity | `iconOpacity` | `0`–`100%` |
| Lock position | `locked` | Check box |

- Always keep the order of this table.
- `NewLookSettings` also sets the names from translations. The English text must stay the text in this table.
- An **Appearance** tab is the suggested place for a surface's look, though any page except **Theme** or **Notices** is allowed.
- Percent sliders move in steps of `5`. **Show at once** moves in steps of `1`. Each slider has a number box.
- A size setting for an addon's own tracker, card, or panel also goes from `25` to `250%`.
- When a window would not fit the screen at a large size, LTT reduces its frame size (never below its smallest size) so its content still grows. Its old frame size returns at a smaller setting.
- Never use `Scale`, `Text and icon opacity`, `Background`, or `Text` for these rows.

## Buttons

Use these fixed button names and positions:

| Button | Position |
| --- | --- |
| **Show sample** | Above the settings |
| **Move** | Below the settings, first |
| **Reset position** | Below the settings, second |
| **Default look** | Below the settings, third |

- Never use `Preview`, `Show a sample`, `Move preview`, or `Move on screen`.
- When the addon has several samples, put a choice named **Example** directly above **Show sample**.

## On and off

- Use a check box (`kind = "check"`).
- Do not mix check boxes with switches (`look = "switch"`) on settings pages.

## Numbers

- Use a slider with a number box (`kind = "range"`, `exact = true`) when the range is short enough to drag. Otherwise use a number box.
- Put the unit in `unit`, not in the row title.

## Notices

- Use the word **notice** for a message on the screen. **Toast** is only the name of the small style. Settings text says **notice**, not **toast**.
- **Home** has the heading **Notices** with the check box **Show notices on screen** in every addon that sends notices. An addon whose whole purpose is notices can leave it out.
- The two styles are:
  - **Toast** — help: `"A small notice in a group."`
  - **Warning** — help: `"A large message in the center."`

## Minimap button

- When the addon has a minimap button, **Home** has the check box **Show the minimap button**.
- Use this name and place only.
- See [Minimap button (LibDataBroker and LibDBIcon)](LAUNCHERS.md#minimap-button-libdatabroker-and-libdbicon) for wiring the button to an LTT window.

## Sound tab

- Use `NewSoundPicker` with its own texts: **Sound cue**, **Volume channel**, and **Play**.

## Advanced

The problem report has three sections with these texts:

| Section | Control | Text |
| --- | --- | --- |
| **Recording** | Check box | Enable debug recording |
| **Debug report** | Button | Show debug report |
| **Clear** | Button | Clear recording |

When **Advanced** has tabs, this is the last tab, named **Debug**. An addon without a problem report leaves these three sections out.

## Integration pages

1. First, a `NewStatus` bar with title **Status** and one of **Available**, **Not installed**, or **Turned off**.
2. Next, the check box **Enable \<addon\>**.

The title of the check box uses the title of the page. An addon that only supplies data has no check box.

## About

Use two tabs: **About** and **CLI**.

- **About** has:
  - `<Addon> · Version <x>`
  - **Getting started**
  - **Libraries** — help: `"Compare the included versions with the ones loaded for this session."`
- **CLI** has:
  - **Commands** — help: `"Enter commands in chat. Replace text in angle brackets with your own value."`
  - **Find the right command** — help: `"Use topic help for more options and examples."`

**Find the right command** shows only when the addon has topic help.

## Starting look

- A new player, a new profile, and a reset start with the **Classic** theme and `100%` for size and each opacity.
- An update never changes the look that a player already has.
- Offer another look, such as **Black**, as a choice in the theme list.

## Allowed differences

Addons may add their own feature pages, own rows, extra header actions such as **Undo**, and own surfaces. Their controls follow the rules above. An addon that saves nothing per profile has no **Profiles** page.

List each accepted difference in `tests/acceptance/addons.json`. These entries take a reason as their text:

- `custom` — a page with its own layout, such as a list with details.
- `enable` — a page without the usual check box.
- `looks` — a look block on another page.
- `plain` — an own tab without a look block.
- `noticesOnly` — an addon whose whole purpose is notices.
- `noReport` — an addon without a problem report.

These entries tell the check what the addon has:

- `"notices": false` — an addon that sends no notices.
- `"minimap": true` — an addon with a minimap button.
- `"topicHelp": true` — the **CLI** tab lists topic help commands.
- `"integration": true` — a page that belongs to another addon.
- `logWindow` — the button that opens the copy window in the addon's own log window.
- `command` — the short command when settings opens with another one.
- `commands` — every row of the **CLI** tab in order.
- `overview` — one page for all integrations on Classic Era, with a reason.

## Check it

- Open each page on Classic Era and WoW Forever.
- Compare each page against this standard.
- Run `make acceptance`. It opens every page and tab of every addon on both clients. It compares each one with this standard.
- For each addon, `make acceptance` also checks:
  - Every check box in settings changes when the player clicks it. It keeps that state after a reload.
  - A theme for all compatible addons reaches every window.
  - Notices are the same in all addons.
  - Windows follow the [Windows standard](WINDOWS-STANDARD.md).
- `tests/acceptance/standard` has the rules.
- Planted faults prove the check first. Each new rule needs a planted fault in `Fixture.lua` and its test.
- `tests/acceptance/addons.json` names the pages and tabs of each addon. Add every new page there.

See also [Commands, reports and questions standard](COMMANDS-STANDARD.md).
