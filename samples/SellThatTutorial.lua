-- Optional SellThat/UI/Report.lua adapter. Construct once per report and route.
local _, ns = ...
local pages = {"sell", "vendor", "buy"}
local advice = {
    "Compare auction proceeds after fees with the merchant payout.",
    "Check the live buyout against the verified merchant payout.",
    "Refresh if the live price differs. Check the price limit before buying.",
}

function ns.NewReportTutorial(parent, view, route, onClose)
    local lib, minor = LibStub:GetLibrary("LibThatThat-1.0", true)
    if not lib or minor < 4 or not pages[route] then return nil end
    local card = view.today.cards[route]
    local tour
    local function prepare(id)
        if id == "profit" then
            if view.page == "today" and card.itemID then
                view:TodayReview(pages[route], card.itemID)
            end
            if view.page ~= pages[route] then tour.Skip() end
        else
            if view.page ~= "today" or view.showRadar then view:SetPage("today") end
            if not card.itemID then tour.Skip() end -- See why has no projected stack.
        end
    end
    tour = lib.NewTutorial(parent, 330, {
        {id="stack", target=card.net, side="TOP", title="Projected profit",
            text="This estimate covers the stack shown here. The queue covers the whole route."},
        {id="review", target=card.open, title="Review this stack",
            text="Next opens this stack’s report without spending gold."},
        {id="profit", target=view.head.profit, title="Check the estimate", text=advice[route]},
    }, {skip="Skip", back="Back", next="Next", finish="Finish"}, prepare, onClose)
    return tour
end
