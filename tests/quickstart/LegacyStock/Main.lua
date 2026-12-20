-- Read-only audit fixture. The consumer ships minor 14. Active provider varies.
local _, ns = ...
local target = 8
local panel = CreateFrame("Frame", nil, UIParent)
panel:SetSize(300, 100)
panel:SetPoint("CENTER")
local scanLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
scanLabel:SetPoint("BOTTOM")
local list
local function inspect(id)
    print("Inspect", id)
end

local function render(rows)
    local lib = ns.LTTProvider(9, "NewTracker")
    if lib then
        if not list then
            list = lib.NewTracker(panel, {rowHeight=20, search=false,
                items=function() return ns.low end, select=inspect})
            list.frame:SetPoint("TOPLEFT")
        end
        list.Refresh(300, 60)
        if rows[1] then list.rows[1].title:SetTextColor(1, 0, 0) end
    end
    for i, row in ipairs(rows) do
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", 0, -20*(i-1))
        b:SetSize(240, 20)
        b:SetText(row.title)
        b:SetScript("OnClick", function() inspect(row.id) end)
    end
end

SLASH_LEGACYSTOCK1="/stock"
SlashCmdList.LEGACYSTOCK=function()
    local count = GetItemCount(2589)
    ns.low = count < target and {{id="2589", title="Linen cloth", trailing=tostring(count)}} or {}
    render(ns.low)
    scanLabel:SetText("Checked 1 item")
end
