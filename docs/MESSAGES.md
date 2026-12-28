# Messages Between Addons

Notices are for the player. Messages are for other addons and show nothing on screen. They are two separate buses.

An addon sends, shares, and answers only under its own id, so two addons cannot clash.

## When to use each tool

| Tool | Use it when | Who hears it |
| --- | --- | --- |
| Notice (`RegisterNotices`) | You want to show an alert to the player. | The player on screen, and notice listeners. |
| `Send(topic, value)` | Something happened right now. | Only addons that listen now. |
| `Share(topic, value)` | Something stays true until it changes. | Current listeners, and addons that load later via `Read`. |
| `Ask(from, topic, question)` | You need one answer at once from one addon. | That addon's `Answer` callback. |
| `AskAll(topic, question)` | You need answers at once from every addon that answers this topic. | Every other addon with an `Answer` callback for that topic. |

## Direct call or message bus

- **One known addon with a function you can call**: Call it directly. That is simpler and faster.
- **Many addons, or addons you do not know**: Use the bus.
- **Telling others that something happened**: Use the bus.

`KeepThat` and `SellThat` keep their direct call and use the bus for all other addons.

## Check that messages exist

An older copy of `LibThatThat-1.0` may load if another addon embeds a lower minor. Always check `lib.RegisterMessages` before joining.

```lua
local LTT = LibStub("LibThatThat-1.0")
local bus = LTT.RegisterMessages and LTT.RegisterMessages("MyAddon")
```

Pass your addon folder name as `id`. `RegisterMessages` returns `nil` with `"protected"`, `"id"` (`"*"` is not allowed), or `"registered"` (`"LibThatThat"` is reserved, and each live id is unique).

## Example: KeepThat and SellThat

In this example, `KeepThat` answers the `"keep-item"` topic from data it already has. Right before `SellThat` sells an item, it asks every addon with `AskAll`. It stops when any answer has `keep = true`, or when the `failed` table has any reason other than `"none"`. An empty result does not stop it.

### KeepThat (answers questions)

```lua
local LTT = LibStub("LibThatThat-1.0")
local keepBus = LTT.RegisterMessages and LTT.RegisterMessages("KeepThat")

if keepBus then
    keepBus.Answer("keep-item", function(question)
        if type(question) ~= "table" or type(question.itemID) ~= "number" then
            return nil
        end
        local kept, reason = KeepThat:GetSavedRule(question.itemID)
        if kept == nil then
            return nil
        end
        if kept then
            return { keep = true, reason = reason }
        end
        return { keep = false }
    end)
end
```

### SellThat (asks before selling)

```lua
local LTT = LibStub("LibThatThat-1.0")
local sellBus = LTT.RegisterMessages and LTT.RegisterMessages("SellThat")

local function CanSellItem(itemID)
    if not sellBus then
        return true
    end
    local answers, failed = sellBus.AskAll("keep-item", { itemID = itemID })
    if not answers then return false end -- a bad question gives nil and a reason
    for _, answer in pairs(answers) do
        if type(answer) == "table" and answer.keep == true then
            return false
        end
    end
    for _, reason in pairs(failed) do
        if reason ~= "none" then
            return false
        end
    end
    return true
end
```

## Events, shared values, and listening

- **`Send(topic, value)`**: Tells current listeners that something happened. Returns `true`, `false, "full"`, or `nil, reason`.
- **`Share(topic, value)`**: Sets a value that stays true until the next `Share`. Call `Share(topic, nil)` to clear it. Returns `true`, `false, "full"`, or `nil, reason`.
- **`Read(from, topic)`**: Reads the value that `from` shares now, or returns `nil, "none"`.
- **`Listen(from, topic, callback)`**: Calls `callback(value, info)` where `info` is `{topic, from, kind = "event" or "state"}`. Pass `"*"` as `from` to hear every other addon. A listener hears only what comes after it joined, so call `Read(from, topic)` after `Listen` to get the current shared value. Returns `{Release()}`.
- **`Answer(topic, callback)`**: Calls `callback(question, info)` (`info.kind == "question"`) and returns one value at once. Returning `nil` means no answer to this question (`"none"`). One answer per topic per addon, else `nil, "registered"`. Returns `{Release()}`.
- **`Ask(from, topic, question)`**: Returns `true, answer` or `nil` plus `"none"` (its `Answer` callback returned `nil` — no answer to this question), `"nobody"` (missing, not loaded yet, or no answer for this topic), `"error"` (its callback failed), `"depth"`, `"value"`, or `"protected"`. No answer never means `"no"`.
- **`AskAll(topic, question)`**: Asks every other addon that answers `topic`. Returns two tables keyed by addon id: `answers` and `failed` (`failed` holds `"none"` when an `Answer` callback returns `nil`, or `"error"`, `"depth"`, `"value"`, or `"protected"`, and never `"nobody"`). Returns `nil` and a reason (`"released"`, `"protected"`, `"topic"`, `"value"`) when the question itself is not valid; do not go on with the action then.
- **`Release()`**: Ends everything for this addon. Its shared values are cleared and listeners hear `nil`.

## Data and limits

- **Plain data only**: Values can be strings, numbers, booleans, and tables of these (no functions, frames, metatables, table keys, loops, or protected values). Every addon gets its own copy.
- **Value size**: Tables can be at least 8 levels deep with at least 1000 entries.
- **Order and timing**: Messages arrive in the same frame, in one order for all listeners, including in combat. A message sent by a listener waits for its turn.
- **Chain and queue limits**: A chain of more than 16 messages that cause each other stops with `nil, "depth"`. More than 1000 waiting messages return `false, "full"`. More than 8 questions inside each other return `nil, "depth"`. `Release` always works. The `nil` values it sends for its shared values do not count for the limits.
- **Growth**: These limits can grow later, never shrink.

## Send a lot of data

The bus is for data between addons in one running game. It is not for data from outside the game or between players.

- **Batch rows**: Send many rows as one list for each message instead of one message for each row.
- **Watch the size**: A message holds at least 1000 entries. Every field and every row counts as one, so about 200 rows of 4 fields fit.
- **Keep order**: Send the next list in the same frame or a later one. The order stays.
- **Spread big sends**: Spread very large amounts over several frames, because every message is copied for every listener.
- **Send only changes**: Send only what changed. Use `Share` for the current value, and `Send` for the stream.

## Topics that addons share

A shared topic has one meaning in every addon, so one `AskAll` reaches all of them.

### `keep-item`

- **Question**: `{ itemID = number }`.
- **Answer**: `{ keep = true, reason = text }` when the player should not lose this item now, `{ keep = false }` when the addon knows the item and does not need it, or `nil` when it cannot say. `reason` is optional: a short text in the player's language, such as `"Needed for the next stop"`.
- **Answering**: Look the item up in data the addon already has. Scan nothing, because the question comes for many items at once.
- **Asking**: An addon that sells, deletes, or mails items asks all with `AskAll` right before the action. When the question itself is not valid, `AskAll` returns `nil` and a reason (`"released"`, `"protected"`, `"topic"`, `"value"`); do not go on with the action then. It stops when any answer has `keep = true`. It also stops when the `failed` table has any reason other than `"none"`, because an addon that failed did not say no. An empty result does not stop it.

## Rules for addon authors

- **Propose a new shared topic in the LTT repository first.** A topic for one addon only needs its own docs.
- **Document each topic and its fields.**
- **Only add fields.** A breaking change needs a new topic name.
- **Accept unknown fields.**
- **Do not rely on listener order.**
- **Keep callbacks quick.** Messages run in the same frame.
- **Check combat before touching protected frames.** Messages run in combat too.
- **Choose a safe default when an addon you need does not answer.** A failed answer never means no.
- **Send no player data that the player did not agree to share.**
- **Treat addon ids as names, not proof of who sends.**

See [Decisions, Alerts & Tutorials](../skills/ltt-addon-quickstart/references/api/decisions-and-alerts.md#registermessagesid) for the full API reference.
