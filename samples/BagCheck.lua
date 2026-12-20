-- Practice with cached facts only. The local registry cannot decorate live item links.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local function build(parent,window)
    local v={window=window,source="1",id="bar",first="kt",epoch=1,rejected=0,alpha=65}
    local prices={bar="50s",leaf="10c"}
    local sections=lib.NewTooltipSections()
    local function register()
        local function materials()
            sections.Register("KeepThat","materials",10,function(id)
                if id=="bar" then return {heading="Keep · Blacksmithing",
                    rows={{label="20 in bags · Bank unknown. Visit a bank to refresh.",shift=true}}} end
            end)
        end
        local function market()
            sections.Register("SellThat","market",20,function(id)
                local title=id=="bar" and not v.price and "Excluded from sale" or "Vendor price · "..prices[id].." each"
                return {heading=title,rows={{label="Cached vendor price · checked 2 min ago",shift=true}}}
            end)
        end
        if v.first=="kt" then materials();market() else market();materials() end
    end
    register()
    local function selectItem(id)
        if v.id~=id then
            v.id,v.epoch=id,v.epoch+1
            window.Refresh()
        end
    end
    local function cue()return assert(lib.NewItemCue(parent,{select=selectItem}))end
    v.bar,v.leaf,v.preview=cue(),cue(),assert(lib.NewItemCue(parent,{}))
    v.info,v.trace=lib.NewStatus(parent),lib.NewStatus(parent)
    local function control(o)return assert(lib.NewControl(parent,o))end
    local function command(title,run,disabled)
        return control({kind="button",title=title,run=function()run();window.Refresh()end,disabled=disabled})
    end
    local options={}
    for i,name in ipairs({"Blizzard bags","Blizzard bank","Bagnon","Baganator","EllesmereUI"}) do
        options[i]={id=tostring(i),title=name}
    end
    v.provider=control({kind="dropdown",choices=options,get=function()return v.source end,
        set=function(id)v.source,v.epoch=id,v.epoch+1;window.Refresh()end})
    v.order=command("KT → ST",function()
        v.first=v.first=="kt" and "st" or "kt"
        register()
    end)
    v.exclude=command("Show price",function()v.price=not v.price end)
    v.detail=command("Show details",function()v.details=not v.details end)
    v.delay=command("Delay price",function()v.waiting=v.epoch end,
        function()if v.waiting then return "A price is pending." end end)
    v.reply=command("Deliver reply",function()
        if v.waiting==v.epoch then prices[v.id]=v.id=="bar" and "55s" or "12c"
        else v.rejected=v.rejected+1 end
        v.waiting=nil
    end,function()if not v.waiting then return "Delay a price first." end end)
    v.sample=command("Preview tint",function()v.demo=not v.demo end)
    v.tint=control({kind="range",min=0,max=100,step=1,unit="%",get=function()return v.alpha end,
        set=function(n)v.alpha=n;window.Refresh()end})
    local function tint(percent)return {color={.65,.32,1},opacity=percent/100,blend="ADD"}end
    local events=CreateFrame("Frame",nil,parent)
    events:SetScript("OnEvent",function(_,_,key)
        if key=="LSHIFT" or key=="RSHIFT" then window.Refresh() end
    end)
    local bound
    function v.Render(w)
        events:RegisterEvent("MODIFIER_STATE_CHANGED")
        local y=0
        local function place(c,x)
            c.frame:ClearAllPoints()
            c.frame:SetPoint("TOPLEFT",x,-y)
        end
        local function pair(a,b)
            local width=(w-6)/2
            place(a,0);place(b,width+6)
            y=y+math.max(a.Refresh(width),b.Refresh(width))+6
        end
        v.order.SetText(v.first=="kt" and "KT → ST" or "ST → KT")
        pair(v.provider,v.order)
        local side=w>=440
        local size=side and (w-6)/2 or w
        if bound~=size then
            assert(v.bar.Bind({id="bar",title="Arcanite Bar × 20",badge="Keep · Blacksmithing",icon=134459,
                lines={{label="Bank",value="Unknown",shift=true}},overlay=tint(65)},size))
            assert(v.leaf.Bind({id="leaf",title="Peacebloom × 4",badge="Herb",icon=133939},size))
            bound=size
        end
        place(v.bar,0)
        if not side then y=y+v.bar.frame:GetHeight()+4 end
        place(v.leaf,side and size+6 or 0)
        y=y+math.max(v.bar.frame:GetHeight(),v.leaf.frame:GetHeight())+6
        local lines={}
        local sink={AddLine=function(_,s)lines[#lines+1]=s end}
        sections.Render(sink,v.id,v.details or IsShiftKeyDown())
        sections.Clear(sink)
        place(v.info,0)
        local bar=v.id=="bar"
        y=y+v.info.Render(w,bar and "warning" or "info",bar and "Arcanite Bar" or "Peacebloom",table.concat(lines,"\n"))+6
        v.detail.SetText(v.details and "Hide details" or "Shift details")
        v.exclude.SetText(v.price and "Show exclusion" or "Show price")
        pair(v.detail,v.exclude)
        pair(v.delay,v.reply)
        place(v.trace,0)
        local depth=v.source=="5" and "Below text host" or "Above icon · below counts"
        y=y+v.trace.Render(w,"info",v.waiting and "Price pending" or "Practice",depth.."\nHover scans 0 · Rejected replies "..v.rejected)+6
        v.sample.SetText(v.demo and "End sample" or "Preview tint")
        place(v.sample,0)
        y=y+v.sample.Refresh(w)+6
        v.preview.frame:SetShown(v.demo==true)
        v.tint.frame:SetShown(v.demo==true)
        if v.demo then
            place(v.preview,0)
            y=y+v.preview.Bind({id="sample",title="Sample · Arcanite Bar × 20",badge="Tint "..v.alpha.."%",
                icon=134459,overlay=tint(v.alpha)},w)+4
            place(v.tint,0)
            y=y+v.tint.Refresh(w)
        end
        return y
    end
    function v.Close()
        events:UnregisterEvent("MODIFIER_STATE_CHANGED")
        v.waiting,v.demo,v.details,v.epoch=nil,nil,nil,v.epoch+1
    end
    return v
end

SLASH_LTTBAGS1="/lttbags"
SlashCmdList.LTTBAGS=function()
    if ns.bags then return ns.bags.window.Open() end
    local window=assert(lib.NewWindow({title="Bag marks · Practice",width=580,height=620,
        render=function(body,width,owner)
            ns.bags=ns.bags or build(body,owner)
            return ns.bags.Render(width)
        end,closed=function()ns.bags.Close()end}))
    window.Open()
end
