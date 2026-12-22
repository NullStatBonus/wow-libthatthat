-- Drives the upgrade checks. This addon carries an older library and opens UI with it.
-- LTTPairNew loads on demand with the candidate, so the upgrade happens in a live game.
local name,ns=...
LTTPair=ns -- LTTPairNew hands its copies over through this
ns.copies={}

local function report(key,value)
    if CheckThat and CheckThat.Report then
        -- Drop the file and line, so the reason fits in one fact.
        if type(value)=="string" then value=value:gsub("[^ ]*%.lua:%d+: ",""):gsub("%c"," "):sub(1,120) end
        CheckThat.Report(name,key,value)
    end
end
-- A live controller keeps the functions it was built with. Keep them the same way.
function ns.keep()
    local lib,minor=LibStub("LibThatThat-1.0")
    local copy={}
    for k,v in pairs(lib) do copy[k]=v end
    ns.copies[#ns.copies+1]={lib=copy,minor=minor}
end
ns.keep()

-- Each copy must be the build that was packed here, not one from another addon.
local function wrong()
    for i,copy in ipairs(ns.copies) do
        if copy.minor~=ns.expected[i] then
            return "expected minor "..ns.expected[i]..", found "..copy.minor..". Disable other addons that use LTT"
        end
    end
    local _,live=LibStub("LibThatThat-1.0")
    if live~=ns.copies[#ns.copies].minor then return "another addon loaded minor "..live end
end
local function ensure(count)
    if count>1 and not ns.load then
        local loaded,why=C_AddOns.LoadAddOn("LTTPairNew")
        if not loaded then return "LTTPairNew: "..tostring(why) end
    end
    if count>2 and #ns.copies<3 then
        ns.load(ns.expected[3])
        ns.keep()
    end
    return wrong()
end

local shown={}
local function show(lib,title,x,render)
    local v=assert(lib.NewWindow({title=title,width=380,height=260,render=render or function() return 100 end}))
    v.Open()
    v.frame:ClearAllPoints()
    v.frame:SetPoint("CENTER",x,80)
    shown[#shown+1]=v
    return v
end
local function clear()
    ns.closeCases()
    for i=#shown,1,-1 do shown[i].Close(); shown[i]=nil end
    if ns.dropShift then ns.dropShift() end
end

-- Run one case on every pair of copies that promises it, in both orders.
local running
local function check(count,key,id)
    if running then C_Timer.After(.05,function() check(count,key,id) end); return end
    local found
    for _,case in ipairs(ns.cases) do if case.id==id then found=case end end
    local problem=not found and "no such case" or ensure(count)
    if problem then report(key,problem); return end
    running=true
    local pairsLeft={}
    for a=1,count do
        for b=1,count do
            if ns.copies[a].minor>=found.from and ns.copies[b].minor>=found.from then
                pairsLeft[#pairsLeft+1]={ns.copies[a],ns.copies[b]}
            end
        end
    end
    local function step()
        local pair=table.remove(pairsLeft,1)
        if not pair then running=nil; report(key,"ok"); return end
        local function finish(ok,err)
            local cleaned,why=pcall(ns.closeCases)
            if ok and cleaned then return step() end
            running=nil
            report(key,pair[1].minor.." and "..pair[2].minor..": "..tostring(not ok and err or why))
        end
        local ok,later=pcall(found.run,pair[1].lib,pair[2].lib)
        if ok and later then C_Timer.After(.2,function() finish(pcall(later)) end)
        else finish(ok,later) end
    end
    step()
end

ns.entries={
    build=function()
        report("version",ns.expected[2])
        return wrong() or #ns.copies==1 and "ok" or "reload first"
    end,
    -- Leave a window from the older copy open, so the upgrade happens under it.
    before=function()
        if #ns.copies>1 then return "reload first" end
        clear()
        local lib=ns.copies[1].lib
        local control
        ns.older=show(lib,"Older addon",-220,function(body)
            control=control or assert(lib.NewControl(body,{kind="button",title="Click me",run=function()
                report("older.click",#ns.copies)
            end}))
            control.frame:SetPoint("TOPLEFT")
            ns.olderButton=control.buttons[1]
            return 40
        end)
        return ns.older.frame:IsVisible() and "ok" or "the window did not open"
    end,
    upgrade=function()
        if not ns.older then return "open the older window first" end
        local before=LibStub("LibThatThat-1.0")
        local problem=ensure(2)
        if problem then return problem end
        if LibStub("LibThatThat-1.0")~=before then return "the library table was replaced" end
        return ns.older.frame:IsVisible() and "ok" or "the older window closed"
    end,
    candidate=function(id) check(2,("candidate.%s"):format(id),id) end,
    following=function(id) check(3,("following.%s"):format(id),id) end,
    -- One Escape press closes the question. The next press closes the window under it.
    escape=function()
        clear()
        local problem=ensure(3)
        if problem then return problem end
        local v=show(ns.copies[2].lib,"Press Escape",0)
        local dialog=assert(ns.copies[3].lib.NewConfirmation(v.frame))
        assert(dialog.Open({title="Press Escape",summary="Press Escape twice.",label="Test",confirmTitle="OK",
            reason="The first press closes this question.",confirm=function() end}))
        ns.escape={window=v.frame,question=dialog.frame}
        local order
        dialog.frame:HookScript("OnHide",function()
            if not dialog.frame:IsVisible() and v.frame:IsShown() then order=order or "question" end
        end)
        v.frame:HookScript("OnHide",function()
            if order=="done" or v.frame:IsVisible() then return end
            report("escape.first",order or "window")
            order="done"
        end)
        return "ok"
    end,
    -- Both copies watch one real item tooltip. Each Shift change must redraw it once.
    shift=function()
        clear()
        local problem=ensure(3)
        if problem then return problem end
        local tip=ns.tip or CreateFrame("GameTooltip","LTTPairTooltip",UIParent,"GameTooltipTemplate")
        ns.tip=tip
        local draws=0 -- times the section was drawn, however the client redraws a tooltip
        local function draw()
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:SetPoint("CENTER",0,80)
            tip:SetHyperlink("item:6948")
            tip:Show()
        end
        ns.copies[1].lib.ItemTooltips.Register(name,"shift",1,function()
            draws=draws+1
            return {heading="LibThatThat pair"}
        end)
        local drops={assert(ns.copies[2].lib.ItemTooltips.AttachWithShift(tip,draw)),
            assert(ns.copies[3].lib.ItemTooltips.AttachWithShift(tip,draw))}
        draw()
        if draws~=1 then return "the tooltip section was drawn "..draws.." times" end
        draws=0
        local keys=ns.keys or CreateFrame("Frame")
        ns.keys=keys
        local pressed
        keys:SetScript("OnEvent",function(_,_,key,down)
            if key~="LSHIFT" and key~="RSHIFT" then return end
            if down==1 then pressed=true; return end
            if not pressed then return end
            keys:UnregisterAllEvents()
            C_Timer.After(.3,function() report("shift.draws",draws);clear() end)
        end)
        keys:RegisterEvent("MODIFIER_STATE_CHANGED")
        function ns.dropShift()
            ns.dropShift=nil
            keys:UnregisterAllEvents()
            for _,drop in ipairs(drops) do drop() end
            tip:Hide()
        end
        return "ok"
    end,
    side=function()
        clear()
        local problem=ensure(2)
        if problem then return problem end
        for i,title in ipairs({"Last release","Release candidate"}) do
            local lib=ns.copies[i].lib
            local form
            show(lib,title,i==1 and -200 or 200,function(body,width)
                form=form or assert(lib.NewForm(body,{
                    {title="Name",get=function() return "Aster" end,set=function() end},
                    {title="Price",kind="money",get=function() return 10203 end,set=function() end},
                    {title="Alert",kind="check",get=function() return true end,set=function() end}}))
                return form.Refresh(width)
            end)
        end
        return "ok"
    end,
    close=function() clear(); return "ok" end,
}
-- A run starts again after each reload. Only the older library may be there.
if CheckThat and CheckThat.OnRun then
    CheckThat.OnRun(name,function(event) if event=="start" then report("fresh",wrong() or "ok") end end)
end
if CheckThat and CheckThat.Entry then
    for id,run in pairs(ns.entries) do CheckThat.Entry(name,id,run) end
end
