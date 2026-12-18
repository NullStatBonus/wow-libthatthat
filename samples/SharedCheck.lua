-- Disposable 1.0.10 review. All examples are isolated from the installed hosts.
local _,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local window,tabs,area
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
        end
        broken=true
        shell.Open(id)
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
    local tint,marked,badge=15,true,true
    return {widget(function(p)
        local frame=CreateFrame("Frame",nil,p)
        local slots={}
        for i=1,2 do
            local icon=frame:CreateTexture(nil,"ARTWORK")
            icon:SetSize(54,54)
            icon:SetPoint("TOPLEFT",(i-1)*72,0)
            slots[i]={icon=icon,a=lib.NewIconOverlay(icon),b=lib.NewIconOverlay(icon)}
        end
        return {frame=frame,Refresh=function()
            for _,s in ipairs(slots) do
                s.icon:SetTexture(marked and 134459 or 132903)
                if marked then s.a.Update({color={1,.7,0},opacity=tint/100,border=true}) else s.a.Clear() end
                if badge then s.b.Update({color={1,0,0},opacity=1,tint=false,badge="!",corner=true}) else s.b.Clear() end
            end
            return 56
        end}
    end),{kind="range",title="Gold tint",unit="%",min=0,max=100,get=function()return tint end,
        set=function(v)tint=v;window.Refresh()end},
        actions(button("Recycle slot",function()marked=not marked;window.Refresh()end),
            button("Toggle badge",function()badge=not badge;window.Refresh()end))}
end
function build.Tooltips()
    local sections=lib.NewTooltipSections()
    local shift,other,extra=false,false,true
    sections.Register("KeepThat","item",1,function()
        return {heading="Blacksmithing",rows={{label="Owned",value="12 / 30"},{label="Remaining",value="18",shift=true}}}
    end)
    sections.Register("SellThat","item",2,function()
        if extra then return {heading="SellThat",rows={{label="Market value",value="2g 45s"}},status="Hold"} end
    end)
    sections.Register("ClosestVendor","item",3,function()
        if extra then return {heading="Closest Vendor",rows={{label="Vendor value",value="15s"}}} end
    end)
    return {actions(button("Toggle Shift",function()shift=not shift;window.Refresh()end),
        button("Change item",function()other=not other;window.Refresh()end),
        button("Toggle providers",function()extra=not extra;window.Refresh()end)),
        widget(function(p)
            local f=CreateFrame("Frame",nil,p)
            local text=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
            text:SetPoint("TOPLEFT")
            text:SetJustifyH("LEFT")
            local lines
            function f:AddLine(line)table.insert(lines,"|cffffcc66"..line.."|r")end
            function f:AddDoubleLine(k,v)table.insert(lines,k.."    "..v)end
            return {frame=f,Refresh=function(w)
                lines={other and "Runecloth" or "Arcanite Bar","Crafting material"," "}
                sections.Render(f,other and 2 or 1,shift)
                text:SetWidth(w)
                text:SetText(table.concat(lines,"\n"))
                return text:GetStringHeight()+10
            end}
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
    window.Open()
end
