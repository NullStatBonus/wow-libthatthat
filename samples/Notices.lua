-- Host examples for UX-4 and UX-5. No communication between installed addons.
local _,ns=...
local ux=ns.UX
function ux.Channels(host,old,existing)
    if old.channels then return old.channels end
    local c={}
    if host=="DDT" then
        c.style=old.alertStyle or (existing and "warning" or "toast")
        c.visual=old.alertsEnabled~=false and old.alertBanner~=false
        c.audio=old.alertsEnabled~=false
        c.sound,c.channel=old.alertSound or "raidwarning",old.alertChannel or "Master"
        c.recap=old.alertChat~=false
    elseif host=="CV" then
        c.style=old.notificationStyle or (existing and "warning" or "toast")
        c.visual=old.autoNotice~=false
        c.audio=c.visual
        c.sound=old.remindSound or "whisper" -- preserve the client's default routing
        c.recap=old.chat~=false
    else
        c.style="toast"
        c.visual=old.toast==true
        c.audio=c.visual
        c.sound,c.channel=old.toastSound or "auction",old.toastSoundChannel or "Master"
        c.recap=false
    end
    return c
end

-- One condition per owner. A new purchase attempt has a new ID.
function ux.Conditions(emit)
    local active,deferred
    local function observe(id,scope,combat)
        if not id then active,deferred=nil,nil;return end
        if active and active.id==id and active.scope==scope then return end
        active={id=id,scope=scope}
        deferred=combat and active or nil
        if not combat then emit(id) end
    end
    local function resume(id,scope)
        local event=deferred
        deferred=nil
        if event and event==active then
            if event.id==id and event.scope==scope then emit(id) else active=nil end
        end
    end
    return observe,resume
end

ux.Page("Alerts",function(window)
    local c=ux.Channels("DDT",{alertsEnabled=false,alertChat=true,alertChannel="SFX"},true)
    local loaded,muted=true,false
    local count={sound=0,visual=0,chat=0,question=0}
    local queue,warning
    local prompt=ux.lib.NewConfirmation(window.frame)
    local function play(id,route)
        if muted or id~="raidwarning" or not loaded then return false end
        count.sound=count.sound+1
        count.route=route
        if not PlaySound(8959,route) then return false,"Sound unavailable. Check the selected channel." end
        return true
    end
    local function refresh()
        ux.Refresh()
    end
    local function show()
        if c.visual then
            count.visual=count.visual+1
            if c.style=="toast" then queue.Push({title="Sample · Low ammo",subtitle="32 arrows left."})
            else warning="Low ammo · 32 arrows left." end
        end
        if c.audio then play(c.sound,c.channel) end
        if c.recap then count.chat=count.chat+1 end
        refresh()
    end
    local observe=ux.Conditions(show)
    local function reset()
        queue.Cancel();warning=nil
        observe(nil)
        refresh()
    end
    local function flag(key,label)
        return {kind="check",title=label,get=function()return c[key] end,
            set=function(v)
                c[key]=v
                if key=="visual" and not v then queue.Cancel();warning=nil end
                refresh()
            end}
    end
    ux.alert={state=c,count=count,warning=function()return warning end}
    return {
        {heading="DDT upgrade · Recap on, alerts off"},
        flag("visual","Show on screen"),flag("audio","Play a sound for live events"),flag("recap","Include in recap"),
        {kind="choice",title="Style",choices={{id="toast",title="Toast"},{id="warning",title="Warning"}},
            get=function()return c.style end,set=function(v)c.style=v;queue.Cancel();warning=nil;refresh()end},
        {create=function(parent)
            local picker=ux.lib.NewSoundPicker(parent,{
                sounds=function()
                    local list={{id="none",title="None",silent=true}}
                    if loaded then list[2]={id="raidwarning",title="Raid warning"} end
                    return list
                end,channels={{id="SFX",title="Effects"},{id="Master",title="Master"}},
                get=function(k)return c[k]end,set=function(k,v)c[k]=v;refresh()end,
                muted=function()if muted then return "Channel muted" end end,play=play})
            ux.alert.picker=picker
            return picker
        end},
        ux.Actions("Toggle mute",function()muted=not muted;refresh()end,
            "Toggle availability",function()loaded=not loaded;refresh()end),
        ux.Actions("Low ammo",function()observe("ammo",1,false)end,"Resolve",reset,
            "Guarded purchase",function()
                local function close()count.question=count.question+1;refresh()end
                prompt.Open({title="Buy 200 arrows for 5s?",summary="One bundle · 500 copper",
                    label="Save your gold",reason="The guard works even with all notices muted.",
                    confirmTitle="Buy once",cancelTitle="Cancel",confirm=close,cancel=close})
            end),
        ux.Status(function()
            return "info","Events",("Visual %d · Sound calls %d · Recap %d · Questions answered %d"):format(
                count.visual,count.sound,count.chat,count.question)
        end),
        ux.Status(function()return "warning","Sample",warning or "No active warning." end),
        {create=function(parent)
            local f=CreateFrame("Frame",nil,parent)
            queue=ux.lib.NewToastQueue(f,280,1,{duration=4,fade=.5,limit=1})
            ux.alert.queue=queue
            return {frame=f,Refresh=function(w)queue.Refresh(math.min(w,320));return 92 end}
        end}
    },function()prompt.Close();reset()end
end)

-- Three independent local queues in an isolated test scene. No shared runtime
-- controller. Each example owns a corner, its own expiration and its own fallback.
function ux.NoticeTrial(parent)
    local trial={rows={},deferred={}}
    local definitions={
        {"TOPLEFT","KeepThat · 8 bars",280},
        {"TOPRIGHT","Low ammo · 32 arrows",280},
        {"BOTTOMLEFT","Save your gold",320},
    }
    local scale=1
    for i=1,3 do
        local anchor=CreateFrame("Frame",nil,parent)
        anchor:EnableMouse(false)
        local queue=ux.lib.NewToastQueue(anchor,280,2,{duration=4,glide=.2,fade=.5,limit=1,
            appearance=function()return {scale=scale,background=.95} end})
        trial.rows[i]={anchor=anchor,queue=queue}
    end
    function trial.cancel()
        trial.deferred={}
        for _,row in ipairs(trial.rows) do row.queue.Cancel();row.anchor:Hide() end
    end
    function trial.show(size,translation,burst,skip,prompt)
        trial.cancel()
        scale=size
        local w,h=parent:GetWidth(),parent:GetHeight()
        local gap=12*scale+8 -- entry glide and breathing room
        for i,d in ipairs(definitions) do
            if i~=skip then
                local row=trial.rows[i]
                local q,anchor=row.queue,row.anchor
                local width=math.min(d[3]*scale,w-2*gap)
                if width<120 then width=120 end
                q.Refresh(width)
                q.Push({title=d[2],subtitle=translation or "Sample"})
                if burst and i==1 then
                    q.Push({text="Sample · Silk Cloth × 2"})
                    q.Push({text="Sample · Runecloth × 3"})
                end
                local height=q.stack.height
                -- The two upper regions never cross the center line. When narrow,
                -- the informational loot summary yields to the low-ammo warning.
                local maxHeight=(h-(prompt or 0))/2-16
                if i==3 and height>maxHeight then
                    q.Cancel()
                    q.Push({text="Sample · Save your gold"})
                    height=q.stack.height
                end
                if width+2*gap>w or height>maxHeight or (i==1 and width+gap>w/2-4) then
                    q.Cancel()
                    trial.deferred[i]=true
                else
                    anchor:SetSize(width,height)
                    anchor:ClearAllPoints()
                    anchor:SetPoint(d[1],parent,d[1],i==2 and -gap or gap,i==3 and 8 or -8)
                    anchor:Show()
                end
            end
        end
    end
    return trial
end

ux.Page("Corners",function(window)
    local trial=ux.NoticeTrial(UIParent)
    local dialog=ux.lib.NewConfirmation(window.frame)
    local function stop()trial.cancel() end
    local function show(scale,text,burst)
        trial.show(scale,text,burst,nil,dialog.frame:IsShown() and dialog.frame:GetHeight())
    end
    local function question()
        trial.cancel()
        dialog.Open({title="Buy 200 arrows for 5s?",summary="One bundle · 500 copper",
            label="Sample",reason="The question and both buttons must stay clear.",
            confirmTitle="Buy once",cancelTitle="Cancel",confirm=stop,cancel=stop})
        show(1,nil,true)
    end
    ux.trial,ux.noticeQuestion=trial,dialog
    return {{heading="Compare three independent sample queues"},
        ux.Status(function()return "info","Look","Loot appears at upper left, low ammo at upper right and a warning at lower left. Crowded examples yield to the question."end),
        ux.Actions("Three notices",function()show(1)end,"Translated burst",function()
            show(1,"Besuche einen Händler, um deine Vorräte aufzufüllen.",true)
        end,"With purchase",question),
        ux.Actions("50%",function()show(.5)end,"200%",function()show(2)end,"Dismiss notices",stop)
    },function()dialog.Close();stop()end
end)
