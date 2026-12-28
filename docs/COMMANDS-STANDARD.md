# Commands, reports and questions standard

Every addon that uses LibThatThat follows these rules on Classic Era and WoW Forever. In this standard, `/x` stands for the short command of the addon.

## Chat

- Write each chat line with `lib.FormatChatLine`. It puts the addon title in square brackets first.
- Never put a value in chat that the player did not ask for.

## Command list (CLI tab)

Show commands in the **CLI** tab in this order:

| Command | Text |
| --- | --- |
| `/x` | The addon's own text. Always the first row. |
| Own commands | The addon's own texts, before the common commands. |
| `/x settings <page>` | `Open a settings page.` |
| `/x status` | `Show the current state.` |
| `/x get <key>` | `Read one setting, or list them all.` |
| `/x set <key> <value>` | `Change a setting.` |
| `/x demo` | The addon's own text. |
| `/x preview <name>` | `Show one sample.` |
| `/x debug <on/off>` | `Start or stop recording.` |
| `/x log` | `Open the debug report.` |
| `/x log clear` | `Ask to clear the recording.` |
| `/x testsettings <on/off>` | `Use default settings for a test.` |
| `/x help` | `List the commands.` |
| `/x help <topic>` | The addon's own text. One row for each topic, always last. |

- Every addon has `/x`, `settings`, and `help`.
- An addon with `get` also has `set`.
- An addon with a problem report has `debug`, `log`, and `log clear`.
- Leave out the other rows when the addon does not have them.
- Each text is one sentence of at most 60 characters.
- Keep at most 14 rows before the topic rows. Put the rest in topic help.
- No command goes away. Other spellings keep working and need no row.
- List all rows in `"commands"` in `tests/acceptance/addons.json`, so no command is lost by accident.

## What the commands do

- `/x settings` opens **Home**. `/x settings <page>` opens the page with that id, such as `home`, `appearance`, `advanced`, or `about`. Older page names keep working.
- `/x help` prints each row of the **CLI** tab as the command, two spaces, and the text. `/x help <topic>` prints the commands of the topic.
- `/x get` prints one line `key = value` for each setting. `/x get <key>` prints that line. `/x set <key> <value>` changes the setting and prints the same line. When the addon shares its notice look with other addons, `/x set` of a notice setting prints a second line: `All compatible addons use this value for their notices.` `/x get` prints one line. A value that does not fit gets one line that starts with `Wrong value.` and names the values that fit.
- `/x status` says what the addon does now, in a few lines.
- A known command without its value prints the help of its topic or how to use it.

## Replies

Use these exact chat replies:

| Case | Reply |
| --- | --- |
| Unknown command | `Unknown command. Type /x help.` |
| Unknown setting | `Unknown setting. Type /x get.` |
| Unknown page | `Unknown page. Pages:` followed by the page ids. |
| `/x debug on` | `Debug recording is on. Type /x log to see the report.` |
| `/x debug off` | `Debug recording is off.` |
| After the player clears | `Recording cleared.` |

- An addon that rests, for example below a level, can say why in one line for its own commands.
- Say that something worked only when it did.
- When something fails, say what failed and what to do.

## Debug report

- The report window has the title `<Addon> debug report` and the line `Press Ctrl+A to select everything, then Ctrl+C to copy.`
- The report is never empty.
- `/x log` and the button **Show debug report** open the same report.
- An addon can show its own log window first. Its copy window follows this rule.

## Clear question

Use these exact texts when the addon asks to clear the recording:

| Part | Text |
| --- | --- |
| Title | `Clear the recording?` |
| Confirm button | `Clear recording` |
| Cancel button | `Cancel` |

- The summary says in one or two sentences what goes away and what stays.
- `/x log clear` and the button **Clear recording** always ask, also when the recording is empty.
- **Clear recording** removes only the recording.
- Every other deletion has its own button name and its own question.
- No command deletes without a question.
- After **Cancel**, the addon says nothing and keeps everything.

## Other questions

- The confirm button names the action, such as `Buy` or `Navigate`.
- Do not use `OK`, `Yes`, `Accept`, `Confirm`, or `Continue`.
- The other button is `Cancel`.
- A question with several named choices needs only `Cancel` beside them.

## Theme

- Every window, question, and report follows the addon's theme.
- Pass `themes.Style()`, or make it inside a window that has it.
- Do not pass `rgb`.
- A dialog of the game is exempt.

## Check it

- Run `make acceptance`. It runs the commands in every addon on both clients.
- `tests/acceptance/standard/Commands.lua` has the rules.
- Planted faults in `tests/acceptance/standard/Fixture.lua` prove them.
- The check cannot see if the recording really stops or if clearing keeps other data. Test that in the addon.
