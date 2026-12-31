# Cross-addon communication checks

[Player experience v1](UX-CONTRACT.md) · [Roadmap #42](https://github.com/NullStatBonus/wow-libthatthat/issues/42) · [Chat #43](https://github.com/NullStatBonus/wow-libthatthat/issues/43) · [Merchant and auction #44](https://github.com/NullStatBonus/wow-libthatthat/issues/44)

These checks record **what the pinned addons do today**. A green build includes exact reproductions of three host defects. It does not certify a safe purchase or sale. Each reproduction has its own assertions, issue number and count in the job summary. A new failure, wrong amount, vanished reproduction, skipped case or missing plan fails the build.

[Shared logger and log commands](LOGGING.md) · [Level and storage contracts](LOGGING.md#dot-call-reference)

## Local chat API

`lib.FormatChatLine(title, ...)` is available in **LibThatThat-1.0 minor 12**. It returns one string or `nil, reason`. It never prints, sends messages, records history, installs hooks or registers commands. Pass the localized display name without brackets. Every result uses one `[Addon]` prefix. A string title gets mint brackets. For an addon-specific color, pass `{title = L["SellThat"], color = "eebe6a"}` as the first argument. Use exactly six hex digits without a leading hash. Use `color = false` to inherit the chat color. Color ends at the closing bracket. Style overrides and malformed colors fail with `style` or `color`. Use local dispatch that does not add a second title.

```lua
local function reply(...)
    local lib, why = ns.LTTProvider(12, "FormatChatLine")
    if not lib then return nil, why end
    local line, reason = lib.FormatChatLine(L["SellThat"], ...)
    if not line then return nil, reason end
    DEFAULT_CHAT_FRAME:AddMessage(line)
    return true
end

reply(L["No items selected."])
-- itemLink is a complete hyperlink from a trusted game API.
reply(L["Selected 20 × "], {link = itemLink})
```

- Pass raw strings. The formatter escapes every literal pipe once. Supply spaces, punctuation, translations and formatted numbers in the host. Avoid pre-escaping and avoid echoing pasted commands.
- Pass a trusted game hyperlink in a separate `{link = ...}` segment. A bare `|Htype:payload|h[label]|h` or the same link wrapped in `|cAARRGGBB…|r` is preserved byte for byte. Structural validation cannot establish origin, item existence or client support. Never wrap untrusted text in a link table. If game data is unavailable, use a localized plain name.
- Invalid titles, control characters, unknown segment types, malformed links and whitespace-only bodies fail atomically. Reasons are `title`, `text`, `link` and `empty`. A rejected line does not authorize printing the raw input.
- Use a fresh generated `ns.LTTProvider` lookup on each reply. If unavailable, keep the host’s prior safe output path. Route to only one sender. The host chooses message count, relevance, scope, suppression and diagnostic policy. Roll back the caller and its embed together.

[Approved browser examples](chat-preview.html) cover normal, narrow, long translated, literal, empty and malformed cases. The [disposable review addon](../samples/SharedCheck.lua) registers `/lttchat`. Its four example lines do not change debug recording, select items or change profiles. Use `/lttchat long` to check wrapping. Both `/lttchat empty` and `/lttchat invalid` should be silent. The browser simulates item inspection. Confirm the native tooltip in game.

## Run locally

Start in the LTT checkout with LuaJIT, Python 3, Git and tar. Use sibling clones with the commits below available locally. The public path never reads SellThat. The two KeepThat commits and the two CheckThat commits must be present. For review commits outside the default branch, fetch the corresponding PR refs before running locally.

| Sibling folder | Git commit | Role |
| --- | --- | --- |
| wow-checkthat | `00475281bc9532bc00636caeebf6c06720396df5` | CheckThat offline tools, main after 1.9.0 |
| wow-checkthat | `0463d7ce929e0216084e0ee798d174b4da5d78a6` | CheckThat 1.9.0 player addon |
| wow-keepthat | `08dec92c63b548aa8a171cf386e6b25487073117` | LTT minor 6, original matrix and command regression |
| wow-keepthat | `cbccea520e08671c89cc196c48b814da63c1770e` | LTT minor 11, current command, merchant and protection tests |
| wow-closest-vendor | `64f26c60fc1ddc7b4f9a605eee80a6d9e964d24b` | Public repository `NullStatBonus/wow-closestvendor` |
| wow-dontdothat | `a14f4452e103aa8e3850e0a33bdb3b87104b8d35` | Guard and confirmation callbacks |
| wow-sellthat | `8920ee9ab150303db804c6cd95b1e2a01d2bf633` | Private owner run, LTT minor 7 |

Use a separate checkout of CheckThat at the tools commit for exact CLI parity. Install its requirements into its `.venv` as in [CI](../.github/workflows/verify.yml).

```sh
export CT=../wow-checkthat/tools/ct
python3 -B tests/consumers.py --public
make test-consumers
```

Run the first command after `export` on a public checkout. The Make target includes private SellThat. To run just these checks, use `python3 -B tests/consumers.py --communications-only` with optional `--public`. Add `--require-parity` to exit unsuccessfully while any transaction defect reproduces. The [manual consumer workflow](../.github/workflows/consumers.yml) requires the exact pinned outcomes. Advance the host SHA, manual checkout, expectation and counts together. When a host fixes a defect, replace its `REPRO` case with the intended assertion and remove that expected count. Revert those edits together on rollback.

## Frozen CheckThat replay

UX-10 protects a working integration when only CheckThat changes. Run `python3 tests/ux/replay.py PATH_TO_CT_1_4 PATH_TO_CT_1_9 PATH_TO_DDT` with the exact [CI checkouts](../.github/workflows/consumers.yml). This developer check uses LuaJIT. It never opens a client, modifies another checkout or imports player data.

- The two [frozen plan strings](../tests/ux/) were compiled once using `tools/ct compile` from CheckThat v1.4.0 (`f80e05d`). Their sources are [Wayfarer](../tests/ux/wayfarer.yaml) and [DDT purchases](https://github.com/NullStatBonus/wow-dontdothat/blob/a14f4452e103aa8e3850e0a33bdb3b87104b8d35/plans/dontdothat.purchases.yaml). Replay those bytes unchanged. Preserve this baseline when adding new integrations.
- For each client, the independent Wayfarer fixture starts a run on 1.4, records a decline and saves the run while awaiting a total. Both harnesses must resume that same state, recognize the callback and match the verdicts from fresh imports. Old or unanchored log entries, missing values and a wrong total cannot pass. Only an explicit zero satisfies the second assertion.
- The real DDT bridge registers when CheckThat arrives late. An API 1 stub without command or callback support is skipped. On Forever both versions run the trainer category of the original purchases plan from a fresh start and a saved attempt. Check the exported verdict for `ddt.p.8`. A decline passes, a missing decline stays unverified, and a later purchase line forces failure. Replay also opens the pinned host's sample trainer prompt and executes its Accept and Cancel callbacks. Neither writes gameplay evidence nor invokes a purchase. The positive and contradictory evidence controls use simulated logs. Action tests observe purchase calls separately.
- Separately, [revised Wayfarer](../tests/ux/wayfarer-facts.yaml) on CheckThat 1.9 uses a `training_declined` fact instead of the decline line. Replay the [matching compiled plan](../tests/ux/wayfarer-facts-1.5.ct), check the missing Report message and observe the simulated purchase count independently. A practice response cannot settle the step.
- The [support copy test](../tests/copy.lua) selects only the reviewed summary and library inventory. It excludes synthetic identities, profile names, private history, chat and gameplay markers, even after a newer event. [Log tests](../tests/ct/test_logging.lua) verify cancellation, superseded approvals, changed storage and a confirmed clear confined to the intended history.
- Test a changed integration with its matching plan and declared requirements. Preserve the earlier pair for the harness comparison. Do not require a revised host to keep writing retired evidence. See [the version rules](UX-CONTRACT.md#ux-10--communications-and-checkthat-compatibility).

## Expected results

Counts **per client** on both Classic Era and WoW Forever. Each command case makes multiple assertions. Reproductions count executions across orders, APIs, choices and participant sets.

| Scope | Chat | Other checks | CV #115 | DDT #121 | ST #102 | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Public | 25 | 57 | 4 | 24 | — | 110 |
| Owner | 32 | 112 | 6 | 32 | 12 | 194 |

The owner run checks ten plans and the public run eight with `ct validate --strict` and `ct lines --strict`. The owner scan reports 157 source patterns including 12 partial matches and zero missing. A partial source match cannot verify a live event. The existing provider matrix separately runs 174 cases across the two clients and rejects the deliberately wrong winner on both.

[The runner](../tests/communications.py) extracts immutable archives. Disposable manifests observe the loaded namespaces and assert the actual order. Only the test directories receive a simulated game endpoint. For command checks the real CheckThat addon loads last as the test root because CheckThat dependencies are simulated by the runner. Separate standalone checks exercise missing, late and API 1 through 5 providers. For transactions, run the player addons in both directions, then leave each out in turn. CheckThat stays outside the player set as the offline runner.

[Command assertions](../tests/communications/chat.lua) check local chat before wrapping, aliases, login, reload, invalid input, repeated toggles, log access and cancellation. Check the message counts together with content, recording state, string entries and timestamped entries. A duplicated real reply and help padded to status length must fail the corresponding assertions. SellThat currently returns help for status and debug, keeps recording, and opens the viewer for `log clear`. Its reply fails the target recording-status check. Don’t Do That currently echoes a technical marker alongside the acknowledgement. These are baselines for the host pilots. No outgoing chat is allowed.

## Transaction evidence

- [Closest Vendor #115](https://github.com/NullStatBonus/wow-closestvendor/issues/115) and [#109](https://github.com/NullStatBonus/wow-closestvendor/issues/109). Full bags block restock. With space for 600 arrows, three unguarded orders yield 600 and cost 1,500 copper. With the guard, three requests and three prompt observations leave only one answerable question. One approval yields 200 for 500 copper. Preserve the request wording until verified. The fix must account for every order exactly once.
- [Don’t Do That #121](https://github.com/NullStatBonus/wow-dontdothat/issues/121). A 500-copper bundle shrinks from five to one before confirmation. Both acceptance buttons currently send ten units for 5,000 copper on both APIs. Require zero stale calls after the fix. An unchanged offer costs 1,000 once despite a repeated callback. Decline, Escape and close leave money and stock untouched. The popup has no timer. Wait 31 seconds, verify no automatic purchase, then cancel. Check manual toast position, recap preferences and protected material where installed.
- [SellThat #92](https://github.com/NullStatBonus/wow-sellthat/issues/92). One verified stack and one refused attempt produce one receipt. Late bag changes and unrelated cash produce no second receipt. In a separate partial sale, two units return 200 copper less 80 cost exactly once with either event first. An expired inventory change earns no credit.
- [SellThat #102](https://github.com/NullStatBonus/wow-sellthat/issues/102). An eligible stack of 20 Arcanite Bars reaches the auction sell slot. After a real sweep, KeepThat reports protection when marking the item or switching profiles. The pinned SellThat still stages the stack once in either case. Require zero staging calls after the fix. No auction is submitted.

## Formatter decision and remaining adoption

[Issue #45](https://github.com/NullStatBonus/wow-libthatthat/issues/45) now tracks adoption costs after owner approval to build the API first. Consumer work remains in [Closest Vendor #120](https://github.com/NullStatBonus/wow-closestvendor/issues/120) and [Don’t Do That #125](https://github.com/NullStatBonus/wow-dontdothat/issues/125). Neither pilot input embeds LTT. Closest Vendor’s `Core.lua` escapes pipes before printing. Don’t Do That’s `Core/Slash.lua` uses AceConsole, while `UI/Alert.lua` separately formats warnings. Shared wording alone does not establish removable logic.

KeepThat already calls `NewCopyWindow` in `Debug/Export.lua`, `NewConfirmation` in `Core/Adapter.lua` and `LibraryVersions` and `VersionReport` in `Core/Libraries.lua`. SellThat calls the copy and confirmation APIs in `UI/LogWindow.lua` and `UI/Merchant.lua`. Check those existing capabilities before adding any API.

After both pilot PRs land, link their commits and compare the same commands and synthetic inputs before and after extraction. Record duplicated operations, production lines removed per host after adapters and fallback, translation changes separately, packaged ZIP bytes and warm median and p95 cost per event under the same interpreter and machine. Include plain text, trusted links, untrusted pipes and missing or older providers. Keep dispatch, history, clocks, redaction, profiles, transactions and protected inputs in the hosts. Record actual reuse before proposing further shared logic. [NewLogger](LOGGING.md) handles the separate internal history contract. Each host owns recording policy and disclosure.

## Native review

Use a test character with the matching addon versions. Check chat wrapping and links with `/cvn help` and `/cvn misspelt`. Try `/ddt debug on`, inspect `/ddt log`, then restore the prior recording setting. Open a clear confirmation only to cancel it. Verify local chat and retained history after reload. At a vendor, dismiss any question without accepting. Do not reproduce purchases, sales or auction staging on live inventory. Hardware input, sound, native popups and server outcomes require separate host verification.
