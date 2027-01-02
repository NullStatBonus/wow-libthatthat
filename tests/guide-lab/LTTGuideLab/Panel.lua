-- The control panel: a full form with four tabs and a small form for walking. Everything in it is an LTT widget.
local _,ns=...
local lib=ns.lib
local FULL,TALL,SMALL=440,540,348
local function text(parent,font,x,y,wide)
    local t=parent:CreateFontString(nil,"OVERLAY",font)
    if x then t:SetPoint("TOPLEFT",x,y) end
    if wide then t:SetWidth(wide) end
    t:SetJustifyH("LEFT")
    return t
end
local function button(parent,o)
    o.kind="button"
    return assert(lib.NewControl(parent,o))
end
local function put(v,x,y,wide)
    v.frame:ClearAllPoints()
    v.frame:SetPoint("TOPLEFT",x,y)
    if v.Resize then v.Resize(wide,28) end -- buttons in a row share exact widths
    return v.Refresh(wide)
end
-- A check box with its words beside it. The words are a button too.
local function check(parent,title,get,set,disabled)
    local f=CreateFrame("Frame",nil,parent)
    local box=assert(lib.NewControl(f,{kind="check",width=28,get=get,set=function(on) set(on and true or false) end,disabled=disabled}))
    box.frame:SetPoint("TOPLEFT")
    local b=CreateFrame("Button",nil,f)
    b:SetPoint("TOPLEFT",32,0)
    b:SetPoint("BOTTOMRIGHT")
    b.text=text(b,"GameFontHighlightSmall")
    b.text:SetAllPoints()
    b.text:SetText(title)
    b:SetScript("OnClick",function() if not (disabled and disabled()) then box.control:Click() end end)
    return {frame=f,Refresh=function(wide)
        f:SetSize(wide,28)
        box.Refresh(28)
        b.text:SetAlpha(disabled and disabled() and .55 or 1)
        return 28
    end}
end
-- Form rows -----------------------------------------------------------------
local function grid(cells)
    return {create=function(parent)
        local f,list=CreateFrame("Frame",nil,parent),{}
        for i,c in ipairs(cells) do list[i]=check(f,unpack(c)) end
        return {frame=f,Refresh=function(wide)
            for i,c in ipairs(list) do
                c.frame:SetPoint("TOPLEFT",(i-1)%2*wide/2,-math.floor((i-1)/2)*28)
                c.Refresh(wide/2-6)
            end
            local tall=math.ceil(#list/2)*28
            f:SetSize(wide,tall)
            return tall
        end}
    end}
end
local function line(get,font)
    return {create=function(parent)
        local f=CreateFrame("Frame",nil,parent)
        local t=text(f,font or "GameFontHighlightSmall",0,0)
        return {frame=f,Refresh=function(wide)
            t:SetWidth(wide)
            t:SetText(get())
            f:SetSize(wide,t:GetStringHeight())
            return t:GetStringHeight()
        end}
    end}
end
local function heading(get) return line(get,"GameFontNormal") end
local function form(panel,body,items)
    local area=assert(lib.NewScrollArea(body))
    area.frame:SetPoint("TOPLEFT",12,-8)
    local view
    view=assert(lib.NewForm(area.body,items,function() panel.Refresh() end))
    view.frame:SetPoint("TOPLEFT")
    return {frame=body,form=view,Refresh=function(wide,tall)
        local high=view.Refresh(wide-24-28)
        area.Refresh(wide-24,tall-12,high)
    end}
end
local function switch(title,key)
    return {title,function() return ns.db.settings[key]~=false end,function(on)
        if on then ns.Set(key,nil) else ns.Set(key,false) end
    end}
end
local function notesOff() return ns.db.settings.notes==false end
local function note(title,key)
    return {title,function() return ns.db.notes[key]==true end,function(on) ns.db.notes[key]=on or nil; ns.ShowNotes() end,notesOff}
end
-- The same words as in the settings of the library.
local function mapSize(title,key,help)
    return {title=title,help=help,kind="range",min=50,max=200,step=5,unit="%",exact=true,get=function() return ns.MapSize(key) end,
        set=function(v) ns.Set(key,v~=math.floor(ns.db.start*100+.5) and v/100 or nil) end}
end
local function percent(title,key,low,high)
    return {title=title,kind="range",min=low,max=high,step=5,unit="%",exact=true,
        get=function() return math.floor((ns.db.settings[key] or 1)*100+.5) end,
        set=function(v) ns.Set(key,v~=100 and v/100 or nil) end}
end
-- A button that says what it does now.
local function changing(get,run,disabled)
    return setmetatable({run=run,disabled=disabled},{__index=function(_,key) if key=="title" then return get() end end})
end

local function routes(panel,body)
    local v={frame=body}
    local all=button(body,{title="Run all",buttonStyle="gold",run=ns.RunAll})
    local before=button(body,{title="Previous",run=function() ns.Step(-1) end})
    local after=button(body,{title="Next",run=function() ns.Step(1) end})
    local swap=button(body,{title="Swap route",emphasis="secondary",run=ns.Swap})
    local step=text(body,"GameFontNormalSmall")
    step:SetPoint("TOPRIGHT",-12,-16)
    step:SetJustifyH("RIGHT")
    local title,look=text(body,"GameFontNormalSmall",16,-44,408),text(body,"GameFontHighlightSmall",16,-58,408)
    local list=assert(lib.NewList(body,{alternating=true,selected=function() return ns.Scenario().id end,select=function(id)
        for i,s in ipairs(ns.scenarios) do if s.id==id then ns.Load(i) end end
    end}))
    local label=text(body,"GameFontNormalSmall",nil,nil,210)
    local function rate(verdict,name) return button(body,{title=name,run=function() ns.Judge(verdict) end,
        selected=function() return ns.Result(ns.Scenario().id).verdict==verdict end}) end
    local good,work=rate("good","Good"),rate("work","Needs work")
    local words=assert(lib.NewControl(body,{kind="text",width=416,tip="Short note for this scenario (no names or chat)",
        scope=function() return ns.Scenario().id end,get=function() return ns.Result(ns.Scenario().id).note or "" end,
        set=function(s) ns.SetNote(s) end}))
    local hint=text(body,"GameFontDisableSmall")
    hint:SetPoint("LEFT",words.frame,"LEFT",10,0)
    hint:SetText("Short note for this scenario (no names or chat)")
    local function hinting() hint:SetShown(words.inputs.value:GetText()=="" and not words.inputs.value:HasFocus()) end
    words.inputs.value:HookScript("OnEditFocusGained",hinting)
    words.inputs.value:HookScript("OnEditFocusLost",hinting)
    local seen
    function v.Commit() words.Commit() end
    function v.Refresh(wide,tall)
        local s,i=ns.Scenario(),ns.db.current
        put(all,12,-8,84);put(before,102,-8,84);put(after,192,-8,70)
        swap.frame:SetShown(s.other~=nil)
        if s.other then put(swap,268,-8,92) end
        all.SetText(ns.runAll and "Restart all" or "Run all")
        step:SetText(i.." / "..#ns.scenarios)
        title:SetText(i..". "..s.name.." · Look for:")
        look:SetText(ns.problem or s.look)
        local top=58+look:GetStringHeight()+8
        local rows={}
        for n,c in ipairs(ns.scenarios) do
            rows[n]={id=c.id,title=n..". "..c.name,detail=c.look,trailing=ns.verdicts[ns.Result(c.id).verdict] or "—"}
        end
        list.frame:SetPoint("TOPLEFT",12,-top)
        assert(list.Render(rows,wide-24,tall-top-74))
        if seen~=s.id then seen=s.id; list.Reveal(s.id) end
        label:ClearAllPoints()
        label:SetPoint("TOPLEFT",16,-(tall-58))
        label:SetText("Feedback for #"..i)
        put(good,244,-(tall-66),80);put(work,330,-(tall-66),98)
        put(words,12,-(tall-34),wide-24)
        hinting()
    end
    return v
end
local function drawing(panel,body)
    local function locked() return not ns.guide.Status().moving end
    local function lock(on) ns.guide.Lock(on); ns.Redraw() end
    return form(panel,body,{
        {heading="What to draw"},
        grid({switch("Arrow","arrow"),switch("Lines on world map","world"),switch("Lines on minimap","minimap"),switch("Spark","spark"),
            switch("Map notes (all kinds)","notes")}),
        {description="Map notes is off. Turn it on to test each kind.",visible=notesOff},
        grid({note("Shaded quest area","area"),note("Numbered stops","numbers"),note("Flight master icons","icons"),
            note("Text labels & note","labels"),note("Danger circle","danger"),note("Extra lines (detour)","detour")}),
        {heading="Arrow size and place"},
        percent("Size","scale",25,250),
        percent("Opacity","opacity",30,100),
        grid({{"Lock position",locked,lock}}),
        {actions={changing(function() return locked() and "Move" or "Done moving" end,function() lock(not locked()) end),
            {title="Reset position",run=function() lock(true); ns.Set("position",nil); ns.Say("Position reset","The arrow is back at its default place.") end},
            {title="Default look",run=function()
                lock(true)
                for _,key in ipairs({"scale","opacity"}) do ns.db.settings[key]=nil end
                ns.Apply()
            end}}},
        {heading="Map look"},
        mapSize("World map size","worldScale","Resizes world map route lines, markers, labels, and area borders without changing quest or danger area sizes."),
        mapSize("Minimap size","minimapScale","Resizes minimap route lines, markers, labels, and area borders without changing quest or danger area sizes."),
        {actions={{title="Default sizes",run=function()
            for _,key in ipairs({"worldScale","minimapScale"}) do ns.db.settings[key]=nil end
            ns.Apply()
        end}}},
    })
end
local function control(panel,body)
    local function missing(there,name) return there and name or name.." (not installed)" end
    local tomtom=C_AddOns.IsAddOnLoaded("TomTom")
    local way=C_AddOns.IsAddOnLoaded("WaypointUI")
    local function era() return not ns.slot and "Classic Era has no game waypoint." or nil end
    return form(panel,body,{
        {heading="Who shows the way"},
        {title="Wayfinding provider",kind="choice",choices={{id="auto",title="Automatic"},
            {id="tomtom",title=missing(tomtom,"TomTom"),disabledReason=not tomtom and "TomTom is not installed." or nil},
            {id="waypointui",title=missing(way,"WaypointUI"),disabledReason=not way and "WaypointUI is not installed." or nil},
            {id="native",title=ns.slot and "Game waypoint" or "Game waypoint (not on Classic Era)",disabledReason=era()},
            {id="ltt",title="LTT arrow"}},
            get=function() return ns.db.settings.provider or "auto" end,set=function(id) ns.Set("provider",id~="auto" and id or nil) end},
        line(function() return "Active now: "..ns.Live().provider.."." end),
        {title="When the game marker shows",kind="choice",choices={{id="hide",title="Hide the LTT arrow"},{id="both",title="Show both"}},
            help=not ns.slot and "Off on Classic Era. Classic Era has no game marker." or nil,disabled=era,
            get=function() return ns.db.settings.marker or "hide" end,set=function(id) ns.Set("marker",id=="both" and id or nil) end},
        {title="Addon starting size",kind="choice",choices={{id="75",title="75%"},{id="100",title="100%"},{id="150",title="150%"}},
            help="What an addon can set for its maps. Your sizes under Drawing win. A new size makes the guides again and forgets a recorded trail.",
            get=function() return ("%d"):format(ns.db.start*100+.5) end,set=function(id) ns.SetStart(tonumber(id)/100) end},
        heading(function() return "Ownership tests · Owner: "..ns.Live().who end),
        {actions={{title="Second addon asks to guide",run=ns.Ask}}},
        {actions={changing(function() return ns.second.Active() and "Take back" or "Take over" end,ns.TakeOver),
            {title="Reload while guiding",run=ns.Reload,disabled=function() return not ns.guide.Active() and "Start a scenario first." or nil end}}},
        {actions={{title="Player sets their own pin",run=ns.PlayerPin,disabled=era},
            {title="Restore the player's pin",run=ns.RestorePin,disabled=era}}},
        line(function() return ns.message and ns.message.text or "LTT Guide Lab has asked for nothing yet." end),
        heading(function() return ("Take me back · %d points%s"):format(ns.Live().trail,ns.Recording() and " · recording" or "") end),
        {actions={changing(function() return ns.Recording() and "Stop recording" or "Start recording" end,ns.Record),
            {title="Go back",run=ns.GoBack,disabled=function()
                return not ns.Recording() and "Start recording first." or ns.Live().trail<2 and "Walk a little farther first." or nil
            end},
            {title="Clear",run=ns.ClearTrail,disabled=function() return not ns.Recording() and "Nothing is recorded." or nil end}}},
        line(function() return "Records your outdoor trail in this session only. Nothing is saved. Stop recording forgets the trail." end),
    })
end
local function status(panel,body)
    local fields={{"Who guides","who"},{"Who shows the way","provider"},{"Next stop","stop"},{"Distance","distance"},
        {"Heading difference","heading"},{"Position","place"},{"Why arrow is hidden","why"},{"Client","client"}}
    local ask=assert(lib.NewConfirmation(panel.frame))
    panel.ask=ask
    return form(panel,body,{
        {heading="Live status"},
        {create=function(parent)
            local f,values=CreateFrame("Frame",nil,parent),{}
            for i,row in ipairs(fields) do
                text(f,"GameFontDisableSmall",2,-(i-1)*19-3,130):SetText(row[1])
                values[i]=text(f,"GameFontHighlightSmall",140,-(i-1)*19-3)
                values[i]:SetWordWrap(false)
            end
            return {frame=f,Refresh=function(wide)
                local live=ns.Live()
                live.place=live.position and "Available (outdoors)" or "Unavailable"
                live.client=ns.client.." "..ns.build
                for i,row in ipairs(fields) do values[i]:SetWidth(wide-142); values[i]:SetText(live[row[2]]) end
                f:SetSize(wide,#fields*19)
                return #fields*19
            end}
        end},
        heading(function()
            local good,work=ns.Counts()
            return ("Scenario verdicts · %d good · %d needs work · %d left"):format(good,work,#ns.scenarios-good-work)
        end),
        {create=function(parent)
            local f=CreateFrame("Frame",nil,parent)
            local list=assert(lib.NewList(f,{alternating=true,select=function(id)
                for i,s in ipairs(ns.scenarios) do if s.id==id then ns.db.panel.tab="routes"; ns.Load(i) end end
            end}))
            list.frame:SetPoint("TOPLEFT")
            return {frame=f,Refresh=function(wide)
                local rows={}
                for i,s in ipairs(ns.scenarios) do
                    local r=ns.Result(s.id)
                    rows[i]={id=s.id,title=i..". "..s.name,detail=r.note,trailing=ns.verdicts[r.verdict] or "Unrated"}
                end
                assert(list.Render(rows,wide,140))
                f:SetSize(wide,140)
                return 140
            end}
        end},
        {actions={{title="Clear results",run=function()
            ask.Open({title="Clear results?",label="Cannot be undone",summary="This removes all verdicts and notes of the 15 scenarios.",
                reason="You cannot get them back.",confirmTitle="Clear results",confirm=ns.ClearResults})
        end}}},
    })
end

local function build()
    local saved=ns.db.panel
    local f=lib.NewPanel(UIParent)
    local panel={frame=f}
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:Hide()
    local name=text(f,"GameFontNormalLarge",14,-8)
    name:SetText("LTT Guide Lab")
    local tag=text(f,"GameFontDisableSmall")
    tag:SetPoint("LEFT",name,"RIGHT",8,0)
    tag:SetText(ns.client)
    local bar=CreateFrame("Frame",nil,f)
    bar:SetPoint("TOPLEFT")
    bar:SetPoint("TOPRIGHT",-92,0)
    bar:SetHeight(32)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart",function() if not saved.locked then panel.dragging=true; f:StartMoving() end end)
    bar:SetScript("OnDragStop",function()
        f:StopMovingOrSizing()
        panel.dragging=nil
        saved.position=lib.CapturePosition(f,UIParent,"TOPLEFT") or saved.position
    end)
    function panel.Close()
        panel.Commit()
        ns.guide.Lock(true)
        ns.Shut()
        saved.open=nil
        f:StopMovingOrSizing()
        panel.dragging=nil
        f:Hide()
    end
    assert(lib.NewTitleControls(f,{close=panel.Close,lock={get=function() return saved.locked==true end,
        set=function(on) saved.locked=on or nil end}}))
    local fold=assert(lib.NewGlyphButton(f,{glyph="chevron-up",title="Collapse to small bar",
        run=function() saved.small=not saved.small or nil; panel.Refresh() end}))
    fold:SetPoint("TOPRIGHT",-60,-4)

    local full,small=CreateFrame("Frame",nil,f),CreateFrame("Frame",nil,f)
    full:SetPoint("TOPLEFT",0,-32)
    full:SetSize(FULL,TALL-32)
    small:SetPoint("TOPLEFT",0,-32)
    local live=assert(lib.NewStatus(full))
    live.frame:SetPoint("TOPLEFT",12,-2)
    local tabs={{id="routes",title="Routes"},{id="drawing",title="Drawing"},{id="control",title="Control"},{id="status",title="Status"}}
    local strip=assert(lib.NewControl(full,{kind="tabs",tabStyle="underline",choices=tabs,width=FULL-24,minWidth=60,
        get=function() return saved.tab or "routes" end,set=function(id) saved.tab=id; panel.Refresh() end}))
    local pages={}
    for id,make in pairs({routes=routes,drawing=drawing,control=control,status=status}) do
        local body=CreateFrame("Frame",nil,full)
        body:Hide()
        pages[id]=make(panel,body)
    end
    local function stopName() return ns.Guiding() and "Stop" or ns.paused and "Resume" or "Start" end
    local stop=button(full,{title="Stop",emphasis="secondary",run=ns.StopOrResume})
    local shrink=button(full,{title="Small bar",emphasis="secondary",run=function() saved.small=true; panel.Refresh() end})
    local export=button(full,{title="Copy results",buttonStyle="gold",run=function()
        panel.Commit()
        panel.copy=panel.copy or assert(lib.NewCopyWindow(nil,{native=true,closeStyle="glyph",selectTitle="Select all"}))
        panel.copy.Show("export","LTT Guide Lab results",ns.Report(),"Press Ctrl+A to select everything, then Ctrl+C to copy.")
    end})

    local now,far=text(small,"GameFontNormalSmall",12,-8,226),text(small,"GameFontHighlightSmall")
    now:SetWordWrap(false)
    far:SetPoint("TOPRIGHT",-12,-8)
    far:SetJustifyH("RIGHT")
    local look=text(small,"GameFontHighlightSmall",12,-26,SMALL-24)
    local back=button(small,{title="Previous",run=function() ns.Step(-1) end})
    local on=button(small,{title="Next",run=function() ns.Step(1) end})
    local halt=button(small,{title="Stop",emphasis="secondary",run=ns.StopOrResume})
    local function rate(verdict,title) return button(small,{title=title,run=function() ns.Judge(verdict) end,
        selected=function() return ns.Result(ns.Scenario().id).verdict==verdict end}) end
    local good,work=rate("good","Good"),rate("work","Needs work")

    function panel.Commit() pages.routes.Commit() end
    function panel.Refresh()
        if not f:IsShown() or panel.busy then return end
        panel.busy=true
        local info=ns.Live()
        full:SetShown(not saved.small)
        small:SetShown(saved.small==true)
        fold.SetGlyph(saved.small and "chevron-down" or "chevron-up",saved.small and "Expand full panel" or "Collapse to small bar")
        if saved.small then
            now:SetText(("%d/%d · %s"):format(ns.db.current,#ns.scenarios,ns.Scenario().name))
            far:SetText(info.short)
            look:SetText(ns.problem or "Look for: "..ns.Scenario().look)
            local y=26+look:GetStringHeight()+8
            put(back,12,-y,104);put(on,122,-y,104);put(halt,232,-y,104)
            halt.SetText(stopName())
            put(good,12,-y-34,159);put(work,177,-y-34,159)
            f:SetSize(SMALL,32+y+34+28+10)
            small:SetSize(SMALL,f:GetHeight()-32)
        else
            f:SetSize(FULL,TALL)
            local kind=info.state=="arrived" and "success" or (ns.problem or info.state~="active") and "warning" or "info"
            local y=2+live.Render(FULL-24,kind,"Guide",info.provider.." · "..info.short..(info.arrow and " · Arrow shown" or " · Arrow hidden"))+4
            local gone,bad=ns.Counts()
            tabs[1].title="Routes "..ns.db.current.."/"..#ns.scenarios
            tabs[4].title="Status "..gone+bad.."/"..#ns.scenarios
            y=y+put(strip,12,-y,FULL-24)
            local tall=TALL-32-y-40
            for id,page in pairs(pages) do
                local open=id==(saved.tab or "routes")
                page.frame:SetShown(open)
                if open then
                    page.frame:SetPoint("TOPLEFT",0,-y)
                    page.frame:SetSize(FULL,tall)
                    page.Refresh(FULL,tall)
                end
            end
            local foot=-(TALL-32-34)
            put(stop,12,foot,84);put(shrink,102,foot,84);put(export,FULL-12-116,foot,116)
            stop.SetText(stopName())
        end
        if not panel.dragging then
            local p=lib.FitPosition(f,UIParent,saved.position or {point="TOPLEFT",x=16,y=-90})
            f:ClearAllPoints()
            f:SetPoint(p and p.point or "TOPLEFT",UIParent,p and p.point or "TOPLEFT",p and p.x or 16,p and p.y or -90)
        end
        panel.busy=nil
    end
    -- Distance and heading change all the time. Draw them four times each second while the panel shows.
    local wait=0
    f:SetScript("OnUpdate",function(_,passed)
        wait=wait+passed
        if wait<.25 then return end
        wait=0
        local info=ns.Live()
        local sign=info.short..info.why..info.provider..info.trail..info.who..info.stop..tostring(info.moving)
        if sign~=panel.sign and not (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) then panel.sign=sign; panel.Refresh() end
    end)
    f:SetScript("OnShow",function() panel.Refresh() end)
    return panel
end
function ns.Open()
    ns.panel=ns.panel or build()
    ns.db.panel.open=true -- a reload opens the panel again
    ns.Opened()
    ns.panel.frame:Show()
end
