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
function ns.track(view) open[#open+1]=view; return view end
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
    return run,resume(run,copy,function() return coroutine.yield("upgrade") end,function() coroutine.yield("wait") end)
end
local function finish(run,want,copy,done)
    if want=="upgrade" then want=resume(run,copy) end
    if want=="wait" then return C_Timer.After(.3,function() finish(run,resume(run),copy,done) end) end
    done(run.result or "it asked for a second upgrade")
end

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
    -- The last case to start continues first.
    local function nextCase()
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
    local _,now=live()
    ns.load(now+1)
    return ns.copyOf((live()))
end

local running
local function case(id)
    -- Plans can start cases faster than they end, and combat blocks keyboard changes.
    if running or InCombatLockdown() then C_Timer.After(.1,function() case(id) end); return end
    local key=("following.%s"):format(id)
    if problem then report(key,problem); return end
    for _,found in ipairs(ns.cases) do
        if found.id==id then
            running=true
            local run,want=start(found,LTTLatest.copy)
            local copy
            if want=="upgrade" then copy=following() end
            finish(run,want,copy,function(result) running=nil; report(key,result) end)
            return
        end
    end
    report(key,"no such case")
end

ns.entries={
    build=function() report("version",ns.minor); return problem or "ok" end,
    -- What the upgrade at login did to UI that was already open.
    login=function(id) report(("login.%s"):format(id),ns.results[id] or "no result") end,
    following=case,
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
        local tips,draws,seen=LTTLatest.copy.ItemTooltips,0,nil
        local keys=ns.keys or CreateFrame("Frame")
        ns.keys=keys
        local drops={}
        function ns.dropShift()
            ns.dropShift=nil
            keys:UnregisterAllEvents()
            for _,drop in ipairs(drops) do drop() end
            tip:Hide()
        end
        drops[1]=assert(tips.Register(name,"shift",1,function(_,held)
            draws,seen=draws+1,held
            return {heading=held and "Shift is down" or "Hold Shift, then let go"}
        end))
        local function draw()
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:SetPoint("CENTER",0,80)
            tip:SetHyperlink("item:6948")
            tip:Show()
        end
        drops[2]=assert(tips.AttachWithShift(tip,draw))
        draw()
        local tries=0
        local function ready()
            if not ns.dropShift then return end
            tries=tries+1
            -- Item data can arrive late on a cold cache.
            if draws==0 and tries<20 then draw(); return C_Timer.After(.25,ready) end
            if draws==0 then report("shift.draws","the tooltip section never appeared"); return clear() end
            drops[3]=assert(following().ItemTooltips.AttachWithShift(tip,draw))
            draws=0
            local down
            keys:SetScript("OnEvent",function(_,_,key,state)
                if key~="LSHIFT" and key~="RSHIFT" then return end
                draws=0
                if state==1 then
                    C_Timer.After(.3,function() down=seen and draws or 0 end)
                elseif down then
                    C_Timer.After(.3,function()
                        report("shift.draws",("%d down, %d up"):format(down,seen and 0 or draws))
                        clear()
                    end)
                end -- a press shorter than that does not count. The player can try again
            end)
            keys:RegisterEvent("MODIFIER_STATE_CHANGED")
        end
        ready()
        return "ok"
    end,
    side=function()
        clear()
        if problem then return problem end
        show(ns.formWindow(ns.prior.lib,"Last release",380),-200)
        show(ns.formWindow(LTTLatest.copy,"Release candidate",380),200)
        return "ok"
    end,
}
-- CheckThat embeds this library too. It loads after this addon, so wait for login.
function ns.register()
    if not CheckThat then return end
    if CheckThat.Entry then
        for id,run in pairs(ns.entries) do CheckThat.Entry(name,id,run) end
    end
    if CheckThat.OnRun then
        CheckThat.OnRun(name,function(event)
            if event=="start" then report("fresh",problem or "ok") else clear() end
        end)
    end
end
