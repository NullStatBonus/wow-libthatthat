-- Three independent row actions. No real run, stored choices or game actions.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local titles={"Login & setup","Chat commands","Bag search","Item tooltips","Vendor prices",
    "Equipment comparison and bag location checks","Repairs","Mail attachments","Trade window",
    "Auction results","Merchant filters","Restock reminders","Route preview","Profile switch"}
local sellers={
    food={"Dara · Old Town","Mina · Cathedral Square","Ben · Trade District"},
    bags={"Fenna · Trade District","Mara · Old Town","Iona · Stormwind Harbor"},
    repair={"Torren · Dwarven District","Falk · Trade District","Hallan · Old Town"},
}
local function stock(id,name,value)
    local title="Other vendors for "..name
    return {id=id,title=name..": "..value,tip="Preview nearest vendor for "..name,
        secondary={icon="chevron",title=title,tip=title}}
end
local stocks={stock("food","Food","37"),stock("bags","Bag space","51 free"),stock("repair","Durability","100%")}
local function practice()
    local v={style="box",views={},open={},current="3",outlined=false}
    local function items()
        local rows={}
        for i,name in ipairs(titles) do
            local id=tostring(i)
            local locked=i==10
            rows[#rows+1]={id=id,title=i.."   "..name,tip="Jump to "..name,
                trailing=locked and "Locked" or id==v.current and "2 / 4" or "0 / 4",
                disabledReason=locked and "Auction House closed" or nil,
                expand={title=(v.open[id] and "Collapse " or "Expand ")..name,expanded=v.open[id] or false},
                secondary={icon="more",title="More for "..name,tip="More for "..name}}
            if v.open[id] then
                rows[#rows+1]={id="detail"..i,title=locked and "Auction House closed" or "    Review the result and restore settings",
                    disabledReason="Practice steps only"}
            end
        end
        return rows
    end
    local function toggle(id)
        v.open[id]=not v.open[id]
        v.window.Refresh()
    end
    local function more(id)
        local anchor=v.list.Anchor(id,"secondary",v.menu.Close)
        if not anchor then return end
        local title=(v.open[id] and "Hide steps for " or "Show steps for ")..titles[tonumber(id)]
        v.menu.Open(anchor,{{id="toggle",title=title},{id="cancel",title="Cancel"}},
            function(action)if action=="toggle" then toggle(id) end end,260)
    end
    local function preview(who)
        v.route=who
        v.window.Refresh()
    end
    local function others(id)
        local anchor=v.vendors.Anchor(id,"secondary",v.menu.Close)
        if not anchor then return end
        local choices={}
        for i,name in ipairs(sellers[id]) do choices[i]={id=name,title=name} end
        v.menu.Open(anchor,choices,preview,250)
    end
    local function render(parent,w,_,available)
        if not v.choices then
            v.menu=lib.NewActionMenu(parent)
            v.choices=assert(lib.NewControl(parent,{kind="segments",minWidth=90,
                choices={{id="box",title="Boxed + / -"},{id="chevron",title="Chevron"},{id="folder",title="Gold folder"}},
                get=function()return v.style end,
                set=function(style)v.style=style;v.window.Refresh()end}))
            v.choices.frame:SetPoint("TOPLEFT")
            v.outline=assert(lib.NewControl(parent,{kind="toggle",title="Outlines",tip="Outline row buttons",
                get=function()return v.outlined end,set=function(on)
                    v.outlined=on
                    for _,list in pairs(v.views) do assert(list.SetOutline(on)) end
                    assert(v.vendors.SetOutline(on))
                end}))
            v.outline.frame:SetPoint("TOPRIGHT")
            v.heading=lib.NewStatus(parent)
            v.vendors=assert(lib.NewTracker(parent,{search=false,fit=true,rowHeight=18,outline=false,
                items=function()return stocks end,secondary=others,select=function(id)preview(sellers[id][1])end}))
        end
        local y=math.max(v.choices.Refresh(w-104),v.outline.Refresh(100))+8
        if v.list and v.views[v.style]~=v.list then v.list.frame:Hide() end
        local t=v.views[v.style]
        if not t then
            t=assert(lib.NewTracker(parent,{search=false,rowHeight=20,expandIcon=v.style,outline=v.outlined,
                items=items,expand=toggle,secondary=more,selected=function()return v.current end,
                select=function(id)v.current=id;v.window.Refresh()end}))
            v.views[v.style]=t
        end
        v.list=t
        t.frame:ClearAllPoints()
        t.frame:SetPoint("TOPLEFT",0,-y)
        t.frame:Show()
        -- Match the 130-unit vendor HUD. Keep the instructions outside the hit areas.
        v.vendors.frame:ClearAllPoints()
        v.vendors.frame:SetPoint("TOPLEFT",t.frame,"BOTTOMLEFT",0,-8)
        local _,height=assert(v.vendors.Refresh(130,108))
        v.heading.frame:ClearAllPoints()
        local beside=w>=280
        if beside then v.heading.frame:SetPoint("TOPLEFT",v.vendors.frame,"TOPRIGHT",12,0)
        else v.heading.frame:SetPoint("TOPLEFT",v.vendors.frame,"BOTTOMLEFT",0,-4) end
        local heading=v.heading.Render(beside and w-142 or w,"info","Closest Vendor",
            v.route and "Preview · "..v.route or "Row for nearest, arrow for more.")
        local fixed=y+8+(beside and math.max(heading,height) or heading+4+height)
        local rows=math.max(100,available-fixed)
        assert(t.Refresh(w,rows))
        return fixed+rows
    end
    v.window=assert(lib.NewWindow({title="Trackers · Practice",width=430,height=510,render=render,
        closed=function() v.menu.Close() end,
        status=function()return "CheckThat · "..titles[tonumber(v.current)].."    ·    Step 2 / 4" end}))
    return v
end

SLASH_LTTTRACKER1="/ltttracker"
SlashCmdList.LTTTRACKER=function()
    ns.trackerCheck=ns.trackerCheck or practice()
    ns.trackerCheck.window.Open()
end
