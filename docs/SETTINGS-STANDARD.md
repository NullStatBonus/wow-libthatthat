# Settings standard

Every addon that uses LibThatThat settings follows these rules. Each rule applies across Classic Era and WoW Forever.

## Window

- Call `NewSettingsWindow` without `width` and `height`. LTT opens the window at `940 × 620`. Do not pass another size.
- Pass `formLayout = {headings = "rule", actions = "flow", maxWidth = 600}`. It gives every page the same section lines, gaps, button rows and width.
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

- Build pages with `NewFormPage`, `NewTabbedPage`, or `NewForm`.
- LTT sets the left edge, the widths, and the gaps: `8` between rows and `24` before a section heading. Do not add your own offsets, indents, or gaps.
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
| Size | `scale` | `50`–`200%` |
| Background color | `color` | Color picker |
| Background opacity | `opacity` | `0`–`100%` |
| Text opacity | `textOpacity` | `0`–`100%` (`20`–`100%` on the Theme tab so a window stays readable) |
| Icon opacity | `iconOpacity` | `0`–`100%` |
| Lock position | `locked` | Check box |

- Always keep the order of this table.
- Each slider moves in steps of `5` and has a number box.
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
- When the addon has several samples, put a choice named **Example** above **Show sample**.

## On and off

- Use a check box (`kind = "check"`).
- Do not mix check boxes with switches (`look = "switch"`) on settings pages.

## Numbers

- Use a slider with a number box (`kind = "range"`, `exact = true`) when the range is short enough to drag. Otherwise use a number box.
- Put the unit in `unit`, not in the row title.

## Notices

- Use the word **notice** for a message on the screen.
- **Home** has the heading **Notices** with the check box **Show notices on screen** in every addon that sends notices. An addon whose whole purpose is notices can leave it out.
- The two styles are:
  - **Toast** — help: `"A small notice in a group."`
  - **Warning** — help: `"A large message in the center."`

## Sound tab

- Use `NewSoundPicker` with its own texts: **Sound cue**, **Volume channel**, and **Play**.

## Advanced

The problem report has three sections with these texts:

| Section | Control | Text |
| --- | --- | --- |
| **Recording** | Check box | Enable debug recording |
| **Debug report** | Button | Show debug report |
| **Clear** | Button | Clear recording |

When **Advanced** has tabs, this is the last tab, named **Debug**.

## Integration pages

1. First, a `NewStatus` bar with title **Status** and one of **Available**, **Not installed**, or **Turned off**.
2. Next, the check box **Enable \<addon\>**.

## About

Use two tabs: **About** and **CLI**.

- **About** has:
  - `<Addon> · Version <x>`
  - **Getting started**
  - **Libraries** — help: `"Compare the included versions with the ones loaded for this session."`
- **CLI** has:
  - **Commands** — help: `"Enter commands in chat. Replace text in angle brackets with your own value."`
  - **Find the right command** — help: `"Use topic help for more options and examples."` (when the addon has topic help)

## Starting look

- A new player, a new profile, and a reset start with the **Classic** theme and `100%` for size and each opacity.
- An update never changes the look that a player already has.
- Offer another look, such as **Black**, as a choice in the theme list.

## Allowed differences

Addons may add their own feature pages, own rows, extra header actions such as **Undo**, and own surfaces. Their controls follow the rules above. An addon that saves nothing per profile has no **Profiles** page.

## Check it

- Open each page on Classic Era and WoW Forever.
- Compare each page against this standard.
- Run `make acceptance`, which compares the settings pages of all addons.
