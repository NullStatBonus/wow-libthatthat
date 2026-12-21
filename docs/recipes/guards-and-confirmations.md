# Recipe: Safety Guards & High-Stakes Confirmations

> **Proven in *Don't Do That*** · [Interactive Decision Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/decision.html) · [UX Contract UX-1 & UX-2](../UX-CONTRACT.md) · [Sample Code](../../samples/DecisionCheck.lua)

Use this pattern when your addon intercepts expensive or irreversible actions (trainer purchases, bulk vendor buys, clearing data) and needs one unambiguous confirmation with exact copper totals, stale-state invalidation, and clear severity banners.

---

## Components composed

| Primitive | Min Minor | Role | Stays in Your Addon |
| --- | --- | --- | --- |
| `NewConfirmation` | 6 / 17 | Single-slot confirmation dialog with scrollable summary, pinned `total`, and safe Cancel | Transaction interception, eligibility recheck, executing the action |
| `NewWindow` (`decision = true`) | 17 | Custom multi-action decision window sharing the same single-slot lock across addons | Multi-choice branching (e.g., Buy Once vs. Always Allow) |
| `NewStatus` | 6 | Inline status banner (`info`, `warning`, `error`, `success`) with visible non-color severity label | Localized reasons and retry/action handlers |
| `MoneyParts` / `MoneyCopper` | 6 | Exact integer gold/silver/copper decomposition and validation | Pricing rules and balance math |

---

## 1. Single-slot confirmation with exact total & live re-validation

On minor 17, `NewConfirmation` reserves a shared single-question slot across LTT hosts so two addons never stack competing purchase prompts on top of each other.

```lua
local confirm

function ns.AskPurchaseApproval(offer)
    local lib, why = ns.LTTProvider(17, "NewConfirmation", "MoneyParts")
    if not lib then return nil, why end

    if not confirm then
        confirm = assert(lib.NewConfirmation(UIParent))
    end

    local g, s, c = lib.MoneyParts(offer.totalCopper)
    local totalText = ("%dg %ds %dc"):format(g, s, c)

    local ok, err = confirm.Open({
        title = L.ConfirmPurchaseTitle,
        label = L.WarningLabel,
        summary = L.PurchaseSummary:format(offer.name, offer.qty, totalText),
        reason = offer.warningReason,
        total = L.TotalCost:format(totalText),
        confirmTitle = L.BuyAnyway,
        cancelTitle = L.Cancel,
        canConfirm = function()
            if not ns.IsOfferStillValid(offer) then
                return false, L.OfferChanged
            end
            return true
        end,
        confirm = function()
            -- Re-verify immediately before executing once
            if ns.IsOfferStillValid(offer) then
                ns.ExecutePurchaseOnce(offer)
            end
        end,
        cancel = function()
            ns.RecordDeclined(offer)
        end,
    })

    if not ok and err == "busy" then
        -- Another decision is already active; keep the action blocked and inform the player
        ns.ShowDeferredNotice(L.FinishCurrentPromptFirst)
    end
    return ok, err
end
```

---

## 2. Multi-action decision window (one-time vs. lasting exception)

When a player needs more than Confirm/Cancel (such as *Allow Once* vs. *Always Ignore This Spell*), use `NewWindow` with `decision = true`:

```lua
local decisionWin = assert(lib.NewWindow({
    title = L.ReviewException,
    decision = true,
    width = 400,
    height = 240,
    render = renderExceptionDetails,
    actions = {
        {title = L.AllowOnce, run = function(v) allowOnce(); v.Close() end},
        {title = L.AlwaysAllow, run = function(v) addException(); v.Close() end},
        {title = L.Cancel, emphasis = "secondary", run = function(v) v.Close() end},
    },
}))
local ok, why = decisionWin.Open() -- returns nil, "busy" if another decision is open
```

---

## 3. Non-color severity banners (`NewStatus`)

Always include a localized severity word (`label`) so warnings remain unmistakable in grayscale or with sound muted:

```lua
local banner = assert(lib.NewStatus(parent))
banner.frame:SetPoint("TOPLEFT")
local height = banner.Render(
    360,
    "warning",            -- "info" | "warning" | "error" | "success"
    L.GuardActive,        -- visible severity prefix
    L.SaveForMountReason, -- plain-language explanation
    L.OpenSettings,       -- optional action button caption
    ns.OpenSettings       -- optional action callback
)
```

---

## Customization knobs

- **Pinned totals**: Pass `total` to `confirm.Open(...)` so long translated summaries scroll cleanly while the exact cost stays pinned above the buttons.
- **Silent vs. visual alerts**: Combine `NewToastQueue` + `NewSoundPicker` (with a silent option) so players can mute audio without disabling the underlying purchase guard.
- **Safe practice previews**: Pass isolated mock callbacks to `NewConfirmation` / `NewToastStack` on a separate parent so `/myaddon preview` never triggers a real purchase or writes SavedVariables.

## Edge cases handled for you

- **Exactly-once dispatch**: Double-clicks, Escape, hide, or stale callbacks cannot fire `confirm()` twice.
- **No accidental Enter acceptance**: `NewConfirmation` highlights the safe Cancel exit and never binds Enter directly to confirming an irreversible action.
- **Cross-addon slot protection**: A second `Open` while a prompt is active returns `nil, "busy"` instead of silently replacing an unreviewed purchase question.
