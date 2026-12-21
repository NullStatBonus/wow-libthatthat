# Notices and trainer explanations

[Try the notice gallery](foundation/decision.html#notices/a) · [Compare the trainer](foundation/decision.html#trainer/a) · [Practice addon](../samples/NoticeCheck.lua) · [Regression checks](../tests/release/test_notice_check.lua)

Run `/lttnotices` in the practice build. Nothing is purchased, learned, played or saved. The footer counts simulated cues and submitted attempts.

## Try the interruption cases

1. Choose **Start sample**, then **Deliver warning** twice. The sample yields. Frost Nova appears once and earns one cue. **New attempt** replaces only that owner’s toast.
2. Pin the explanation and select **Five owners**. Each owner has its own five-second timer and Close button. **Advance 5s** clears the transient notices immediately. The pinned text remains. The browser uses a simulated clock.
3. Choose **Mute**, deliver a warning and select **Ask to train**. The cost stays by Cancel and Learn once. The question takes precedence while notice timers continue. Cancel restores the explanation and any unexpired notices. Cues never replay.
4. Switch to **Trainer**, choose **Explain**, then **Preview warning**. Escape closes the sample first. Hide optional spells, disable the row, reuse it or close the trainer during review. A stale answer must produce zero calls.
5. Select **Learn once**. Only **Observe success** reports a learned rank. Simulate refusal to see the other outcome. Reusing the row while waiting must preserve the submitted spell’s name.
6. Choose **Reset warning**. This is read-only advice. Only the game can approve a reset. The practice button stays disabled.

## Bind the existing controls

Use one `NewToastQueue` per live owner and a separate `NewToastStack` for previews. Track ownership through the queue’s `notify` callback. This replaces the [private row check in Don’t Do That](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/UI/Toast.lua#L246-L273) for a single-slot queue with no waiting items.

```lua
local current
local queue = assert(LTT.NewToastQueue(anchor, 280, 1, {
    duration = 5,
    notify = function(item, event)
        if event == "show" then
            current = item
        elseif current == item and (event == "expire" or event == "cancel") then
            current = nil
        end
    end,
}))
```

Use a fresh item for each attempt. Suppress the sample while `current` is set. Repeated observations keep the original deadline. Cancel before replacing an attempt. Take the height from `queue.Refresh(width)` and leave pooled rows alone. Keep condition identity, profile, mute, sound routing and combat revalidation in the host. See [alerts and shared space](NOTICES.md) for channel migration and [recovery](../samples/RecoveryCheck.lua) for a failed notification.

The practice addon renders the five fictional owners in one scrollable report. Actual addons remain independent. The [corner test](../samples/Notices.lua) covers separate placements. The [companion test](../tests/ct/test_report_companions.lua) adds a merchant, two companion windows and a live question.

Use `NewItemCue` for the sample row, `NewIconOverlay` for the mark and a quiet `NewControl` button to open a `NewDrawer` containing `NewStatus`. Tie the explanation to the current service. Release the tooltip and mark before recycling the target. Keep the price and warning in text even if the icon is unavailable.

Use `NewConfirmation` for an eligible one-rank review. Recheck service identity, price, availability, context and ownership at acceptance. If `Open` returns `nil, "busy"`, leave the first owner alone. Explain why the review did not open and let the player try again with a fresh request. Keep submitted attempts separate from observed results.

## Keep the game in control

[TrainerFilter](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/TrainerFilter.lua#L178-L246) maps real service indices, restores native rows and handles reused ScrollBox entries. [Trainer confirmation](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Confirm.lua#L188-L218) distinguishes gold purchases from protected training-point actions. [Talent and pet resets](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/Resets.lua#L26-L45) retain the game’s confirmation. Preserve these boundaries. LTT should never change a native button’s enabled state, intercept a purchase or approve a reset.

Check both live clients for trainer row reuse, tooltip dismissal, Escape order, actual icon rendering, channel routing and combat behavior. The simulated checks cannot certify secure execution or actual sound.
