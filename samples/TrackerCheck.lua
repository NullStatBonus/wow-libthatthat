-- Three independent row actions. No real run, stored choices or game actions.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local titles={"Login & setup","Chat commands","Bag search","Item tooltips","Vendor prices",
    "Equipment comparison and bag location checks","Repairs","Mail attachments","Trade window",
    "Auction results","Merchant filters","Restock reminders","Route preview","Profile switch"}
local function practice()
    local v={style="box",views={},open={},current="3"}
    local function items()
        local rows={}
        for i,name in ipairs(titles) do
            local id=tostring(i)
            local locked=i==10
            rows[#rows+1]={id=id,title=i.."   "..name,tip="Jump to "..name,
                trailing=locked and "Locked" or id==v.current and "2 / 4" or "0 / 4",
                disabledReason=locked and "Auction House closed" or nil,
                expand={title=(v.open[id] and "Collapse " or "Expand ")..name,expanded=v.open[id] or false},
                secondary={title="...",tip="More for "..name}}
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
    local function render(parent,w)
        if not v.choices then
            v.menu=lib.NewActionMenu(parent)
            v.choices=assert(lib.NewControl(parent,{kind="segments",minWidth=88,
                choices={{id="box",title="Boxed + / -"},{id="chevron",title="Chevron"},{id="folder",title="Gold folder"}},
                get=function()return v.style end,
                set=function(style)v.style=style;v.window.Refresh()end}))
            v.choices.frame:SetPoint("TOPLEFT")
        end
        local y=v.choices.Refresh(w)+8
        if v.list and v.views[v.style]~=v.list then v.list.frame:Hide() end
        local t=v.views[v.style]
        if not t then
            t=assert(lib.NewTracker(parent,{search=false,rowHeight=20,expandIcon=v.style,
                items=items,expand=toggle,secondary=more,selected=function()return v.current end,
                select=function(id)v.current=id;v.window.Refresh()end}))
            v.views[v.style]=t
        end
        v.list=t
        t.frame:ClearAllPoints()
        t.frame:SetPoint("TOPLEFT",0,-y)
        t.frame:Show()
        assert(t.Refresh(w,310))
        return y+310
    end
    v.window=assert(lib.NewWindow({title="Checklist · Practice",width=430,height=460,render=render,
        closed=function() v.menu.Close() end,
        status=function()return "Current   "..titles[tonumber(v.current)].."    ·    Step 2 / 4" end}))
    return v
end

SLASH_LTTTRACKER1="/ltttracker"
SlashCmdList.LTTTRACKER=function()
    ns.trackerCheck=ns.trackerCheck or practice()
    ns.trackerCheck.window.Open()
end
