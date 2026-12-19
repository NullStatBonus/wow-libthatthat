-- Disposable 1.0.12 review. All examples are isolated from the installed hosts.
local _,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local window,tabs,area,recovery
local selected,width,status="Recovery",760,"Synthetic data. Changes last until reload."
local pages,build={},{}
local function show(text) status=text;window.Refresh() end
local function button(title,run) return {title=title,run=run} end
local function actions(...) return {actions={...}} end
local function widget(create) return {create=create} end
local function message(text,visible)
    return {visible=visible,create=function(p)
        local note=lib.NewStatus(p)
        note.Refresh=function(w)return note.Render(w,"info","Review",text)end
        return note
    end}
end
local items={{title="Arcanite Bar ×1",subtitle="Blacksmithing · Endgame",icon=134459},
    {title="Runecloth ×20",subtitle="Tailoring · Leveling",icon=132903},
    {title="Thorium Bar ×5",subtitle="Engineering · Blacksmithing",icon=133234}}
local function style(scale,color)
    return {scale=scale/100,color=color or {.1,.19,.26},accent={1,.8,.3},titleFont="GameFontNormalLarge"}
end
local function preview(read)
    return widget(function(p)
        local anchor=CreateFrame("Frame",nil,p)
        local stack=lib.NewToastStack(anchor,320,1)
        return {frame=anchor,Refresh=function(w)
            local opts=read()
            assert(stack.SetWidth(w))
            assert(stack.Render({items[1]},opts.background or 1,1,1,opts))
            return stack.height
        end}
    end)
end
function build.Recovery()
    local shell,broken
    local function open(id)
        if not shell then
            local why
            shell,why=lib.NewSettingsWindow({app="LTTReleaseCheck",title="KeepThat",scope=function()return "Leveling"end,
                recovery={report=function(_,phase)show("Failure contained during "..phase)end},
                pages={{id="home",title="Home",help="Select Appearance or Integrations.",render=function()return 1 end},
                    {id="appearance",title="Appearance",help="Retry to restore this page.",render=function(parent)
                        if broken then broken=false;error("Synthetic getter failure") end
                        parent.note=parent.note or lib.NewStatus(parent)
                        parent.note.frame:SetPoint("TOPLEFT")
                        return parent.note.Render(parent:GetWidth(),"success","Appearance","Recovered in the same window.")
                    end},
                    {id="integration",title="Integrations",render=function()error("Persistent failure")end}}})
            if not shell then return show("Enable an addon with Ace3 for this test ("..tostring(why)..").") end
            recovery=shell
            shell.frame:HookScript("OnHide",function()window.Open()end)
        end
        broken=true
        window.Close()
        if not shell.Open(id) and not shell.frame:IsShown() then window.Open() end
    end
    return {message("Enable an Ace3 host such as KeepThat. Appearance fails once. Integrations always fails."),
        actions(button("Appearance",function()open("appearance")end),button("Integrations",function()open("integration")end))}
end
local function sound(fixed)
    local state={sound=fixed and "warning" or "pack",channel="Master"}
    local loaded,muted=true,false
    local function list()
        local sounds={{id="none",title="None",silent=true},{id="warning",title="Raid warning"}}
        if loaded then sounds[3]={id="pack",title="Demo pack · Ready check"} end
        return sounds
    end
    return widget(function(p)
        return lib.NewSoundPicker(p,{sounds=list,channel="SFX",
            channels=not fixed and {{id="Master",title="Master"},{id="SFX",title="SFX"}} or nil,
            get=function(k)return state[k]end,set=function(k,v)state[k]=v end,
            muted=function()if muted then return "Channel muted" end end,
            play=function(id,ch)
                local ok=PlaySound(id=="warning" and 8959 or 8960,ch)
                if not ok then return false,"Playback unavailable on "..ch..". Check game sound settings." end
            end})
    end),actions(button("Toggle pack",function()loaded=not loaded;window.Refresh()end),
        button("Toggle mute",function()muted=not muted;window.Refresh()end))
end
function build.Forms()
    local sell,enabled,scale,price,rule=false,true,100,124000,"ask"
    local function kt()return not sell end
    local function st()return sell end
    local cue=sound()
    local form={actions(button("KeepThat",function()sell=false;window.Refresh()end),
        button("SellThat",function()sell=true;window.Refresh()end)),
        {heading="Loot notifications"},preview(function()return style(scale)end),cue,
        actions(button("Preview tooltip",function()tabs.buttons[7]:Click()end),
            button("Preview icon tint",function()tabs.buttons[6]:Click()end)),
        {kind="check",title="Show loot notifications when materials are collected",get=function()return enabled end,
            set=function(v)enabled=v;window.Refresh()end},
        message("Notifications are off. Preview stays available.",function()return not sell and not enabled end),
        {kind="range",title="Preview scale",min=50,max=200,step=5,unit="%",get=function()return scale end,
            set=function(v)scale=v;window.Refresh()end},
        {heading="Item price",visible=st},
        {kind="money",title="Minimum price",arrows=true,visible=st,get=function()return price end,
            set=function(v)price=v;show(price.." copper")end},
        {kind="choice",title="Sale rule",visible=st,choices={{id="ask",title="Ask first"},{id="hold",title="Hold"}},
            get=function()return rule end,set=function(v)rule=v;window.Refresh()end},
        message("This item will be held.",function()return sell and rule=="hold" end)}
    for i=2,8 do if not form[i].visible then form[i].visible=kt end end
    return form
end
function build.Color()
    local colors={{0,0,0},{.9,.65,.2}}
    local draft
    local function swatch(i,title)
        return {kind="color",title=title,pick=true,get=function()return colors[i]end,
            previewColor=function(v,done)
                draft=nil
                if not done then draft={i,v} end
                window.Refresh()
            end,set=function(v)colors[i]=v;show("Accepted once")end}
    end
    return {preview(function()
        local opts=style(100,draft and draft[1]==1 and draft[2] or colors[1])
        opts.accent=draft and draft[1]==2 and draft[2] or colors[2]
        return opts
    end),swatch(1,"KeepThat background"),swatch(2,"SellThat accent")}
end
function build.Sound()
    local cue,buttons=sound()
    local warning=sound(true)
    return {{heading="KeepThat"},cue,buttons,{heading="Don’t Do That · SFX"},warning}
end
function build.Toasts()
    local queue,sample,session,point,alpha
    alpha=90
    local function appearance()
        local opts=style(100)
        opts.background=alpha/100
        return opts
    end
    local function apply()
        sample:ClearAllPoints()
        if point then sample:SetPoint(unpack(point)) else sample:SetPoint("CENTER",UIParent,"CENTER",0,160) end
    end
    local move=lib.NewMove({owner=function()return 1 end,locked=function()return false end,
        preview=function()apply();sample:Show()end,stop=function()sample:StopMovingOrSizing()end,
        candidate=function()return {sample:GetPoint()} end,commit=function(v)point=v end,
        apply=apply,finish=function()session=nil;sample:Hide()end})
    local function push(n)for i=1,n do queue.Push(items[(i-1)%3+1]) end end
    return {actions(button("Show one",function()push(1)end),button("Burst of six",function()push(6)end),
        button("Cancel all",function()queue.Cancel()end)),
        actions(button("Move sample",function()session=move.Begin()end),
            button("Done",function()move.Done(session)end),button("Cancel",function()move.Cancel(session)end),
            button("Reset position",function()point=nil;apply()end)),
        {title="Background",kind="range",unit="%",min=0,max=100,step=5,get=function()return alpha end,
            set=function(v)alpha=v;window.Refresh()end},preview(appearance),
        widget(function(p)
            local anchor=CreateFrame("Frame",nil,p)
            sample=CreateFrame("Frame",nil,UIParent)
            sample:SetFrameStrata("FULLSCREEN_DIALOG")
            sample:SetMovable(true)
            sample:EnableMouse(true)
            sample:RegisterForDrag("LeftButton")
            sample:SetScript("OnDragStart",sample.StartMoving)
            sample:SetScript("OnDragStop",sample.StopMovingOrSizing)
            sample:Hide()
            local stack=lib.NewToastStack(sample,320,1)
            queue=lib.NewToastQueue(anchor,320,3,{limit=2,duration=3,fade=.45,glide=.25,appearance=appearance,
                notify=function(_,event)if event=="discard" then show("Queue full. One discarded.") end end})
            anchor:SetScript("OnHide",function()if session then move.Cancel(session) end end)
            return {frame=anchor,Refresh=function(w)
                stack.SetWidth(w)
                stack.Render({items[1]},alpha/100,1,1,appearance())
                sample:SetSize(w,stack.height)
                queue.Refresh(w)
                return math.max(240,stack.height*3+16)
            end}
        end)}
end
function build.Overlays()
    local tint,state,bank=65,1,false
    local function strength(value)
        return button(value.."%",function()
            tint,state=value,1
            show("Arcanite Bar ×12 · Gold tint "..value.."%")
        end)
    end
    return {message("Compare 0% and 100% gold tint on the four sample icons. Each strength restores the marked stack."),
        actions(strength(0),strength(15),strength(65),strength(100)),
        widget(function(p)
            local frame=CreateFrame("Frame",nil,p)
            local slots={}
            for i,name in ipairs({"Blizzard","Baganator","Bagnon","EllesmereUI Bags"}) do
                local slot=CreateFrame("Button",nil,frame)
                slot:SetSize(58,58)
                local icon=slot:CreateTexture(nil,"BORDER")
                icon:SetSize(58,58)
                icon:SetPoint("CENTER",slot,"CENTER")
                local host=slot
                if i==4 then
                    host=CreateFrame("Frame",nil,slot)
                    host:SetSize(58,58)
                    host:SetPoint("CENTER",slot,"CENTER")
                    host:SetFrameLevel(slot:GetFrameLevel()+3)
                end
                local count=host:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
                count:SetPoint("BOTTOMRIGHT",-3,3)
                local caption=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
                caption:SetPoint("TOP",slot,"BOTTOM",0,-6)
                caption:SetText(name)
                slot:SetScript("OnClick",function()show(name.." · Click received")end)
                local mark=assert(lib.NewIconOverlay(i==4 and host or icon,
                    {parent=host,tintLayer=i==4 and "BACKGROUND" or "ARTWORK",tintSublevel=1}))
                slots[i]={button=slot,icon=icon,count=count,mark=mark,border=lib.NewIconOverlay(slot)}
            end
            ns.slots=slots
            return {frame=frame,Refresh=function(w)
                local cols=w<520 and 2 or 4
                for i,s in ipairs(slots) do
                    s.button:ClearAllPoints()
                    s.button:SetPoint("TOPLEFT",((i-1)%cols+.5)*w/cols-29,-math.floor((i-1)/cols)*96)
                    s.count:SetText(({"12","","3"})[state])
                    s.icon:SetTexture(({134459,nil,132903})[state])
                    if state==1 then
                        s.mark.Update({color={1,.65,0},opacity=tint/100,blend="BLEND"})
                    else s.mark.Clear() end
                    if state==2 then s.border.Clear()
                    else s.border.Update({tint=false,color={.25,.62,1},opacity=1,border=true,corner=true}) end
                end
                return 96*4/cols
            end}
        end),
        actions(button("Recycle slot",function()state=state%3+1;show(({"Arcanite Bar","Empty","Runecloth"})[state])end),
            button("Move bags / bank",function()bank=not bank;show(bank and "Bank" or "Bags")end))}
end

function build.Tooltips()
    return {message("Hover Arcanite Bar. Press and release either Shift without moving. Stock and Recipe should appear together. The price stays visible."),
        widget(function(p)
            local f=CreateFrame("Button",nil,p)
            local text=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
            text:SetPoint("CENTER")
            text:SetText("|T134459:36|t  Arcanite Bar ×12")
            local tips=lib.ItemTooltips
            local tip=GameTooltip
            local detach,removeStock,removePrice
            local function leave()
                if not detach then return end
                detach();removeStock();removePrice()
                detach=nil
                if tip:IsOwned(f) then tip:Hide() end
            end
            local function enter()
                if detach then return end
                detach=tips.AttachWithShift(tip,function(t,id)
                    if id==12360 and t:IsOwned(f) then t:SetHyperlink("item:12360") end
                end)
                if not detach then return show("Native item tooltip unavailable") end
                removeStock=tips.Register("LTTReleaseCheck","stock",10,function(id)
                    if id==12360 and tip:IsOwned(f) then
                        return {heading="KeepThat · Blacksmithing",separator=true,rows={
                            {label="Stock",value="12",shift=true},
                            {label="Recipe",value="Arcanite Reaper",shift=true}}}
                    end
                end)
                removePrice=tips.Register("LTTReleaseCheck","price",20,function(id)
                    if id==12360 and tip:IsOwned(f) then
                        return {rows={{label="SellThat",value="2g 45s"}}}
                    end
                end)
                tip:SetOwner(f,"ANCHOR_RIGHT")
                tip:SetHyperlink("item:12360")
                tip:Show()
            end
            f:SetScript("OnEnter",enter)
            f:SetScript("OnLeave",leave)
            f:SetScript("OnHide",leave)
            ns.hover=f
            return {frame=f,Refresh=function()return 84 end}
        end)}
end
local function render(body,w,view)
    if not tabs then
        local choices={}
        for _,name in ipairs({"Recovery","Forms","Color","Sound","Toasts","Overlays","Tooltips"}) do
            table.insert(choices,{id=name,title=name})
        end
        area=lib.NewScrollArea(body)
        tabs=lib.NewControl(body,{kind="tabs",choices=choices,minWidth=100,get=function()return selected end,
            set=function(id)
                pages[selected].frame:Hide()
                selected=id
                area.frame:SetVerticalScroll(0)
                window.Refresh()
            end})
        tabs.frame:SetPoint("TOPLEFT")
        ns.sharedTabs=tabs
    end
    local y=tabs.Refresh(w)+12
    area.frame:SetPoint("TOPLEFT",0,-y)
    local page=pages[selected]
    if not page then
        local list=build[selected]()
        table.insert(list,1,actions(button("320",function()width=320;window.Refresh()end),
            button("480",function()width=480;window.Refresh()end),button("760",function()width=760;window.Refresh()end)))
        page=lib.NewForm(area.body,list,function()window.Refresh()end)
        page.frame:SetPoint("TOPLEFT")
        pages[selected]=page
    end
    ns.sharedPage=page
    page.frame:Show()
    local height=page.Refresh(math.min(width,w-28))
    area.Refresh(w,math.max(48,view.scroll:GetHeight()-y),height)
    return y+area.frame:GetHeight()
end
SLASH_LTTRELEASECHECK1="/lttcheck"
SlashCmdList.LTTRELEASECHECK=function()
    if not window then
        window=assert(lib.NewWindow({title="LibThatThat · active minor "..minor,width=846,height=610,
            status=function()return status end,render=render}))
        ns.shared=window
    end
    if recovery and recovery.frame:IsShown() then recovery.Close();return end
    window.Open()
end

-- Pure formatting in the library, local dispatch in this disposable host.
SLASH_LTTCHATCHECK1="/lttchat"
SlashCmdList.LTTCHATCHECK=function(command)
    local active=LibStub:GetLibrary("LibThatThat-1.0")
    local function show(title,...)
        local line=active.FormatChatLine(title,...)
        if line then DEFAULT_CHAT_FRAME:AddMessage(line) end
    end
    if command=="empty" then
        show("KeepThat","")
    elseif command=="invalid" then
        show("SellThat","Selected 20 × ",{link="|Hitem:12360"})
    elseif command=="long" then
        show({title="Closest Vendor",color="33ffcc"},"Unbekannter Befehl. Gib /cvn help ein, um die Liste der verfügbaren Befehle anzuzeigen.")
    elseif command=="log" then
        local log=assert(active.NewLogger({addon="LTTReleaseCheck",entries={},level="TRACE"}))
        log.Trace("Sample","Simulated visit started")
        log.Debug("Sample","Scan complete")
        log.Info("Sample","Found %d stacks",2)
        log.Warn("Sample","Example bag is full")
        log.Error("Sample","Simulated item lookup failed")
        log.Fatal("Sample","Simulation stopped")
        log.HandleCommand(command,{show=function(history)
            for _,line in ipairs(history.Lines()) do DEFAULT_CHAT_FRAME:AddMessage(line) end
        end})
    else
        show({title="Closest Vendor",color="33ffcc"},"Unknown command. Type /cvn help.")
        show({title="Don't Do That",color="ff6666"},"Debug recording on. Repeat the issue, then type /ddt log.")
        show({title="SellThat",color="eebe6a"},"Selected 20 × ",{link="|cff1eff00|Hitem:12360|h[Arcanite Bar]|h|r"})
        show("KeepThat","Profile |cffff0000Bank|r selected.")
    end
end
