-- "/guidelab changes": one row for each change of LibThatThat 1.0.22. Every case uses only public functions and saves nothing.
local folder,ns=...
local lib=ns.lib
local main,cases
local steps={back="Back",skip="Skip",next="Next",finish="Finish"}
local icons={"INV_Misc_Bag_08","INV_Potion_54","INV_Sword_04","INV_Misc_Gem_01"}
local function text(parent,font,x,y,wide)
    local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlightSmall")
    t:SetJustifyH("LEFT")
    if x then t:SetPoint("TOPLEFT",x,y) end
    if wide then t:SetWidth(wide) end
    return t
end
local function button(parent,title,run)
    return assert(lib.NewControl(parent,{kind="button",title=title,run=run}))
end
-- Redraw the list, but not once more from inside a redraw. Then scroll the row of c into view.
local function redraw(c)
    if not main or main.busy or not main.frame:IsShown() then return end
    main.busy=true
    main.Refresh()
    if c then
        local top,tall,seen=c.top,c.tall,main.scroll:GetHeight()
        local at=main.scroll:GetVerticalScroll()
        main.scroll:SetVerticalScroll(math.min(top,math.max(at,top+tall-seen)))
    end
    main.busy=nil
end
local function off(c)
    if not c.on then return end
    c.on=nil -- first, because closing a window comes back here
    c.clear()
    redraw()
end
local function on(c)
    c.on,c.note=true,nil
    c.start()
    redraw(c)
end
local function clearAll()
    for _,c in ipairs(cases) do off(c);c.note=nil end
    redraw()
end
-- Put a window beside the list, or at the right edge of the screen when it has no room there.
local function beside(f,down)
    local wide=f:GetWidth()*f:GetScale()
    local x=math.max(0,math.min(main.frame:GetRight()-UIParent:GetLeft()+12,UIParent:GetWidth()-wide-4))
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",x/f:GetScale(),-(down or 60)/f:GetScale())
end
-- The window of a case. When the player closes it, the case ends.
local function window(c,o)
    local closed=o.closed
    o.closed=function(view,why)
        if c.swapping then return end
        if closed then closed(why) end
        off(c)
    end
    return assert(lib.NewWindow(o))
end
-- A window body that holds only words. They can change.
local function wording(get)
    local t
    return function(body,width)
        t=t or text(body,"GameFontHighlight",0,0)
        t:SetWidth(width)
        t:SetText(type(get)=="function" and get() or get)
        return t:GetStringHeight()+4
    end
end

-- 1: text opacity 0 in Settings and in a question ------------------------------
local function readableText(c)
    local themes=assert(lib.NewThemes({get=function() return "frostguard" end,set=function() end,look=function() return {textOpacity=0} end}))
    local page,ask,form
    local function question()
        assert(ask.Open({title="Sample question",summary="Can you read this question?",label="Note",reason="Nothing happens.",
            confirmTitle="Yes, I can",confirm=function() end}))
    end
    page=assert(lib.NewSettingsWindow({native=true,app="LTTGuideLabReadable",title="Sample settings",style=themes.Style(),width=600,height=430,pages={
        {id="home",title="Sample page",render=function(body,width)
            form=form or assert(lib.NewForm(body,{{heading="Saved text opacity: 0%"},{description="Every word here must stay easy to read."},
                {kind="check",title="Sample check",help="This help text must stay readable too.",get=function() return true end,set=function() end},
                {actions={{title="Open question",run=question}}}}))
            form.frame:SetPoint("TOPLEFT")
            return form.Refresh(width)
        end}}}))
    ask=assert(lib.NewConfirmation(page.frame,{style=themes.Style()}))
    page.frame:HookScript("OnHide",function() off(c) end)
    return {open=function() assert(page.Open());beside(page.frame) end,close=function() ask.Close();page.Close() end,frame=page.frame,question=ask}
end

-- 2: readable colors on a light background ------------------------------------
local function readableColors(c)
    local list={}
    local function show(readable)
        c.swapping=true
        for _,w in pairs(list) do w.Close() end
        c.swapping=nil
        list[readable].Open()
        beside(list[readable].frame)
    end
    for _,readable in ipairs({true,false}) do
        local themes=assert(lib.NewThemes({readable=readable,get=function() return "classic" end,set=function() end,look=function() return {color={.9,.85,.7}} end}))
        local form
        list[readable]=window(c,{title="Readable colors: "..(readable and "on" or "off"),width=480,height=330,style=themes.Style(),
            actions={{title="Readable on",run=function() show(true) end},{title="Readable off",run=function() show(false) end}},
            status=function() return "Light background, readable = "..tostring(readable) end,
            render=function(body,width)
                form=form or assert(lib.NewForm(body,{{heading="Sample heading"},{description="Sample description on a light background."},
                    {kind="check",title="Sample option",help="Sample help text",get=function() return true end,set=function() end}}))
                form.frame:SetPoint("TOPLEFT")
                return form.Refresh(width)
            end})
    end
    return {open=function() show(true) end,close=function() for _,w in pairs(list) do w.Close() end end,windows=list}
end

-- 3: a window that fits the screen --------------------------------------------
local function fits(c)
    local w
    local wide,tall=480,320
    local function fit(o)
        assert(lib.FitWindow(w.frame,o))
        w.Refresh()
    end
    w=window(c,{title="Window that fits",width=wide,height=tall,render=wording(function()
            local a,b=lib.WindowSize(w.frame)
            return ("Chosen size: %d x %d\nShown size: %d x %d\nScale: %d%%"):format(a+.5,b+.5,w.frame:GetWidth()+.5,w.frame:GetHeight()+.5,w.frame:GetScale()*100+.5)
        end),actions={{title="Too large",run=function() fit({width=3000,height=2000}) end},{title="Scale 150%",run=function() fit({scale=1.5}) end},
            {title="Old size",run=function() fit({width=wide,height=tall,scale=1}) end}}})
    return {open=function() w.Open();fit({width=wide,height=tall,scale=1});beside(w.frame) end,close=w.Close,window=w}
end

-- 4: marks on item icons -------------------------------------------------------
local function marks(c)
    local w,holder
    local cells={}
    local green={color={.2,1,.35},opacity=1,tint=false,border=true,corner=true,badge="A"}
    local blue={color={.3,.6,1},opacity=.5,tint=true,border=true,badge="B"}
    local now
    local function paint(mark)
        now=mark
        for _,cell in ipairs(cells) do
            if mark then assert(cell.mark.Update(mark)) else cell.mark.Clear() end
        end
        w.Refresh()
    end
    w=window(c,{title="Item marks",width=480,height=300,render=function(body,width)
        if not holder then
            holder=CreateFrame("Frame",nil,body)
            holder:SetPoint("TOPLEFT")
            holder:SetSize(220,44)
            for i,name in ipairs(icons) do
                local f=CreateFrame("Frame",nil,holder)
                f:SetSize(40,40)
                f:SetPoint("TOPLEFT",(i-1)*54+2,-2)
                f.icon=f:CreateTexture(nil,"ARTWORK")
                f.icon:SetAllPoints()
                f.icon:SetTexture("Interface\\Icons\\"..name)
                cells[i]={frame=f,mark=assert(lib.NewIconOverlay(f,{redraw=function() return now end}))}
            end
            holder.line=text(body,"GameFontHighlight",0,-54)
        end
        local drawn=0
        for _,cell in ipairs(cells) do drawn=drawn+(cell.mark.drawn and 1 or 0) end
        holder.line:SetWidth(width)
        holder.line:SetText(holder:IsShown() and "Marked icons: "..drawn.." of "..#cells or "The icons are hidden.")
        return 76
    end,actions={{title="Same mark again",run=function() paint(now) end},{title="Other mark",run=function() paint(now==green and blue or green) end},
        {title="Clear marks",run=function() paint() end},{title="Hide or show icons",run=function() holder:SetShown(not holder:IsShown());w.Refresh() end}}})
    return {open=function() w.Open();holder:Show();paint(green);beside(w.frame) end,close=function() paint();w.Close() end,window=w,cells=cells}
end

-- 5: panels that come forward in one piece --------------------------------------
local function panels(c)
    local list={}
    for i,name in ipairs({"Panel A","Panel B"}) do
        -- A is a panel of LTT. B is a plain frame of the addon that holds one.
        local root=i==2 and CreateFrame("Frame",nil,UIParent) or nil
        if root then
            root:SetSize(300,190)
            assert(lib.SetOnePiece(root))
        end
        local f=assert(lib.NewPanel(root or UIParent,i==2 and {.08,.14,.22} or nil))
        if root then f:SetAllPoints() else f:SetSize(300,190) end
        root=root or f
        root:EnableMouse(true)
        root:Hide()
        text(f,"GameFontNormalLarge",14,-14):SetText(name)
        text(f,nil,14,-42,270):SetText(i==1 and "A panel of LTT." or "A frame of the addon with a panel inside.")
        local b=button(f,"Button of "..name:sub(-1),function() root:Raise() end)
        b.frame:SetPoint("BOTTOMRIGHT",-14,14)
        b.Refresh(150)
        assert(lib.NewCloseButton(f,{onClose=function() off(c) end}))
        list[i]=root
    end
    return {open=function()
        for i,f in ipairs(list) do
            beside(f,60+(i-1)*80)
            local _,_,_,x,y=f:GetPoint()
            f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",x+(i-1)*100,y)
            f:Show()
        end
    end,close=function() for _,f in ipairs(list) do f:Hide() end end,panels=list}
end

-- 6: a tour in front of its window ----------------------------------------------
local function tours(c)
    local w,tour
    local spots={}
    w=window(c,{title="Window with a tour",width=480,height=340,render=function(body,width)
        for i,name in ipairs({"First place","Second place"}) do
            if not spots[i] then
                spots[i]=CreateFrame("Frame",nil,body)
                spots[i]:SetSize(140,40)
                spots[i]:SetPoint("TOPLEFT",(i-1)*190+6,-6)
                text(spots[i],"GameFontHighlight",6,-12):SetText(name)
            end
        end
        return 60
    end,actions={{title="Bring window forward",run=function(v) v.frame:Raise() end},{title="Start tour again",run=function() tour.Start() end}}})
    return {open=function()
        w.Open()
        beside(w.frame)
        if not tour then
            tour=assert(lib.NewTutorial(w.frame,300,{{id="first",target=spots[1],title="First step",text="Click the window behind this tip. The tip stays in front."},
                {id="second",target=spots[2],title="Second step",text="Close the window now. The tour must end with it."}},steps,nil,
                function(completed) c.note=completed and "The tour ended: finished." or "The tour ended before its last step.";redraw(c) end,{endOnHide=true}))
        end
        tour.Start()
    end,close=w.Close,window=w,Tour=function() return tour end}
end

-- 7: the fill color of a window ---------------------------------------------------
local function fills(c)
    local w,themes,id,mode
    local role="table.row.selected"
    local own={.35,.12,.12}
    local function paint(new)
        mode=new or mode
        if mode=="role" then
            local r,g,b=lib.RoleColor(role,w.frame)
            assert(w.surface.SetFill(r,g,b))
        elseif mode=="own" then assert(w.surface.SetFill(unpack(own)))
        else assert(w.surface.SetFill()) end
        w.Refresh()
    end
    id="frostguard"
    -- A role can have another color in the next theme, so read it again.
    themes=assert(lib.NewThemes({get=function() return id end,set=function(v) id=v end,applied=function() if w then paint() end end}))
    w=window(c,{title="Fill color",width=480,height=300,rgb=own,style=themes.Style(),render=wording(function()
            return "Fill: "..(mode=="role" and "color of a role" or mode=="theme" and "color of the theme" or "own color").."\nTheme: "..id
        end),actions={{title="Role color",run=function() paint("role") end},{title="Own color",run=function() paint("own") end},
            {title="Back to the theme",run=function() paint("theme") end},{title="Next theme",run=function() themes.Select(id=="frostguard" and "wildgrove" or "frostguard") end}}})
    return {open=function()
        if id~="frostguard" then themes.Select("frostguard") end
        w.Open()
        paint("own")
        beside(w.frame)
    end,close=w.Close,window=w,themes=themes,own=own,role=role}
end

-- 8: side windows -------------------------------------------------------------------
local function companions(c)
    local v={sets={}}
    local own
    local theme={scale=.8,opacity=.5}
    local themes=assert(lib.NewThemes({get=function() return "classic" end,set=function() end,look=function() return theme end}))
    -- An empty frame over the list is the host. So the side windows dock beside the list.
    local function host()
        local f=CreateFrame("Frame",nil,main.frame)
        f:SetAllPoints()
        f:Hide()
        return f
    end
    local function side(parent,title,o)
        o.title,o.width,o.height=title,o.width or 320,o.height or 240
        local s=assert(lib.NewCompanionWindow(parent,o))
        text(s.content,nil,0,0,280):SetText(o.words)
        return s
    end
    local function look(saved)
        return assert(lib.NewSurfaceLook({themes=themes,get=function(n) return saved[n] end,set=function(n,x) saved[n]=x end}))
    end
    local build={
        pair=function(h)
            side(h,"Normal companion",{words="The blue fill that every companion has."})
            side(h,"Neutral companion",{neutral=true,words="The fill of every other LTT window."})
        end,
        own=function(h)
            own={follow=false,scale=1,opacity=1}
            v.saved=own
            local s=side(h,"Companion with its own look",{words="Its size and opacity come from the settings in the list."})
            v.look=look(own)
            assert(v.look.Attach(s))
        end,
        three=function(h)
            -- Each one takes two fifths of the free space, so three never fit.
            local free=UIParent:GetRight()-main.frame:GetRight()
            local wide=math.max(320,math.floor(math.max(free,main.frame:GetLeft())*.4))
            for i,name in ipairs({"Companion 1 of 3","Companion 2 of 3","Companion 3 of 3"}) do
                local s=side(h,name,{width=wide,words=i==2 and "This one has its own size of 100%. It must not get smaller." or "Press the button with the numbers to see the next one."})
                if i==2 then assert(look({follow=false,scale=1}).Attach(s)) end
                v.third=v.third or {}
                v.third[i]=s
            end
        end,
    }
    function v.Mode(name)
        v.mode=name
        for id,h in pairs(v.sets) do if id~=name then h:Hide() end end
        if name and not v.sets[name] then
            v.sets[name]=host()
            v.sets[name]:Show()
            build[name](v.sets[name])
        elseif name then v.sets[name]:Show() end
        if name=="own" then
            own.follow,own.scale,own.opacity,own.textOpacity,own.iconOpacity=false,1,1,nil,nil
            v.look.Refresh()
        end
        redraw(c)
    end
    c.controls={{"Normal and neutral",function() v.Mode("pair") end},{"Own size",function() v.Mode("own") end},{"Three companions",function() v.Mode("three") end}}
    -- The size and opacity rows, under the buttons of this case.
    function c.extra(parent,width)
        if v.mode~="own" then
            if v.form then v.form.frame:Hide() end
            return 0
        end
        v.form=v.form or assert(v.look.NewSettings(parent,function() redraw() end))
        v.form.frame:Show()
        return v.form.Refresh(width),v.form.frame
    end
    v.open=function() v.Mode("pair") end
    v.close=function() v.Mode() end
    return v
end

-- 9: why a window closed ------------------------------------------------------------
local reasons={button="Close button",escape="Escape key",addon="the addon",hidden="the interface or its parent went away",failed="it could not draw"}
local function closing(c)
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetAllPoints()
    local w=window(c,{title="Close reason",parent=parent,width=480,height=300,closed=function(why)
            c.note="Closed by: "..(reasons[why] or "unknown").." ("..tostring(why)..")"
        end,render=wording("Close this window in one of four ways. The list tells the reason."),
        actions={{title="Close by addon",run=function(v) v.Close() end},{title="Hide the parent",run=function() parent:Hide() end}}})
    return {open=function() parent:Show();w.Open();beside(w.frame) end,close=function() w.Close();parent:Hide() end,window=w}
end

-- 10 and 12: notices. Their sources end with the case, and their settings are not saved. -----
local function source(id,title,o)
    o=o or {}
    o.title,o.saved=title,{}
    return assert(lib.RegisterNotices(folder..id,o)),o.saved
end
local function repeats(c)
    local v={}
    local outside="|cffff0000Red text|r and |TInterface\\Icons\\INV_Misc_Bag_08:16|t"
    local function send(key,title,detail)
        local ok,why,id,count=v.source.Send({type="lab",key=key,title=title,detail=detail,duration=15})
        if not ok or why then c.note="The notice did not show: "..tostring(why);redraw(c) end
        return id,count
    end
    function v.Again() v.id,v.count=send("repeat","Repeated notice","Sent at "..date("%H:%M:%S")) end
    function v.Plain() send("plain","Text from outside",lib.PlainText(outside)) end
    local function heard(event,record)
        if not c.on or record.key~="repeat" then return end
        v.record=record
        if event=="expired" then c.note="The notice ended. Send again starts a new one with a new ID."
        else
            c.note=("First: %s, last: %s\nCount: %d, ID: %s, %s"):format(date("%H:%M:%S",record.at),date("%H:%M:%S",record.lastAt or record.at),record.count,
                tostring(record.id),record.id==v.id and record.count==v.count and "same as Send returned" or "not the same as Send returned")
        end
        redraw(c)
    end
    c.controls={{"Send again",function() v.Again() end},{"Send plain text",function() v.Plain() end}}
    v.open=function() v.source=source("Repeat","Lab: repeated notice",{temporary=true,private=true,notify=heard});v.Again() end
    v.close=function() v.source.Cancel();v.source.Release();v.source,v.record=nil,nil end
    return v
end
local function groups(c)
    local v={}
    function v.Send()
        for _,s in ipairs({v.shared,v.own}) do
            assert(s.Send({type="lab",key="group",title=s==v.own and "New group" or "Shared stack",
                detail=s==v.own and "Must start beside the shared stack." or "The place of the shared stack.",duration=15,private=true}))
        end
    end
    c.controls={{"Send both again",function() v.Send() end}}
    v.open=function()
        v.shared=source("Shared","Lab: shared stack",{temporary=true})
        v.own=source("Group","Lab: new group")
        local s=assert(lib.NoticeSettings(folder.."GroupSettings",{saved={}}))
        assert(s.SetAddon(folder.."Group",{detached=true}))
        s.Release()
        v.Send()
    end
    v.close=function()
        for _,s in ipairs({v.shared,v.own}) do s.Cancel();s.Release() end
        v.shared,v.own=nil,nil
    end
    return v
end

-- 11: rows of the tracker --------------------------------------------------------------
local function tracker(c)
    local w,t,narrow
    local picked
    local items={{id="head",title="Heading: open quests",interactive=false},{id="normal",title="Normal row",trailing="3/8"},
        {id="warning",title="Warning row: bags full",warning=true,trailing="0 free"},{id="long",title="Long value",trailing="1,250,000 / 2,000,000"},
        {id="deep",title="Row under it",indent=16,trailing="Done"}}
    local function size(small) narrow=small;w.Refresh() end
    w=window(c,{title="Tracker rows",width=480,height=340,render=function(body,width)
        t=t or assert(lib.NewTracker(body,{rowHeight=22,search=false,fit=true,items=function() return items end,
            selected=function() return picked end,select=function(id) picked=id end}))
        t.frame:SetPoint("TOPLEFT")
        local _,tall=assert(t.Refresh(narrow and 170 or math.min(width,420),220))
        return tall or t.frame:GetHeight()
    end,actions={{title="Narrow",run=function() size(true) end},{title="Wide",run=function() size(false) end}}})
    return {open=function() picked,narrow=nil,true;w.Open();w.Refresh();beside(w.frame) end,close=w.Close,window=w,Tracker=function() return t end}
end

cases={
    {"Readable text in settings (#145)","Read the settings, then press Open question. All text stays readable, although the saved text opacity is 0%.",readableText},
    {"Readable colors (#144)","Press Readable off, then Readable on. With on, all text is easy to read on the light background.",readableColors},
    {"Window that fits (#139)","Press Too large, Scale 150% and Old size. The window stays on the screen and gets its old size back.",fits},
    {"Item marks (#140)","Press each button. The same mark does not change, the other mark replaces it, and Clear marks removes all.",marks},
    {"Panels in one piece (#143)","Click the panel behind. All of it comes to the front, and no part of the other panel shows through.",panels},
    {"Tour in front (#141)","Click the window, then press Next. The tip stays in front. Close the window, and the tour ends too.",tours},
    {"Fill color (#148)","Press each button. The fill changes at once. Own color stays in the next theme, and Back to the theme follows it.",fills},
    {"Side windows (#137, #146)","Press each button below. Compare the fills, change size and opacity, and see one of three side windows at a time.",companions},
    {"Close reason (#147)","Close the window with its X, with Escape or with a button in it. The reason shows here.",closing},
    {"Repeated notice (#142, #149)","Press Send again. The count goes up, the first time and the ID stay. Send plain text shows codes as text.",repeats},
    {"Tracker rows (#129)","Point at each row and click it. The heading does nothing, the warning has a sign, and no text overlaps.",tracker},
    {"New notice group (#160)","Look at the two notices. The new group starts left or right of the shared stack, at the same height.",groups},
}
for i,c in ipairs(cases) do
    c.title,c.help,c.build=i..". "..c[1],c[2],c[3]
    function c.start()
        c.demo=c.demo or c.build(c)
        c.demo.open()
    end
    function c.clear() c.demo.close() end
    function c.Toggle() if c.on then off(c) else on(c) end end
end

local function row(body,c,i)
    local f=CreateFrame("Frame",nil,body)
    local r={frame=f,title=text(f,"GameFontNormal",0,-6),help=text(f),note=text(f,"GameFontGreenSmall"),buttons={}}
    r.button=button(f,"Set up "..i,c.Toggle)
    r.button.frame:SetPoint("TOPRIGHT",0,-4)
    r.title:SetText(c.title)
    r.help:SetText(c.help)
    function r.Refresh(width)
        r.button.SetText((c.on and "Clear " or "Set up ")..i)
        r.button.Refresh(96)
        r.title:SetWidth(width-106)
        r.help:SetWidth(width-106)
        local y=6+r.title:GetStringHeight()+4
        r.help:SetPoint("TOPLEFT",0,-y)
        y=math.max(36,y+r.help:GetStringHeight()+4)
        local x=0
        if c.on and c.controls then
            for n,o in ipairs(c.controls) do r.buttons[n]=r.buttons[n] or button(f,o[1],o[2]) end
        end
        local wide=c.controls and (width-6*(#c.controls-1))/#c.controls or 0
        for _,b in ipairs(r.buttons) do
            b.frame:SetShown(c.on==true)
            if c.on then
                b.frame:SetPoint("TOPLEFT",x,-y)
                b.Refresh(wide)
                x=x+b.buttons[1]:GetWidth()+6
            end
        end
        if x>0 then y=y+34 end
        if c.extra then
            local tall,extra=c.extra(f,width)
            if extra then
                extra:SetPoint("TOPLEFT",0,-y-4)
                y=y+tall+8
            end
        end
        r.note:SetShown(c.note~=nil)
        if c.note then
            r.note:SetText(c.note)
            r.note:SetWidth(width)
            r.note:SetPoint("TOPLEFT",0,-y)
            y=y+r.note:GetStringHeight()+4
        end
        f:SetSize(width,y+6)
        return y+6
    end
    return r
end
local function build()
    local rows={}
    local view=assert(lib.NewWindow({title="1.0.22 changes",width=460,height=math.min(660,UIParent:GetHeight()-40),
        render=function(body,width)
            local y=0
            for i,c in ipairs(cases) do
                rows[i]=rows[i] or row(body,c,i)
                rows[i].frame:SetPoint("TOPLEFT",0,-y)
                c.top,c.tall=y,rows[i].Refresh(width)
                y=y+c.tall
            end
            return y
        end,
        status=function()
            local n=0
            for _,c in ipairs(cases) do n=n+(c.on and 1 or 0) end
            return n==0 and "Nothing is set up." or n.." set up."
        end,
        closed=clearAll,actions={{title="Clear all",run=clearAll}}}))
    view.frame:ClearAllPoints()
    view.frame:SetPoint("TOPLEFT",UIParent,"TOPLEFT",16,-20)
    view.cases,view.rows=cases,rows
    return view
end
-- The slash command gives its words here first. Returns true when they are for this page.
function ns.Changes(words)
    if not ns.db or strtrim(words or ""):lower()~="changes" then return end
    main=main or build()
    ns.changes=main
    if main.frame:IsShown() then main.Close() else main.Open() end
    return true
end
