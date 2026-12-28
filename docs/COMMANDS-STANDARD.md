# Commands, reports and questions standard

Every addon that uses LibThatThat follows these rules on Classic Era and WoW Forever. In this standard, `/x` stands for the short command of the addon.

## Chat

- Each chat line starts with the addon title in square brackets.

## Common commands

The **CLI** tab and `/x help` show the same text. An addon leaves out a command that it does not have. Every addon has `settings` and `help`. An addon with a problem report has `debug`, `log`, and `log clear`.

| Command | Text |
| --- | --- |
| `/x settings <page>` | `Open a settings page.` |
| `/x status` | `Show the current settings.` |
| `/x get <key>` | `Read a setting.` |
| `/x set <key> <value>` | `Change a setting.` |
| `/x demo` | The addon's own text. |
| `/x debug on` | `Start recording. Use /x debug off to stop.` |
| `/x log` | `Open the debug report.` |
| `/x log clear` | `Ask to clear the recording.` |
| `/x help` | `List every command.` |

- Put the addon's own commands first. Put the common commands next, in the order of the table. Put topic help last.
- `/x help` prints one line for each entry of the **CLI** tab, with the command and its text.
- An addon with many commands keeps the less common ones in topic help. `/x help <topic>` prints them, and the topic is one of the last entries of the **CLI** tab. No command goes away.

## Replies

Use these exact chat replies:

| Case | Reply |
| --- | --- |
| Unknown command | `Unknown command. Type /x help.` |
| Unknown setting | `Unknown setting. Type /x help.` |
| `/x debug on` | `Debug recording is on. Type /x log to see the report.` |
| `/x debug off` | `Debug recording is off.` |
| After the player clears the recording | `Recording cleared.` |

## Debug report

- The report window has the title `<Addon> debug report` and the line `Press Ctrl+A to select everything, then Ctrl+C to copy.`
- An addon can show its own log window first. Its copy window follows this rule.

## Clear question

Use these exact texts when the addon asks to clear the recording:

| Part | Text |
| --- | --- |
| Title | `Clear the recording?` |
| Confirm button | `Clear recording` |
| Cancel button | `Cancel` |

- The summary says in one or two sentences what goes away and what stays.
- Every other question of the addon names the action on its confirm button and has the button `Cancel`.

## Theme

- Every window, question, and report of the addon passes the style of its theme (`themes.Style()`). All of them change with the theme.

## Check it

- Run `make acceptance`. It runs these commands in every addon on both clients.
- `tests/acceptance/standard/Commands.lua` has the rules.
- Planted faults in `tests/acceptance/standard/Fixture.lua` prove the check.
