
-- This example only invalidates a pending quote. The addon owns all game actions.
function ns.CancelQuote()
    local reply=ns.pendingQuote
    ns.pendingQuote=nil
    if reply then reply("cancelled") end
end
ns.events={MERCHANT_CLOSED=ns.CancelQuote}
