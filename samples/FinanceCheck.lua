-- Fictional December ledger. All values are integer copper.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local coins="%d|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t %d|TInterface\\MoneyFrame\\UI-SilverIcon:12:12|t %d|TInterface\\MoneyFrame\\UI-CopperIcon:12:12|t"
function ns.ReportMoney(copper,icons,signed)
    if copper==nil then return "No record" end
    local prefix=copper<0 and "-" or signed and copper>0 and "+" or ""
    return prefix..(icons and coins or "%dg %ds %dc"):format(lib.MoneyParts(math.abs(copper)))
end

local ledger={
    [7]={31744,2000},[8]={-4287,3000},[10]={5600,0},[11]={27485,2903},[12]={0,0},[13]={9661,1411},
    [14]={15420,1340},[15]={-7800,3820},[17]={0,0},[18]={26411,-8600},[19]={9450,1545},[20]={-7668,2195},
}
local function daily(day,scope)
    local pair=ledger[day]
    if not pair then return {} end
    local a,b=pair[1],pair[2]
    if scope=="character" then a,b=math.modf(a*.6),math.modf(b*.6) end
    return {auction=a,vendor=b,net=a+b}
end

function ns.FinanceCheck(parent,refresh)
    local root=CreateFrame("Frame",nil,parent)
    local v={frame=root,range=7,day=18,owner="realm",visible={auction=true,vendor=true}}
    local icons,ink=true,1
    local function cash(n)return ns.ReportMoney(n,icons,true)end
    local function choose(id)
        v.day=tonumber(id)
        refresh()
    end
    local function dropdown(choices,get,set)
        return assert(lib.NewControl(root,{kind="dropdown",emphasis="secondary",align="left",
            choices=choices,get=get,set=set}))
    end
    v.scope=dropdown({{id="realm",title="All characters"},{id="character",title="This character"}},
        function()return v.owner end,function(key)v.owner=key;refresh()end)
    v.period=dropdown({{id="7",title="7 days"},{id="14",title="14 days"}},
        function()return tostring(v.range)end,function(key)
            v.range=tonumber(key)
            if v.day<21-v.range then v.day=20 end
            refresh()
        end)
    local dates={}
    local function choices()
        for i=1,14 do
            local day=21-i
            dates[i]=i<=v.range and {id=tostring(day),title="Dec "..day} or nil
        end
    end
    choices()
    v.dayChoice=dropdown(dates,function()return tostring(v.day)end,choose)
    local function summary(title)
        return assert(lib.NewSummaryCard(root,{id="net",title=title,tip="Focus the date selector",
            select=function()v.dayChoice.Focus()end}))
    end
    v.overview=summary("Recorded net · all sources")
    v.detail=summary("Selected day · net")
    local function toggle(key,title,other)
        return assert(lib.NewControl(root,{kind="toggle",title=title,
            get=function()return v.visible[key]end,
            set=function(on)v.visible[key]=on;refresh()end,
            disabled=function()if not v.visible[other] then return "Keep one series visible." end end}))
    end
    v.auction=toggle("auction","Auction","vendor")
    v.vendor=toggle("vendor","Vendor","auction")
    local function selected()return v.day end
    local function tip(id,row)return row.tip end
    v.chart=assert(lib.NewChart(root,{kind="bars",legend=true,series={
        {id="auction",title="Auction"},{id="vendor",title="Vendor"}},
        visible=function(key)return v.visible[key]end,select=choose,inspectGap=choose,
        selected=selected,tick=function(day)return "Dec "..day end,tip=tip,gapTip=tip,
        amount=function(n)return n==0 and "0" or ("%+dc"):format(n)end}))
    v.daily=assert(lib.NewList(root,{selected=selected,select=choose}))
    function v.Refresh(w)
        local y=0
        local function at(item,x)
            item.frame:ClearAllPoints()
            item.frame:SetPoint("TOPLEFT",root,"TOPLEFT",x,-y)
        end
        local half=(w-8)/2
        at(v.scope,0);at(v.period,half+8)
        y=math.max(v.scope.Refresh(half),v.period.Refresh(half))+6
        local rows,reverse={},{}
        v.total,v.count=0,0
        for day=21-v.range,20 do
            local values=daily(day,v.owner)
            local n=values.net
            if day==v.day then v.net=n end
            local row={id=day,values=values,title="Dec "..day}
            if n then
                v.total,v.count=v.total+n,v.count+1
                local sep=w<490 and "\n" or "      "
                row.title=row.title..sep.."Auction  "..cash(values.auction)..sep.."Vendor  "..cash(values.vendor)
                row.trailing="Net  "..cash(n)
            else row.trailing="No record" end
            row.tip=row.title.."\n"..row.trailing
            rows[#rows+1]=row
            reverse[21-day]=row
        end
        at(v.overview,0);at(v.detail,half+8)
        local left=v.overview.Render(half,cash(v.total),v.count.." of "..v.range.." days recorded",rows,ink)
        local caption="Dec "..v.day.." · "..(v.net and (v.net>0 and "+" or "")..v.net.." copper" or "Excluded from total")
        local right=v.detail.Render(half,cash(v.net),caption,nil,ink)
        y=y+math.max(left,right)+6
        choices()
        local third=(w-12)/3
        at(v.auction,0);at(v.vendor,third+6);at(v.dayChoice,2*(third+6))
        y=y+math.max(v.auction.Refresh(third),v.vendor.Refresh(third),v.dayChoice.Refresh(third))+4
        at(v.chart,0)
        assert(v.chart.Render(rows,w,140,ink))
        y=y+148
        at(v.daily,0)
        assert(v.daily.Render(reverse,w,155))
        assert(v.daily.Reveal(v.day))
        y=y+155
        root:SetSize(w,y)
        return y
    end
    function v.SetOpacity(background,text,icon,edge)
        icons,ink=icon==1,text
        for _,item in ipairs({v.scope,v.period,v.overview,v.detail,v.auction,v.vendor,v.dayChoice,v.daily}) do
            assert(item.SetOpacity(background,text,icon,edge))
        end
        refresh()
    end
    return v
end
