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

## Check that messages exist

An older copy of `LibThatThat-1.0` may load if another addon embeds a lower minor. Always check `lib.RegisterMessages` before joining.

```lua
local LTT = LibStub("LibThatThat-1.0")
local bus = LTT.RegisterMessages and LTT.RegisterMessages("MyAddon")
```

Pass your addon folder name as `id`. `RegisterMessages` returns `nil` with `"protected"`, `"id"` (`"*"` is not allowed), or `"registered"` (`"LibThatThat"` is reserved, and each live id is unique).

## Example: KeepThat and SellThat

In this example, `KeepThat` answers the `"kept"` topic with `true`, `false`, or `nil` when it does not know. Before `SellThat` sells an item, it asks `KeepThat`. If there is no clear `false` answer, `SellThat` does not sell the item.

### KeepThat (answers questions)

```lua
local LTT = LibStub("LibThatThat-1.0")
local keepBus = LTT.RegisterMessages and LTT.RegisterMessages("KeepThat")

if keepBus then
    keepBus.Answer("kept", function(itemID, info)
        if type(itemID) ~= "number" then
            return nil
        end
        -- nil means "I do not know".
        return KeepThat:IsItemKept(itemID)
    end)
end
```

### SellThat (asks before selling)

```lua
local LTT = LibStub("LibThatThat-1.0")
local sellBus = LTT.RegisterMessages and LTT.RegisterMessages("SellThat")

local function CanSellItem(itemID)
    if not sellBus then
        return false
    end
    local ok, kept = sellBus.Ask("KeepThat", "kept", itemID)
    if ok ~= true then
        -- "none", "nobody", "error", "depth", "value", or "protected":
        -- no answer never means "no".
        return false
    end
    return kept == false
end
```

## Events, shared values, and listening

- **`Send(topic, value)`**: Tells current listeners that something happened. Returns `true`, `false, "full"`, or `nil, reason`.
- **`Share(topic, value)`**: Sets a value that stays true until the next `Share`. Call `Share(topic, nil)` to clear it. Returns `true`, `false, "full"`, or `nil, reason`.
- **`Read(from, topic)`**: Reads the value that `from` shares now, or returns `nil, "none"`.
- **`Listen(from, topic, callback)`**: Calls `callback(value, info)` where `info` is `{topic, from, kind = "event" or "state"}`. Pass `"*"` as `from` to hear every other addon. A listener hears only what comes after it joined, so call `Read(from, topic)` after `Listen` to get the current shared value. Returns `{Release()}`.
- **`Answer(topic, callback)`**: Calls `callback(question, info)` (`info.kind == "question"`) and returns one value at once. Returning `nil` means no answer to this question (`"none"`). One answer per topic per addon, else `nil, "registered"`. Returns `{Release()}`.
- **`Ask(from, topic, question)`**: Returns `true, answer` or `nil` plus `"none"` (its `Answer` callback returned `nil` — no answer to this question), `"nobody"` (missing, not loaded yet, or no answer for this topic), `"error"` (its callback failed), `"depth"`, `"value"`, or `"protected"`. No answer never means `"no"`.
- **`AskAll(topic, question)`**: Asks every other addon that answers `topic`. Returns two tables keyed by addon id: `answers` and `failed` (`failed` holds `"none"` when an `Answer` callback returns `nil`, or `"error"`, `"depth"`, `"value"`, or `"protected"`, and never `"nobody"`).
- **`Release()`**: Ends everything for this addon. Its shared values are cleared and listeners hear `nil`.

## Data and limits

- **Plain data only**: Values can be strings, numbers, booleans, and tables of these (no functions, frames, metatables, table keys, loops, or protected values). Every addon gets its own copy.
- **Value size**: Tables can be at least 8 levels deep with at least 1000 entries.
- **Order and timing**: Messages arrive in the same frame, in one order for all listeners, including in combat. A message sent by a listener waits for its turn.
- **Chain and queue limits**: A chain of more than 16 messages that cause each other stops with `nil, "depth"`. More than 1000 waiting messages return `false, "full"`. More than 8 questions inside each other return `nil, "depth"`.
- **Growth**: These limits can grow later, never shrink.

## Rules for addon authors

- **Document each topic and its fields.**
- **Only add fields.** A breaking change needs a new topic name.
- **Accept unknown fields.**
- **Do not rely on listener order.**
- **Keep callbacks quick.** Messages run in the same frame.
- **Check combat before touching protected frames.** Messages run in combat too.
- **Choose a safe default when nobody answers.** For example, a selling addon does not sell.
- **Send no player data that the player did not agree to share.**
- **Treat addon ids as names, not proof of who sends.**

See [Decisions, Alerts & Tutorials](../skills/ltt-addon-quickstart/references/api/decisions-and-alerts.md#registermessagesid) for the full API reference.
