-- The host supplies already computed facts. A hover cannot initiate a scan.
local _,ns=...
local ux=ns.UX
local protected={id=12360,name="Arcanite Bar",count=8,keep=true,enabled=true}
local eligible={id=14047,name="Runecloth",count=5,keep=false,enabled=true,quote=true}
local unknown={id=12360,name="Arcanite Bar",count=8,enabled=true}
local disabled={id=12360,name="Arcanite Bar",count=8,keep=true,enabled=false}
ux.adviceCases={protected,eligible,unknown,disabled}

local function decision(f,available)
    if not f.enabled then return "KeepThat integration off. Review Settings." end
    if not available or f.keep==nil then return "Protection unknown. Check the item before selling." end
    if f.keep then return "Excluded from sale." end
    if f.stale then return "Quote 2 h old. Refresh before selling." end
    if f.quote then return "Estimated profit +1s 20c for 5." end
    return "Price unknown."
end
function ux.Advice(tips,current,marketFirst)
    local function keep(id)
        local f,available=current()
        if not available or not f or id~=f.id or not f.keep then return end
        return {heading="KeepThat · Keep · Blacksmithing",
            rows={{label="8 in bags. Bank unknown.",shift=true}}}
    end
    local function sell(id)
        local f,available=current()
        if not f or id~=f.id then return end
        local rows={{label=decision(f,available)}}
        if available and f.quote and not f.stale and f.keep==false and f.enabled then
            rows[2]={label="Cost 80c total. Proceeds 2s total. Quote 2 min ago.",shift=true}
        end
        return {heading="SellThat",rows=rows}
    end
    local function materials() return assert(tips.Register("LTTReview","materials",10,keep)) end
    local function market() return assert(tips.Register("LTTReview","market",20,sell)) end
    if marketFirst then
        local off=market()
        return materials(),off
    end
    return materials(),market()
end

ux.Page("Items",function()
    local facts,anchor,stop=protected
    local function leave()
        if stop then stop();stop=nil end
    end
    local function selectItem(f)
        leave()
        facts=f
        ux.Refresh()
    end
    return {
        {heading="Protection before price"},
        ux.Actions("Protected",function()selectItem(protected)end,"Eligible",function()selectItem(eligible)end,
            "Unknown",function()selectItem(unknown)end,"Integration off",function()selectItem(disabled)end),
        ux.Status(function()
            return facts.keep and "warning" or "info","KeepThat",facts.keep and
                "Keep · Blacksmithing. 8 in bags. Bank unknown." or facts.keep==false and
                "This stack has no keep mark." or "Protection unknown."
        end),
        ux.Status(function()return "info","SellThat",decision(facts,true)end),
        {create=function(parent)
            anchor=CreateFrame("Button",nil,parent)
            local title=anchor:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
            anchor.label=title
            title:SetPoint("CENTER")
            ux.itemButton=anchor
            anchor:SetScript("OnLeave",leave)
            anchor:SetScript("OnHide",leave)
            anchor:SetScript("OnEnter",function()
                local tip,tips=GameTooltip,ux.lib.ItemTooltips
                if stop or not tips or not tips.Register then return end
                local function redraw(t,id)
                    if id==facts.id and t:IsOwned(anchor) then t:SetHyperlink("item:"..id) end
                end
                local attach=tips.AttachWithShift or tips.Attach
                local detach=attach and attach(tip,redraw)
                if not detach then return end
                local kt,st=ux.Advice(tips,function()if tip:IsOwned(anchor) then return facts,true end end)
                stop=function()
                    kt();st();detach()
                    if tip:IsOwned(anchor) then tip:Hide() end
                end
                tip:SetOwner(anchor,"ANCHOR_RIGHT")
                redraw(tip,facts.id)
                tip:Show()
            end)
            return {frame=anchor,Refresh=function()
                title:SetText(("%s × %d"):format(facts.name,facts.count))
                return 52
            end}
        end},
        ux.Status(function()return "info","Inspect","Hover the item and hold Shift for stock or price details. Release Shift without moving." end)
    },leave
end)
