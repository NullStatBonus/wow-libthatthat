-- Disposable visual comparison. All amounts and actions are fictional.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local owners={}
ns.styles=owners
local function practice(second)
    local v={channels={},range="today",source="vendor",scans=0}
    local levels={"100","100","100","100"}
    local points={{id=1,values={vendor=4}},{id=2,values={vendor=7}},{id=3,values={vendor=5}}}
    local function paint()
        local bg,edge,text,icon=levels[1]/100,levels[2]/100,levels[3]/100,levels[4]/100
        for _,item in ipairs({v.period,v.card,v.progress,v.history,v.refresh}) do
            assert(item.SetOpacity(bg,text,icon,edge))
        end
    end
    local function bind(parent)
        local function control(o)return assert(lib.NewControl(parent,o))end
        for i,name in ipairs({"Fill","Edge","Text","Icons"}) do
            local label=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
            label:SetText(name)
            local c=control({kind="segments",minWidth=58,width=220,
                choices={{id="0",title="0%"},{id="50",title="50%"},{id="100",title="100%"}},
                get=function()return levels[i] end,set=function(value)levels[i]=value;paint()end})
            label:SetPoint("LEFT",c.frame,"LEFT",-68,0)
            v.channels[i]=c
        end
        v.reference=control({kind="button",emphasis="secondary",title=second and "Reset comparison" or "Compare two windows",
            run=function()
                if second then
                    levels={"100","100","100","100"}
                    v.window.Refresh()
                else
                    owners.other=owners.other or practice(true)
                    owners.other.window.Open()
                end
            end})
        v.period=control({kind="dropdown",align="left",emphasis="secondary",
            choices={{id="today",title="Today"},{id="week",title="Last 7 days"},{id="month",title="Last 30 days"}},
            get=function()return v.range end,
            set=function(id)v.range=id;v.window.Refresh()end})
        v.card=assert(lib.NewSummaryCard(parent,{id="vendor",title="Vendor sales",icon=134400,
            color={.42,.86,.75},selected=function()return v.source end,
            select=function(id)v.source=id;v.window.Refresh()end}))
        v.progress=assert(lib.NewProgress(parent))
        v.history=assert(lib.NewMultiline(parent,{mode="history",height=58,
            get=function()return "Linen Cloth · 5s 20c\nCopper Ore · 1s 45c" end}))
        v.refresh=control({kind="button",title="Refresh",
            run=function()v.scans=v.scans+1;v.window.Refresh()end})
    end
    local function render(parent,w)
        if not v.period then bind(parent) end
        local y=0
        local function row(item,height,x)
            item.frame:ClearAllPoints()
            item.frame:SetPoint("TOPLEFT",x or 0,-y)
            y=y+height+6
        end
        row(v.reference,v.reference.Refresh(w))
        for _,c in ipairs(v.channels) do row(c,c.Refresh(w-68),68) end
        row(v.period,v.period.Refresh(w))
        local amount=({today="6s 65c",week="46s 55c",month="1g 99s 50c"})[v.range]
        row(v.card,v.card.Render(w,amount,"Select to filter",points))
        row(v.progress,v.progress.Render(w,"Scan · 2 of 3",2,3))
        row(v.history,v.history.Refresh(w))
        row(v.refresh,v.refresh.Refresh(w))
        paint()
        return y
    end
    v.window=assert(lib.NewWindow({title=second and "Vendor · comparison" or "Vendor · practice",
        width=430,height=680,render=render,status=function()return "Practice only · refreshes "..v.scans end}))
    v.window.frame:ClearAllPoints()
    v.window.frame:SetPoint("CENTER",UIParent,"CENTER",second and 225 or -225,0)
    return v
end
SLASH_LTTSTYLE1="/lttstyle"
SlashCmdList.LTTSTYLE=function()
    owners.main=owners.main or practice(false)
    owners.main.window.Open()
end
