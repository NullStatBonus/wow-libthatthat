-- Exercise installed host code with only the game endpoints replaced.
local ct=...
local function cv(ctx,n,forbidden)
    local nav=n.Nav
    local set=nav.Set
    nav.Set=forbidden
    ctx.slash("/cvn preview notice")
    assert(ClosestVendorSampleToast:IsVisible())
    ctx.slash("/cvn preview notice")
    nav.Set=set
    for _,stop in ipairs({"end","early","newer","restart","later"}) do
        local function point(map,x,y)return {uiMapID=map,position={x=x,y=y}} end
        local current,tracked=point(55,.3,.4),true
        local api={UiMapPoint={CreateFromCoordinates=point},C_Map={
            CanSetUserWaypointOnMap=function()return true end,
            GetUserWaypoint=function()return current end,
            SetUserWaypoint=function(p)current=p end,ClearUserWaypoint=function()current=nil end},
            C_SuperTrack={SetSuperTrackedUserWaypoint=function(v)tracked=v end,
                IsSuperTrackingUserWaypoint=function()return tracked end}}
        local timers,finished={},0
        local c=n.Controller.New({
            cfg={bagThreshold=2,durThreshold=20,ammoThreshold=200,tradeThreshold=10,reagentThreshold=5},
            playerFaction=1,playerPos=function()return 1,0,0 end,
            buckets={[1]={{1,"Sample",100,.1,.1,0,true,1,10,0}}},
            confirm=function()end,cancelConfirm=function()end,say=function()end,notify=function()end,
            after=function(_,f)timers[#timers+1]=f;return true end,
            nav={Set=function(v)return nav.Set(api,v,"native")end,Clear=function(h)return nav.Clear(api,h)end,
                ReadGame=function()return nav.ReadGame(api)end,SetGame=function(p)return nav.SetGame(api,p)end}})
        local function done()finished=finished+1 end
        assert(c.Demo(done))
        ctx.eq(current.uiMapID,100)
        local changed=stop=="newer" or stop=="later"
        if changed then current=point(77,.2,.8);tracked=false end
        if stop=="restart" then assert(c.Demo(done)) end
        local complete=stop=="end" or stop=="later"
        if not complete then c.StopDemo() end
        local count=0
        while #timers>0 do
            count=count+1;assert(count<15)
            table.remove(timers,1)()
        end
        ctx.eq(finished,complete and 1 or 0)
        ctx.eq(current.uiMapID,changed and 77 or 55)
        ctx.eq(current.position.x,changed and .2 or .3)
        ctx.eq(current.position.y,changed and .8 or .4)
        ctx.eq(tracked,not changed)
    end
end
local function kt(ctx,n,forbidden)
    local profile=n.Presentation.Profile()
    profile.toast=false
    local stock=n.addon.db.global.stock
    local owner=n.Stock.Character(stock,"Test","Alliance","Mira",true)
    owner.bank={t=123,items={[12360]=7}}
    profile.disabled.endgame[12360]=true
    local tint,calls=n.Adapter.ShowTintSample,0
    n.Adapter.ShowTintSample=function(...)
        calls=calls+1
        return tint(...)
    end
    ctx.slash("/kt preview tint");ctx.eq(calls,1)
    ctx.slash("/kt preview toast")
    local function count()
        assert(#n.Toast.samples>0 and #n.Toast.active==0)
        for _,row in ipairs(n.Toast.samples) do assert(row.demo and row.frame:IsShown()) end
        return #n.Toast.samples
    end
    local before=count()
    ctx.slash("/kt preview toast");ctx.eq(count(),before)
    ctx.advance(12)
    ctx.eq(#n.Toast.samples,0)
    ctx.eq(profile.toast,false);ctx.eq(n.Stock.Character(n.addon.db.global.stock,"Test","Alliance","Mira").bank.items[12360],7)
    ctx.same(profile.disabled.endgame,{[12360]=true})
end
local function ddt(ctx,n,forbidden)
    local audio=0
    n.db.char.allowedItems[12360]={name="Bar",expires=123456}
    local ledger=n.db.char.ledger
    ledger.sample={total=400}
    n.Alert.PlaySound=function()audio=audio+1 end
    ctx.slash("/ddt preview toast");ctx.slash("/ddt preview toast")
    ctx.eq(audio,2)
    assert(DontDoThatToast.isSample)
    local shown=0
    n.Alert.ShowVisual=function(verdict,name)
        shown=shown+1
        assert(n.Toast.Show(verdict,name))
    end
    n.Alert.Trigger({tier="defer",name="Real warning"},"live",{alertChat=false},100)
    ctx.eq(shown,1)
    assert(not DontDoThatToast.isSample and DontDoThatToast:IsShown())
    ctx.advance(11)
    ctx.eq(audio,3);ctx.eq(shown,1);assert(not n.Demo.Active())
    ctx.eq(ledger.sample.total,400)
    ctx.same(n.db.char.allowedItems,{[12360]={name="Bar",expires=123456}})
    assert(not n.Toast.HideSample())
end
local function st(ctx,n,forbidden)
    local p=n.Preview
    assert(n.Settings.SelectPreset("strict") and n.Settings.CanUndo())
    local sweep,quick=n.Core.Sweep,n.Core.QuickScan
    n.Report.Buy,n.Report.Sell,n.Core.Sweep,n.Core.QuickScan=forbidden,forbidden,forbidden,forbidden
    local binds,bind=0,n.Report.BindOpp
    n.Report.BindOpp=function(...)binds=binds+1;return bind(...)end
    for i=1,2 do
        assert(p.Toggle())
        ctx.eq(binds,2*i)
        for j,row in ipairs(p.rows) do
            assert(row.entry.sample and not row.entry.enabled)
            ctx.eq(row.entry.action,j==1 and "sell" or "buy")
            row.action:Click();row.write:Click()
            p.view:Act(row.entry)
        end
        assert(not p.Toggle())
        assert(n.Settings.CanUndo())
    end
    n.Core.Sweep,n.Core.QuickScan=sweep,quick
    assert(n.Settings.Undo())
end
ct.test("UX-8 isolated preview, interruption and return",{checkThat="missing"},function(ctx)
    local calls=0
    local function forbidden()calls=calls+1 end
    BuyMerchantItem,BuyTrainerService,PlaceAuctionBid,PostAuction=forbidden,forbidden,forbidden,forbidden
    local checks={KeepThat=kt,ClosestVendor=cv,DontDoThat=ddt,SellThat=st}
    local name=ctx.ns.order[1]
    local kinds={ClosestVendor={"cvn","notice","hud","prompt"},KeepThat={"kt","toast","tint","copy","tooltip"},
        DontDoThat={"ddt","toast","warning","mark","tooltip","explanation","prompt"}}
    local list=kinds[name]
    if list then
        for _,suffix in ipairs({""," unknown"}) do
            local before=#ctx.said()
            ctx.slash("/"..list[1].." preview"..suffix)
            local reply=table.concat(ctx.said()," ",before+1):lower()
            for i=2,#list do assert(reply:find(list[i],1,true),reply) end
        end
    end
    checks[name](ctx,LTTObserved[name],forbidden)
    ctx.eq(calls,0)
end)
