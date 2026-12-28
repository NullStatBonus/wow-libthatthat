-- Brings the last released library into the game and drives the upgrade checks.
-- It loads just before !LTTLatest, so every login upgrades the library under live UI.
local name,ns=...
LTTPrior=ns -- Later.lua and Older.lua add their loaders here
local lib,minor=LibStub("LibThatThat-1.0")
ns.prior={lib=ns.copyOf(lib),minor=minor}
ns.results={}

local function report(key,value)
    if CheckThat and CheckThat.Report then
        -- Drop the file and line, so the reason fits in one fact.
        if type(value)=="string" then value=value:gsub("[^ ]*%.lua:%d+: ",""):gsub("%c"," "):sub(1,120) end
        CheckThat.Report(name,key,value)
    end
end
local function live() return LibStub("LibThatThat-1.0") end

-- Cases run as coroutines, so one can hold its UI open while a newer copy loads.
local open
local ours={}
function ns.track(view)
    open[#open+1]=view
    if view.frame then ours[view.frame]=true end
    return view
end
local function resume(run,...)
    open=run.open
    local ok,want=coroutine.resume(run.thread,...)
    open=nil
    if ok and coroutine.status(run.thread)~="dead" then return want end
    for i=#run.open,1,-1 do pcall(run.open[i].Close) end
    run.result=ok and "ok" or tostring(want)
end
local function start(case,copy)
    local run={open={},thread=coroutine.create(case.run)}
    return run,resume(run,copy,function() return (assert(coroutine.yield("upgrade"))) end,function() coroutine.yield("wait") end)
end
-- Without a newer copy, why fails the case, which then closes its own UI.
local function finish(run,want,copy,done,why)
    if want=="upgrade" then want=resume(run,copy,why or "no newer copy") end
    if want=="wait" then return C_Timer.After(.3,function() finish(run,resume(run),copy,done) end) end
    done(run.result or "it asked for a second upgrade")
end

-- Build the prior release's window for the side by side card before anything upgrades it.
local last=ns.formWindow(ns.prior.lib,"Last release",380)
last.Open()
last.Close()

-- Hold every case that the prior release promises, and one window for the player.
local held={}
for _,case in ipairs(ns.cases) do
    if minor>=case.from then
        local run,want=start(case,ns.prior.lib)
        held[#held+1]={id=case.id,run=run,want=want}
    else
        ns.results[case.id]="before "..case.from
    end
end
local shown={}
local function show(v,x)
    v.Open()
    v.frame:ClearAllPoints()
    v.frame:SetPoint("CENTER",x,80)
    shown[#shown+1]=v
    return v
end
local function clickWindow(copy,title,click)
    local v,control
    v=assert(copy.NewWindow({title=title,width=380,height=260,render=function(body)
        if not control then
            control=assert(copy.NewControl(body,{kind="button",title="Click me",run=function() click(v) end}))
            control.frame:SetPoint("TOPLEFT")
            v.button=control.buttons[1]
        end
        assert(control.Resize(160,28))
        return 40
    end}))
    return v
end
local older=clickWindow(ns.prior.lib,"Older addon",function() report("older.click","ok") end)
older.Open()
ns.older=older

-- Only one question can be open, whichever addon asks it. A hidden one, or one that a case could
-- not close, is a bug for the cases to find.
local function asked()
    local question=live().layers.question
    return question and question:IsVisible() and not ours[question]
end

local problem
local function check()
    if not LTTLatest then return "enable !LTTLatest" end
    if LTTLatest.build~=ns.build then return "install both addons from one build" end
    if ns.prior.minor~=ns.expected then return "another addon loaded LibThatThat first" end
    if not LTTLatest.ours then return "!LTTLatest did not load its library" end
end
local login=CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent",function()
    problem=check()
    ns.results.window=older.frame:IsShown() and "ok" or "the older window closed"
    older.Close()
    if not problem and live().NewWindow~=LTTLatest.newWindow then problem="another addon loaded a newer LibThatThat" end
    -- The last case to start continues first. It holds the one open question, so a question
    -- that is open after it belongs to another addon. Wait until the player answers that.
    local first=true
    local function nextCase()
        if not first and asked() then C_Timer.After(.5,nextCase); return end
        first=false
        local job=table.remove(held)
        if not job then return end
        finish(job.run,job.want,LTTLatest and LTTLatest.copy,function(result)
            ns.results[job.id]=result
            nextCase()
        end)
    end
    nextCase()
    ns.register()
end)

local function clear()
    if ns.dropShift then ns.dropShift() end
    for i=#shown,1,-1 do shown[i].Close(); shown[i]=nil end
end
-- Load the build under test again at a higher minor. It stands for the next release.
local function following()
    local lib,now=live()
    local before=ns.copyOf(lib)
    ns.load(now+1)
    local after,number=live()
    if after~=lib or number~=now+1 then error("the newer copy did not load",0) end
    for k,v in pairs(before) do
        -- legacyRegistry is the one function a newer copy keeps on purpose.
        if type(v)=="function" and k~="legacyRegistry" and after[k]==v then error("the newer copy did not load "..k,0) end
    end
    return ns.copyOf(after)
end
-- CheckThat can also call the entries outside a run. Then they must not touch the game.
local function idle() return CheckThat and CheckThat.ActiveRun and not CheckThat.ActiveRun(name) end

local running
local turn=0 -- changes with each run, so work from an earlier run stops
local function case(id,at)
    -- Plans can start cases faster than they end, and combat blocks keyboard changes.
    -- Another addon can ask a question at any time.
    at=at or turn
    if at~=turn or idle() then return end
    if running or InCombatLockdown() or asked() then C_Timer.After(.1,function() case(id,at) end); return end
    local key=("following.%s"):format(id)
    if problem then report(key,problem); return end
    for _,found in ipairs(ns.cases) do
        if found.id==id then
            running=true
            local run,want=start(found,LTTLatest.copy)
            local ok,copy=true,nil
            if want=="upgrade" then ok,copy=pcall(following) end
            finish(run,want,ok and copy or nil,function(result)
                running=nil
                if at==turn then report(key,result) end
            end,not ok and copy)
            return
        end
    end
    report(key,"no such case")
end

ns.entries={
    build=function() report("version",ns.minor); return problem or "ok" end,
    -- What the upgrade at login did to UI that was already open.
    login=function(id) report(("upgrading.%s"):format(id),ns.results[id] or "no result") end,
    following=function(id) case(id) end,
    older=function()
        clear()
        show(older,-220)
        return older.frame:IsVisible() and "ok" or "the window did not open"
    end,
    -- A click on a button in the back window must bring that window to the front.
    front=function()
        clear()
        if problem then return problem end
        local back,front
        back=clickWindow(LTTLatest.copy,"Back window",function()
            C_Timer.After(0,function()
                if not front then return end
                report("front.click",back.frame:GetFrameLevel()>front.frame:GetFrameLevel() and "ok" or "the window stayed behind")
            end)
        end)
        ns.back=show(back,-200)
        front=show(assert(following().NewWindow({title="Front window",width=380,height=260,
            render=function() return 40 end})),120)
        return "ok"
    end,
    -- The first Escape press must close only the question. The second closes the window.
    escape=function()
        clear()
        if problem then return problem end
        local v=show(assert(LTTLatest.copy.NewWindow({title="Press Escape",width=380,height=260,
            render=function() return 40 end})),0)
        local dialog=assert(following().NewConfirmation(v.frame))
        assert(dialog.Open({title="Press Escape",summary="Press Escape twice.",label="Test",confirmTitle="OK",
            reason="The first press closes this question.",confirm=function() end}))
        ns.escape={window=v.frame,question=dialog.frame}
        local step,pressed="question",{}
        for part,frame in pairs(ns.escape) do
            frame:HookScript("OnKeyDown",function(_,key) if key=="ESCAPE" then pressed[part]=true end end)
        end
        local function closed(part)
            -- Key hooks run after the hide. Look again on the next frame.
            C_Timer.After(0,function()
                if not step or ns.escape[part]:IsVisible() then return end
                if part~=step then step=nil; report("escape.order","the "..part.." closed first"); return end
                if not pressed[part] then
                    step=nil
                    report("escape.order",pressed.window and "the window closed first" or "closed without Escape")
                    return
                end
                if part=="question" then
                    if not v.frame:IsVisible() then step=nil; report("escape.order","one press closed both"); return end
                    step="window"
                else step=nil; report("escape.order","ok") end
            end)
        end
        v.frame:HookScript("OnHide",function() closed("window") end)
        dialog.frame:HookScript("OnHide",function() closed("question") end)
        return "ok"
    end,
    -- One copy watches a visible item tooltip before the upgrade, the other after it.
    shift=function()
        clear()
        if problem then return problem end
        local tip=ns.tip or CreateFrame("GameTooltip","LTTPriorTooltip",UIParent,"GameTooltipTemplate")
        ns.tip=tip
        local tips=LTTLatest.copy.ItemTooltips
        local draws,down,up=0,0,0
        -- Who redrew, and when: keys, the library's redraw requests, and each render, in ms.
        local trace,began={},GetTime()
        local function note(what)
            if #trace<20 then trace[#trace+1]=("%s%d"):format(what,(GetTime()-began)*1000) end
        end
        -- The library redraws through these where the client has them.
        if not ns.note then
            for _,method in ipairs({"RefreshData","UpdateTooltip"}) do
                if tip[method] then hooksecurefunc(tip,method,function() ns.note(method=="RefreshData" and "data" or "update") end) end
            end
        end
        ns.note=note
        local keys=ns.keys or CreateFrame("Frame")
        ns.keys=keys
        local drops={}
        function ns.dropShift()
            ns.dropShift=nil
            keys:UnregisterAllEvents()
            for _,drop in ipairs(drops) do drop() end
            tip:Hide()
        end
        -- A registry for this tooltip alone. The shared one also draws in other visible tooltips.
        local own=assert(LTTLatest.copy.NewTooltipSections())
        local mine=ns.dropShift
        drops[1]=assert(own.Attach(tip))
        assert(own.Register(name,"shift",1,function(_,held)
            draws=draws+1
            note(held and "R" or "r")
            -- The game can rebuild a new tooltip by itself, so an open tooltip only counts once Shift is down.
            if held then down=down+1 elseif down>0 then up=up+1 end
            return {heading=held and "Shift is down" or "Hold Shift, then let go"}
        end))
        local function draw()
            note("ask")
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:SetPoint("CENTER",0,80)
            tip:SetHyperlink("item:6948")
            tip:Show()
        end
        drops[2]=assert(tips.AttachWithShift(tip,draw))
        draw()
        local tries=0
        local function ready()
            if ns.dropShift~=mine then return end
            tries=tries+1
            -- Item data can arrive late on a cold cache.
            if draws==0 and tries<20 then draw(); return C_Timer.After(.25,ready) end
            if draws==0 then report("shift.draws","the tooltip section never appeared"); return clear() end
            local lib=following()
            -- An installed addon can watch this tooltip too. Count only what the newer copy adds.
            local requests=LTTLatest.copy.tooltipShift.watched[tip]
            local others=#requests
            drops[3]=assert(lib.ItemTooltips.AttachWithShift(tip,draw))
            if lib.tooltipShift~=LTTLatest.copy.tooltipShift or lib.tooltipShift.watched[tip]~=requests
                or #requests~=others+1 then
                report("shift.draws","the two copies do not share Shift state")
                return clear()
            end
            -- The library can redraw before or after this frame hears the key, so never reset the counts.
            down,up=0,0
            note("ready")
            local pressed
            keys:SetScript("OnEvent",function(_,_,key,state)
                if key~="LSHIFT" and key~="RSHIFT" then return end
                note(state==1 and "DOWN" or "UP")
                if state==1 then pressed=true
                elseif pressed then
                    C_Timer.After(.3,function()
                        if ns.dropShift~=mine then return end -- another check started
                        report("shift.trace",table.concat(trace," "))
                        report("shift.draws",("%d down, %d up"):format(down,up))
                        clear()
                    end)
                end
            end)
            keys:RegisterEvent("MODIFIER_STATE_CHANGED")
        end
        ready()
        return "ok"
    end,
    side=function()
        clear()
        if problem then return problem end
        show(last,-200)
        show(ns.formWindow(LTTLatest.copy,"Release candidate",380),200)
        return "ok"
    end,
}
for id,run in pairs(ns.entries) do
    ns.entries[id]=function(...)
        if idle() then return "start the plan first" end
        return run(...)
    end
end
-- CheckThat embeds this library too. It loads after this addon, so wait for login.
function ns.register()
    if not CheckThat then return end
    if CheckThat.Entry then
        for id,run in pairs(ns.entries) do CheckThat.Entry(name,id,run) end
    end
    if CheckThat.OnRun then
        CheckThat.OnRun(name,function(event)
            turn=turn+1
            if event=="start" then report("fresh",problem or "ok") else clear() end
        end)
    end
end
