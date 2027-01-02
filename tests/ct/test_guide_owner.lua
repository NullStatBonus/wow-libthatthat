-- What belongs to the player: waypoint, tracked quest, navigation and saved tables, on every way in and out of a trip.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/owner "..name,H.fresh(run)) end
-- Only WoW Forever has a waypoint of the game.
local function slot(name,run)
    test(name,function(ctx,me,lib) if H.native then run(ctx,me,lib) else ctx.eq(C_Map.GetUserWaypoint,nil) end end)
end
-- The game tracks one thing: a quest or the waypoint.
local function quests(id)
    local q={id=id}
    local track=C_SuperTrack.SetSuperTrackedUserWaypoint
    C_SuperTrack.SetSuperTrackedUserWaypoint=function(on) if on then q.id=0 end return track(on) end
    C_SuperTrack.GetSuperTrackedQuestID=function() return q.id end
    C_SuperTrack.SetSuperTrackedQuestID=function(now) q.id=now;if now>0 then track(false) end end
    return q
end
-- A WaypointUI that shows its navigation with the waypoint of the game.
local function wui()
    local t=H.waypointui()
    local nav=WaypointUIAPI.Navigation
    nav.NewUserNavigation=function(o) t.now=o;if H.native then H.setPin(o.mapID,o.x/100,o.y/100,true) end end
    nav.ClearUserNavigation=function() t.now=nil;if H.native then C_Map.ClearUserWaypoint();C_SuperTrack.SetSuperTrackedUserWaypoint(false) end end
    return t
end
local goal={at(700,500,"Goal")}
local function route() return {at(700,500,"Post"),at(900,500,"Goal")} end
-- Errors of an addon go to the error display. Collect them here.
local function errors(run)
    local list,old={},geterrorhandler()
    seterrorhandler(function(e) list[#list+1]=tostring(e) end)
    local ok,why=pcall(run)
    seterrorhandler(old)
    if not ok then error(why,0) end
    return list
end

test("one addon with a broken saved table stops nobody else",function(ctx,me,lib)
    for _,field in ipairs({"settings","character"}) do
        local bad,good
        local heard=errors(function()
            local o={id="Bad",title="Bad",settings={},changed=function() end}
            o[field]=function() error("profile") end
            bad=lib.NewGuide(o)
            ctx.ok(bad,field)
            good=H.guide("Good",{settings={provider="ltt"}})
            ctx.ok(good.Start(goal));ctx.advance(.5)
            ctx.eq(good.Status().state,"active")
            ctx.ok(bad.Start(goal,{takeOver=true}));ctx.advance(.5)
            ctx.ok(bad.Active());ctx.eq(bad.Status().provider,"ltt")
            ctx.fire("PLAYER_ENTERING_WORLD",false,true);ctx.advance(6)
            bad.Release();good.Release();ctx.advance(.3)
        end)
        ctx.ok(#heard>=1 and heard[1]:find("profile",1,true),field);ctx.ok(#heard<=2,field.." reports "..#heard)
    end
end)
test("a callback that starts again keeps the order of what each addon hears",function(ctx,me)
    local log,a={},nil
    a=H.guide("A",{settings={provider="ltt"},changed=function(what,why)
        log[#log+1]="A "..what
        if why=="replaced" then a.Start(goal,{takeOver=true}) end
    end})
    local b=H.guide("B",{settings={provider="ltt"},changed=function(what) log[#log+1]="B "..what end})
    ctx.ok(a.Start(goal))
    local ok,why,who=b.Start(goal,{takeOver=true})
    ctx.ok(a.Active() and not b.Active())
    ctx.eq(table.concat(log,","),"A started,A stopped,A started")
    ctx.eq(ok,nil);ctx.eq(why,"busy");ctx.eq(who.id,"A")
end)

slot("a change from WaypointUI to the game keeps watching the waypoint",function(ctx,me)
    for _,make in ipairs({H.waypointui,wui}) do
        me.n=500;make()
        H.setPin(1413,.25,.75,true)
        local before=H.pin()
        local g,log,saved=H.guide("A",{settings={provider="waypointui"}})
        ctx.ok(g.Start(route()));ctx.advance(.3);ctx.eq(g.Status().provider,"waypointui")
        saved.provider="native";g.Refresh();ctx.advance(.3)
        ctx.eq(g.Status().provider,"native");ctx.eq(H.pin(),"1411 0.500 0.300 tracked")
        local kind,first=saved.waypoint.kind,saved.waypoint.before and saved.waypoint.before.map
        H.setPin(1413,.5,.5,true);ctx.advance(1.5);me.n=690;ctx.advance(.3)
        ctx.eq(H.pin(),"1413 0.500 0.500 tracked");ctx.eq(log[#log],"stopped player");ctx.eq(kind,"native");ctx.eq(first,1413);me.n=500
        -- And without a new waypoint the first one comes back.
        H.setPin(1413,.25,.75,true);saved.provider="waypointui"
        ctx.ok(g.Start(route()));ctx.advance(.3)
        saved.provider="native";ctx.advance(.3);saved.provider="waypointui";ctx.advance(.3);saved.provider="ltt";ctx.advance(.3)
        ctx.eq(H.pin(),before);ctx.eq(saved.waypoint,nil)
        g.Release()
    end
end)
slot("nobody takes a waypoint that cannot be read",function(ctx,me)
    for _,kind in ipairs({"waypointui","native"}) do
        wui()
        H.setPin(1413,.25,.75,true)
        local before=H.pin()
        local g,_,saved=H.guide("A",{settings={provider=kind}})
        local get,tracks=C_Map.GetUserWaypoint,C_SuperTrack.IsSuperTrackingUserWaypoint
        C_Map.GetUserWaypoint=function() error("not now") end
        ctx.ok(g.Start(goal));ctx.advance(.3)
        ctx.eq(g.Status().provider,"ltt",kind)
        C_Map.GetUserWaypoint=get
        g.Stop();ctx.advance(6);ctx.eq(H.pin(),before);ctx.eq(saved.waypoint,nil)
        -- The place alone is not enough: how the player tracked it must come back too.
        local hidden={}
        issecretvalue=function(v) return v==hidden end
        C_SuperTrack.IsSuperTrackingUserWaypoint=function() return hidden end
        ctx.ok(g.Start(goal));ctx.advance(.3)
        C_SuperTrack.IsSuperTrackingUserWaypoint=tracks
        issecretvalue=nil
        g.Stop();ctx.advance(6);ctx.eq(H.pin(),before,kind)
        g.Release()
    end
end)
slot("the newer waypoint of the player survives the end of WaypointUI",function(ctx,me)
    local t=wui()
    local own="1413 0.500 0.500 tracked"
    local ends={
        stop=function(g) g.Stop() end,
        release=function(g) g.Release() end,
        ["next stop"]=function(g) me.n=690;ctx.advance(.3);ctx.eq(g.Status().point,2);g.Stop() end,
        provider=function(g,saved) saved.provider="ltt";g.Refresh();ctx.advance(.3) end,
        ["to the game"]=function(g,saved) saved.provider="native";g.Refresh();ctx.advance(.3);g.Stop() end,
        ["another addon"]=function(g) local b=H.guide("B",{settings={provider="ltt"}});ctx.ok(b.Start(goal,{takeOver=true}));ctx.advance(.3);b.Release() end,
        arrival=function(g) me.n=690;ctx.advance(.3);me.n=890;ctx.advance(.3) end,
        continent=function(g) me.inst=0;ctx.advance(.3) end,
        vanished=function(g) local api=WaypointUIAPI;g.Stop();WaypointUIAPI=api end,
    }
    for name,finish in pairs(ends) do
        me.n,me.inst=500,1
        H.setPin(1413,.25,.75,true)
        local g,_,saved=H.guide("A",{settings={provider="waypointui"}})
        ctx.ok(g.Start(route()));ctx.advance(.3);ctx.eq(g.Status().provider,"waypointui",name)
        H.setPin(1413,.5,.5,true);ctx.advance(1.2)
        finish(g,saved);ctx.advance(.3)
        ctx.eq(H.pin(),own,name);ctx.eq(t.now,nil,name.." leaves no navigation")
        g.Release();ctx.advance(6);ctx.eq(H.pin(),own,name.." later");ctx.eq(saved.waypoint,nil,name)
    end
end)
slot("every way out gives the waypoint and the quest back after each provider",function(ctx,me)
    for _,kind in ipairs({"native","waypointui"}) do
        wui()
        local q=quests(0)
        for name,finish in pairs({stop=function(g) g.Stop() end,release=function(g) g.Release() end,
                arrival=function() me.n=690;ctx.advance(.3);me.n=890;ctx.advance(.3) end,
                provider=function(g,saved) saved.provider="ltt";ctx.advance(.3) end,
                continent=function() me.inst=0;ctx.advance(.3) end}) do
            for _,own in ipairs({"waypoint","quest","both"}) do
                me.n,me.inst=500,1
                C_Map.ClearUserWaypoint();q.id=0;C_SuperTrack.SetSuperTrackedUserWaypoint(false)
                if own~="quest" then H.setPin(1413,.25,.75,own=="waypoint") end
                if own~="waypoint" then C_SuperTrack.SetSuperTrackedQuestID(77) end
                local before,what=H.pin(),kind.." "..name.." "..own
                local g,_,saved=H.guide("A",{settings={provider=kind}})
                ctx.ok(g.Start(route()));ctx.advance(.3);ctx.eq(g.Status().provider,kind,what);ctx.ok(H.pin()~=before,what)
                finish(g,saved);ctx.advance(.3)
                ctx.eq(H.pin(),before,what);ctx.eq(q.id,own=="waypoint" and 0 or 77,what);ctx.eq(saved.waypoint,nil,what)
                g.Release()
            end
        end
    end
end)
test("a navigation of the player in WaypointUI stays from the first moment",function(ctx,me)
    for _,make in ipairs({H.waypointui,wui}) do
        local t=make()
        local mine={name="Mine",flags="Other"}
        t.now=mine;me.n=500
        local g,log,saved=H.guide("A",{settings={provider="waypointui"}})
        ctx.ok(g.Start(route()));ctx.advance(1.5)
        ctx.eq(t.now,mine);ctx.eq(g.Status().provider,H.native and "native" or "ltt")
        me.n=690;ctx.advance(.3);ctx.eq(t.now,mine);ctx.eq(g.Status().point,2)
        g.Stop();ctx.eq(t.now,mine);ctx.eq(H.pin(),nil)
        -- One that nobody can read stays too.
        WaypointUIAPI.Navigation.GetUserNavigation=function() error("not now") end
        ctx.ok(g.Start(route()));ctx.advance(1.5);ctx.eq(t.now,mine);g.Stop();ctx.eq(t.now,mine)
        -- It ends, and the next point can use WaypointUI again.
        WaypointUIAPI.Navigation.GetUserNavigation=function() return t.now end
        t.now,me.n=nil,500
        ctx.ok(g.Start(route()));ctx.advance(.3);ctx.eq(g.Status().provider,"waypointui")
        g.Release();ctx.eq(t.now,nil)
    end
end)
slot("a quest that the game refuses once comes back later",function(ctx,me)
    for _,kind in ipairs({"native","waypointui"}) do
        wui()
        local q=quests(0)
        local function trip(own)
            C_Map.ClearUserWaypoint();C_SuperTrack.SetSuperTrackedUserWaypoint(false)
            if own then H.setPin(1413,.25,.75,false) end
            C_SuperTrack.SetSuperTrackedQuestID(77)
            local g,_,saved=H.guide("A",{settings={provider=kind}})
            ctx.ok(g.Start(goal));ctx.advance(.3);ctx.eq(q.id,0,kind)
            local set,calls=C_SuperTrack.SetSuperTrackedQuestID,0
            C_SuperTrack.SetSuperTrackedQuestID=function(id) calls=calls+1;if calls==1 then error("not now") end return set(id) end
            g.Stop();ctx.ok(saved.waypoint,"the record stays")
            return g,saved,function() C_SuperTrack.SetSuperTrackedQuestID=set;g.Release() end
        end
        for _,own in ipairs({false,true}) do
            local pin=own and "1413 0.250 0.750" or nil
            local g,saved,done=trip(own)
            ctx.eq(H.pin(),pin);ctx.advance(6);ctx.eq(q.id,77,kind);ctx.eq(H.pin(),pin);ctx.eq(saved.waypoint,nil);done()
            -- A quest or a waypoint that the player chose in the meantime stays.
            g,saved,done=trip(own);q.id=88;ctx.advance(6);ctx.eq(q.id,88);ctx.eq(H.pin(),pin);ctx.eq(saved.waypoint,nil);done()
            g,saved,done=trip(own);H.setPin(1413,.5,.5,true);ctx.advance(6);ctx.eq(q.id,0);ctx.eq(H.pin(),"1413 0.500 0.500 tracked");ctx.eq(saved.waypoint,nil);done()
            -- The next trip takes the debt over.
            g,saved,done=trip(own);ctx.ok(g.Start(goal));ctx.advance(.3);g.Stop();ctx.eq(q.id,77);ctx.eq(H.pin(),pin);ctx.eq(saved.waypoint,nil);done()
        end
    end
end)
slot("the tracking of the waypoint comes back later too",function(ctx,me)
    H.setPin(1413,.25,.75,true)
    local g,_,saved=H.guide("A",{settings={provider="native"}})
    ctx.ok(g.Start(goal));ctx.advance(.3)
    local track,calls=C_SuperTrack.SetSuperTrackedUserWaypoint,0
    C_SuperTrack.SetSuperTrackedUserWaypoint=function(on) if on then calls=calls+1;if calls==1 then error("not now") end end return track(on) end
    g.Stop();ctx.eq(H.pin(),"1413 0.250 0.750");ctx.ok(saved.waypoint)
    ctx.advance(6);ctx.eq(H.pin(),"1413 0.250 0.750 tracked");ctx.eq(saved.waypoint,nil)
end)
slot("an open debt survives the release and a change of the profile",function(ctx,me,lib)
    for _,how in ipairs({"release","profile"}) do
        H.setPin(1413,.25,.75,true)
        local before,first,second=H.pin(),{},{}
        local profile=first
        local g=H.guide("A",{settings={provider="native"},character=function() return profile end})
        ctx.ok(g.Start(goal));ctx.advance(.3)
        local get=C_Map.GetUserWaypoint
        C_Map.GetUserWaypoint=function() error("not now") end
        if how=="release" then g.Release() else g.Stop();profile=second end
        ctx.ok(first.waypoint);ctx.advance(12);ctx.ok(first.waypoint,"it asks again and again")
        C_Map.GetUserWaypoint=get;ctx.advance(6)
        ctx.eq(H.pin(),before,how);ctx.eq(first.waypoint,nil);ctx.eq(second.waypoint,nil)
        g.Release()
        -- A waypoint that the player sets in the meantime stays.
        profile=first
        g=H.guide("A",{settings={provider="native"},character=function() return profile end})
        ctx.ok(g.Start(goal));ctx.advance(.3)
        C_Map.GetUserWaypoint=function() error("not now") end
        g.Release();C_Map.GetUserWaypoint=get
        H.setPin(1413,.5,.5,false);ctx.advance(6);ctx.eq(H.pin(),"1413 0.500 0.500");ctx.eq(first.waypoint,nil)
    end
    ctx.eq(next(lib.guides.debts),nil)
end)
slot("a debt never touches the trip of another addon",function(ctx,me)
    H.setPin(1413,.25,.75,true)
    local before=H.pin()
    local a,_,first=H.guide("A",{settings={provider="native"}})
    local b=H.guide("B",{settings={provider="native"}})
    ctx.ok(a.Start(goal));ctx.advance(.3)
    local get=C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint=function() error("not now") end
    a.Release()
    C_Map.GetUserWaypoint=get
    ctx.ok(b.Start({at(300,500,"There")}));ctx.advance(12)
    ctx.eq(H.pin(),"1411 0.500 0.700 tracked")
    b.Stop();ctx.eq(H.pin(),before);ctx.eq(first.waypoint,nil)
end)
slot("an addon that loads later still has its debt",function(ctx,me)
    -- The reload left the waypoint of B on the map, and A starts before B is there.
    local saved={provider="native",waypoint={kind="native",map=1411,x=.5,y=.3,before={map=1413,x=.25,y=.75,tracked=true}}}
    H.setPin(1411,.5,.3,true)
    local a=H.guide("A",{settings={provider="native"}})
    ctx.ok(a.Start({at(300,500,"There")}));ctx.advance(.3)
    local b=H.guide("B",{settings=saved});ctx.advance(6)
    ctx.eq(H.pin(),"1411 0.500 0.700 tracked")
    a.Stop();ctx.advance(6);ctx.eq(H.pin(),"1413 0.250 0.750 tracked");ctx.eq(saved.waypoint,nil)
end)
test("the arrow shows the way while nothing can be saved",function(ctx,me)
    local t=wui()
    local place
    if H.native then H.setPin(1413,.25,.75,true) end
    local before=H.pin()
    for _,kind in ipairs({"waypointui","native"}) do
        place=nil
        local g=H.guide("A",{settings={provider=kind},character=function() return place end})
        ctx.ok(g.Start(goal));ctx.advance(.5)
        ctx.eq(g.Status().provider,"ltt",kind);ctx.eq(H.pin(),before);ctx.eq(t.now,nil)
        -- The table arrives, so now the player's choice works.
        place={};ctx.advance(.5)
        ctx.eq(g.Status().provider,(kind=="waypointui" or H.native) and kind or "waypointui")
        ctx.ok(not H.native or place.waypoint.before.map==1413)
        g.Release();ctx.eq(H.pin(),before);ctx.eq(t.now,nil);ctx.eq(place.waypoint,nil)
    end
end)
test("moving the arrow changes only the profile where it began",function(ctx,me,lib)
    local one,two={provider="ltt",position={point="CENTER",x=100,y=100}},{provider="ltt",position={point="CENTER",x=-200,y=-50}}
    local profile=one
    local g=H.guide("A",{settings=function() return profile end})
    ctx.ok(g.Lock(false));ctx.advance(.3)
    local f=lib.guides.arrow
    local function press(key) f.mover:GetScript("OnKeyDown")(f.mover,key) end
    press("RIGHT");ctx.eq(math.floor(one.position.x+.5)>100,true)
    profile=two;g.Refresh();press("ESCAPE");ctx.advance(.3)
    ctx.eq(two.position.x,-200);ctx.eq(one.position.x,100)
    -- Without a key, the change of the profile ends the move and keeps what the player did.
    profile=one
    ctx.ok(g.Lock(false));ctx.advance(.3);press("RIGHT");ctx.advance(.1)
    local moved=one.position.x
    profile=two;g.Refresh();ctx.advance(.3)
    ctx.eq(g.Status().moving,false);ctx.ok(not f.mover:IsVisible());ctx.eq(one.position.x,moved);ctx.eq(two.position.x,-200)
end)
slot("a reload gives back what each provider took, and keeps what is newer",function(ctx,me)
    for _,kind in ipairs({"native","waypointui"}) do
        local t=wui()
        local q=quests(0)
        for _,newer in ipairs({false,true}) do
            for _,own in ipairs({"waypoint","quest"}) do
                local what=kind.." "..own..(newer and " newer" or "")
                C_Map.ClearUserWaypoint();q.id=0
                -- What the game and the addon load again.
                local function load()
                    return {provider="ltt",waypoint={kind=kind,map=1411,x=.5,y=.3,before=own=="waypoint" and {map=1413,x=.25,y=.75,tracked=true} or nil,quest=own=="quest" and 77 or nil}}
                end
                if kind=="waypointui" then t.now={name="Goal",flags="LibThatThat"} end
                if newer then H.setPin(1413,.5,.5,true) else H.setPin(1411,.5,.3,true) end
                local saved=load()
                local g=H.guide("A",{settings=saved});ctx.advance(6)
                ctx.eq(H.pin(),newer and "1413 0.500 0.500 tracked" or own=="waypoint" and "1413 0.250 0.750 tracked" or nil,what)
                ctx.eq(q.id,own=="quest" and not newer and 77 or 0,what);ctx.eq(t.now,nil,what);ctx.eq(saved.waypoint,nil,what)
                g.Release()
            end
        end
    end
end)
slot("a provider that fails halfway and a profile that changes lose nothing",function(ctx,me)
    wui()
    H.setPin(1413,.25,.75,true)
    local before=H.pin()
    local one,two={},{}
    local home=one
    local nav=WaypointUIAPI.Navigation
    local set=nav.NewUserNavigation
    nav.NewUserNavigation=function(o) set(o);error("broken") end
    local g,_,saved=H.guide("A",{settings={provider="waypointui"},character=function() return home end})
    ctx.ok(g.Start(route()));ctx.advance(.3)
    ctx.eq(g.Status().provider,"native");ctx.eq(one.waypoint.before.map,1413)
    saved.provider="ltt";ctx.advance(.3);ctx.eq(H.pin(),before);ctx.eq(one.waypoint,nil)
    nav.NewUserNavigation=set
    for _,kind in ipairs({"native","waypointui"}) do
        home,me.n,saved.provider=one,500,kind
        ctx.ok(g.Start(route()));ctx.advance(.3);ctx.ok(one.waypoint,kind)
        home=two;g.Refresh();me.n=690;ctx.advance(.3);ctx.eq(g.Status().point,2);ctx.ok(one.waypoint.before.map==1413,kind)
        g.Stop();ctx.eq(H.pin(),before,kind);ctx.eq(one.waypoint,nil);ctx.eq(two.waypoint,nil)
    end
end)
-- TomTom tells whether a waypoint is still there.
test("a TomTom waypoint that the player removes stays away, and the arrow shows the way",function(ctx,me,lib)
    local tt=H.tomtom()
    TomTom.IsValidWaypoint=function(_,uid) for _,v in ipairs(tt.shown) do if v==uid then return true end end return false end
    local g,log=H.guide("A")
    local function start() me.n=500;ctx.ok(g.Start(route()));ctx.advance(1.5);ctx.eq(g.Status().provider,"tomtom");ctx.ok(not lib.guides.arrow or not lib.guides.arrow:IsVisible()) end
    start()
    table.remove(tt.shown);ctx.advance(1.5)
    ctx.eq(g.Status().provider,"ltt");ctx.ok(g.Status().arrow);ctx.eq(log[#log],"started")
    me.n=690;ctx.advance(.3);ctx.eq(g.Status().point,2);ctx.eq(#tt.shown,0);ctx.eq(g.Status().provider,"ltt");ctx.eq(H.pin(),nil)
    -- A new trip asks TomTom again. Close to the point TomTom removes it by itself, and the next point shows.
    start()
    me.n=670;ctx.advance(.3);table.remove(tt.shown);ctx.advance(1.5);ctx.eq(g.Status().provider,"ltt")
    me.n=690;ctx.advance(.3);ctx.eq(g.Status().provider,"tomtom");ctx.eq(#tt.shown,1)
    g.Stop();ctx.eq(#tt.shown,0)
end)
test("a TomTom that cannot tell keeps its waypoint",function(ctx,me)
    H.tomtom()
    local hidden={}
    issecretvalue=function(v) return v==hidden end
    for _,ask in ipairs({false,function() error("not now") end,function() return hidden end}) do
        TomTom.IsValidWaypoint=ask or nil
        local g=H.guide("A")
        ctx.ok(g.Start(goal));ctx.advance(2.5);ctx.eq(g.Status().provider,"tomtom")
        g.Release()
    end
    issecretvalue=nil
end)
slot("WaypointUI that changes the waypoint and then fails loses nothing",function(ctx,me)
    wui()
    local nav=WaypointUIAPI.Navigation
    local set=nav.NewUserNavigation
    H.setPin(1413,.25,.75,true)
    local before=H.pin()
    for name,fail in pairs({["false"]=function() return false end,error=function() error("broken") end}) do
        for _,can in ipairs({true,false}) do
            nav.NewUserNavigation=function(o) set(o);return fail() end
            local on=C_Map.CanSetUserWaypointOnMap
            if not can then C_Map.CanSetUserWaypointOnMap=function(id) return id==1413 end end
            local g,_,saved=H.guide("A",{settings={provider="waypointui"}})
            ctx.ok(g.Start(route()));ctx.advance(1.5)
            ctx.ok(saved.waypoint==nil and H.pin()==before or saved.waypoint.before.map==1413,name)
            g.Stop();ctx.advance(6);ctx.eq(H.pin(),before,name);ctx.eq(saved.waypoint,nil,name)
            C_Map.CanSetUserWaypointOnMap=on
            g.Release()
        end
    end
end)
