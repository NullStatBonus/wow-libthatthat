-- LTT Guide Lab: the panel, all scenarios, every control, the small form, the reload and the copied text.
local ct=...
local H=require("guide_helpers")
local function rows(frame)
    local all={}
    local function find(f)
        for _,r in ipairs({f:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetTop() and (r:GetText() or "")~="" then all[#all+1]={t=r:GetText(),r=r,y=r:GetTop(),x=r:GetLeft()} end
        end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then find(c) end end
    end
    find(frame)
    return all
end
local function named(frame,text) for _,e in ipairs(rows(frame)) do if e.t==text then return e.r:GetParent(),e.r end end end
local function has(frame,part) for _,e in ipairs(rows(frame)) do if e.t:find(part,1,true) then return e.t end end end
-- A lab in the flat test world. world() makes it again, because a reload clears the functions.
local function world(ctx)
    local me=H.world()
    local names={[1411]="Redrock",[1413]="Dryland",[1429]="Greenwood"}
    local info=C_Map.GetMapInfo
    C_Map.GetBestMapForUnit=function() return me.inst==0 and 1429 or 1411 end
    -- A continent around the small maps, because long routes leave them.
    local spot=C_Map.GetWorldPosFromMapPos
    C_Map.GetWorldPosFromMapPos=function(id,at)
        if id==1414 then return 1,CreateVector2D(4000-at.y*8000,4000-at.x*8000) end
        return spot(id,at)
    end
    C_Map.GetMapInfo=function(id)
        if id==1414 then return {mapID=id,name="Farland",mapType=2,parentMapID=0} end
        local i=info(id)
        if i then i.name=names[id]; i.parentMapID=id==1429 and 0 or 1414 end
        return i
    end
    UnitOnTaxi=function() return false end
    GetRealZoneText=function() return "Redrock" end
    GetSubZoneText=function() return "Dusty Well" end
    return me
end
local function lab(name,run)
    ct.test("guide lab/"..name,function(ctx)
        local me=world(ctx)
        UIParent:SetSize(1280,720)
        ctx.advance(.1)
        ctx.slash("/guidelab")
        ctx.advance(.3)
        local ns=ctx.ns
        local function press(text,frame)
            frame=frame or ns.panel.frame
            local b=named(frame,text)
            ctx.ok(b,text)
            ctx.ok(not b.IsEnabled or b:IsEnabled(),text.." is off")
            ctx.click(b);ctx.advance(.4)
        end
        run(ctx,me,ns,press)
    end)
end
local function tab(ns,press,name)
    press(has(ns.panel.frame,name))
end

lab("opens at its place with the full size and closes",function(ctx,me,ns)
    local f=ns.panel.frame
    ctx.eq(f:GetWidth(),440);ctx.eq(f:GetHeight(),540)
    ctx.eq(math.floor(f:GetLeft()+.5),16);ctx.eq(math.floor(UIParent:GetTop()-f:GetTop()+.5),90)
    for _,t in ipairs({"LTT Guide Lab",ns.client,"Routes 1/15","Drawing","Control","Status 0/15","Run all","Previous","Next","Good","Needs work","Start","Small bar","Copy results"}) do
        ctx.ok(named(f,t),t)
    end
    for _,e in ipairs(rows(f)) do
        ctx.ok(e.r:GetRight()<=f:GetRight()+1,e.t.." is cut")
    end
    ctx.slash("/guidelab");ctx.ok(not f:IsShown())
end)
lab("starts each of the 15 scenarios",function(ctx,me,ns,press)
    ctx.eq(#ns.scenarios,15)
    press("Run all")
    for i,s in ipairs(ns.scenarios) do
        me.n,me.w,me.inst,me.facing=500,500,1,0
        if i>1 then press("Next") end
        ctx.eq(ns.Scenario(),s);ctx.eq(ns.problem,nil,s.id)
        ctx.advance(.3)
        local state=s.id=="arrive-now" and "arrived" or s.id=="other-continent" and "away" or "active"
        ctx.eq(ns.guide.Status().state,state,s.id)
        ctx.ok(has(ns.panel.frame,i.." / 15"),s.id)
        if s.id=="behind" then ctx.ok(ns.Live().heading:find("180° behind",1,true),ns.Live().heading) end
        if s.id=="straight-100" then ctx.eq(ns.Live().heading,"0° ahead");ctx.eq(ns.Live().distance,"100 yd") end
        if s.id=="sharp-turn" then
            me.n=435;ctx.advance(.3);me.n=565;ctx.advance(.6);ctx.eq(ns.Live().heading,"90° right")
            ctx.eq(ns.Live().stop,"Side street end")
        end
        if s.id=="walk-flight-walk" then ctx.eq(ns.guide.Status().points,4) end
        if s.id=="dungeon" then
            me.n=nil;ctx.advance(.5);ctx.eq(ns.guide.Status().state,"hidden");ctx.ok(has(ns.panel.frame,"No position"))
            me.n=500
        end
        if s.id=="replace-walking" then
            ctx.eq(ns.guide.Status().title,"First route turn");press("Swap route")
            ctx.eq(ns.guide.Status().title,"Swapped turn");press("Swap route");ctx.eq(ns.guide.Status().title,"First route turn")
        end
        if s.id=="stop-resume" then
            me.n,me.w=565,480;ctx.advance(.4);ctx.eq(ns.guide.Status().title,"Resumed finish")
            press("Stop");ctx.eq(ns.guide.Status().state,"off");press("Resume")
            ctx.eq(ns.guide.Status().title,"Resumed finish")
        end
    end
    press("Next");ctx.eq(ns.runAll,nil);ctx.ok(ns.message.text:find("All 15",1,true))
    press("Previous");ctx.eq(ns.db.current,14)
end)
lab("explains a place without a position and a route off the map",function(ctx,me,ns,press)
    me.n=nil
    for i,s in ipairs(ns.scenarios) do
        ns.Load(i);ctx.advance(.2)
        if s.id=="dungeon" then ctx.eq(ns.problem,nil);ctx.eq(ns.guide.Status().state,"hidden")
        else ctx.ok(ns.problem:find("Go outdoors",1,true),s.id);ctx.ok(has(ns.panel.frame,"Go outdoors"),s.id) end
    end
    tab(ns,press,"Status");ns.Ask();ns.TakeOver();ctx.advance(.3)
    me.n,me.w=3990,500
    ns.Load(1);ctx.ok(ns.problem:find("leaves the map",1,true))
end)
lab("changes every drawing choice",function(ctx,me,ns,press)
    local map=H.map(1411)
    ns.Load(1);ctx.advance(.3)
    tab(ns,press,"Drawing")
    local set,arrow=ns.db.settings,ns.lib.guides.arrow
    press("Arrow");ctx.eq(set.arrow,false);ctx.ok(not arrow:IsVisible());ctx.ok(ns.Live().why:find("off in Drawing",1,true));press("Arrow");ctx.ok(arrow:IsVisible())
    for title,key in pairs({["Lines on world map"]="world",["Lines on minimap"]="minimap",Spark="spark"}) do
        press(title);ctx.eq(set[key],false,title);press(title);ctx.eq(set[key],nil,title)
    end
    local function kinds() local n={} for _,v in ipairs(ns.lib.guides.members.LTTGuideLab.notes or {}) do n[v.kind]=(n[v.kind] or 0)+1 end return n end
    for title,kind in pairs({["Shaded quest area"]="area",["Numbered stops"]="number",["Flight master icons"]="icon",["Danger circle"]="circle",["Extra lines (detour)"]="line",["Text labels & note"]="label"}) do
        local before=kinds()[kind]~=nil
        press(title);ctx.eq(kinds()[kind]~=nil,not before,title)
        press(title);ctx.eq(kinds()[kind]~=nil,before,title)
    end
    press("Map notes (all kinds)");ctx.eq(set.notes,false);ctx.ok(has(ns.panel.frame,"Map notes is off"))
    local off=kinds().area;ctx.click(named(ns.panel.frame,"Shaded quest area"));ctx.eq(kinds().area,off)
    press("Map notes (all kinds)");ctx.eq(set.notes,nil)
    press("Move");ctx.ok(ns.guide.Status().moving);ctx.ok(named(ns.panel.frame,"Done moving"))
    arrow.mover:GetScript("OnKeyDown")(arrow.mover,"RIGHT")
    arrow.mover:GetScript("OnKeyDown")(arrow.mover,"ENTER");ctx.advance(.5)
    ctx.ok(set.position);ctx.ok(named(ns.panel.frame,"Move"))
    press("Lock position");ctx.ok(ns.guide.Status().moving);press("Lock position");ctx.ok(not ns.guide.Status().moving)
    press("Reset position");ctx.eq(set.position,nil)
    -- Size and opacity: type a number in each box.
    local boxes={}
    local function find(f) for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then if c:IsObjectType("EditBox") then boxes[#boxes+1]=c end; find(c) end end end
    find(ns.panel.frame);ctx.eq(#boxes,4)
    for i,v in ipairs({"150","60","125","80"}) do boxes[i]:SetFocus();boxes[i]:SetText(v);boxes[i]:GetScript("OnTextChanged")(boxes[i],true);boxes[i]:GetScript("OnEnterPressed")(boxes[i]);ctx.advance(.3) end
    ctx.eq(set.scale,1.5);ctx.eq(set.opacity,.6);ctx.eq(set.worldScale,1.25);ctx.eq(set.minimapScale,.8)
    -- Only the look goes back. What shows and who shows the way stay.
    set.provider,set.marker,set.world,set.position="ltt","both",false,{point="CENTER",x=1,y=2}
    press("Default look");ctx.eq(set.scale,nil);ctx.eq(set.opacity,nil);ctx.eq(set.worldScale,1.25)
    press("Default sizes");ctx.eq(set.worldScale,nil);ctx.eq(set.minimapScale,nil)
    ctx.eq(set.provider,"ltt");ctx.eq(set.marker,"both");ctx.eq(set.world,false);ctx.eq(set.position.x,1)
end)
lab("changes who shows the way and who may guide",function(ctx,me,ns,press)
    ns.Load(1);ctx.advance(.3)
    tab(ns,press,"Control")
    local era=not H.native
    ctx.eq(named(ns.panel.frame,"Automatic")~=nil,true)
    local function pick(now,entry) press(now);press(entry,UIParent) end
    pick("Automatic","LTT arrow");ctx.eq(ns.db.settings.provider,"ltt");ctx.eq(ns.guide.Status().provider,"ltt")
    pick("LTT arrow","Automatic");ctx.eq(ns.db.settings.provider,nil)
    if not era then
        ctx.eq(ns.guide.Status().provider,"native")
        pick("Hide the LTT arrow","Show both");ctx.eq(ns.db.settings.marker,"both")
        pick("Automatic","Game waypoint");ctx.eq(ns.db.settings.provider,"native")
    end
    press("Second addon asks to guide");ctx.ok(ns.guide.Active() and not ns.second.Active());ctx.ok(ns.message.text:find("keeps control",1,true))
    press("Take over");ctx.ok(ns.second.Active());ctx.eq(ns.Live().who,"Second addon")
    press("Take back");ctx.ok(ns.guide.Active() and not ns.second.Active())
    for _,name in ipairs({"Player sets their own pin","Restore the player's pin"}) do
        ctx.eq(named(ns.panel.frame,name):IsEnabled()==true,not era,name)
    end
    if era then return end
    press("Player sets their own pin");ctx.ok(not ns.guide.Active());ctx.ok(ns.pinned)
    local own=H.pin();ctx.ok(own)
    ns.Load(1);ctx.advance(.4);ctx.ok(ns.guide.Active());ctx.ok(H.pin()~=own)
    press("Restore the player's pin");ctx.eq(H.pin(),own);ctx.ok(ns.message.text:find("gave the waypoint back",1,true))
end)
lab("records, goes back and clears",function(ctx,me,ns,press)
    tab(ns,press,"Control")
    ctx.ok(not named(ns.panel.frame,"Go back"):IsEnabled())
    press("Start recording")
    local function walk(n) for _=1,n do me.n=me.n+10;ctx.advance(.2) end end
    walk(12);ctx.advance(.5)
    ctx.ok(ns.Live().trail>=4);press("Go back");ctx.eq(ns.guide.Status().back,true)
    press("Clear");ctx.advance(.6);ctx.ok(ns.Live().trail<=1);ctx.ok(ns.Recording())
    press("Stop recording");ctx.eq(ns.Live().trail,0)
end)
lab("works in the small form",function(ctx,me,ns,press)
    press("Small bar")
    local f=ns.panel.frame
    ctx.eq(f:GetWidth(),348);ctx.ok(f:GetHeight()<220,f:GetHeight())
    ctx.eq(math.floor(f:GetLeft()+.5),16);ctx.eq(math.floor(UIParent:GetTop()-f:GetTop()+.5),90)
    press("Start");ctx.ok(ns.guide.Active());ctx.ok(has(f,"1/15 · Straight"));ctx.ok(has(f,"100 yd · 0° ahead"))
    for _,e in ipairs(rows(f)) do ctx.ok(e.r:GetRight()<=f:GetRight()+1 and e.r:GetBottom()>=f:GetBottom()-1,e.t.." is cut") end
    press("Good");ctx.eq(ns.Result("straight-100").verdict,"good")
    press("Next");press("Needs work");ctx.eq(ns.Result("gentle-bends").verdict,"work")
    press("Needs work");ctx.eq(ns.Result("gentle-bends").verdict,nil)
    press("Previous");ctx.eq(ns.db.current,1);press("Stop");ctx.ok(not ns.guide.Active())
    local fold
    for _,b in ipairs({f:GetChildren()}) do if type(b.glyph)=="table" and b.glyph.name=="chevron-down" then fold=b end end
    ctx.ok(fold,"expand button");ctx.click(fold)
    ctx.advance(.3);ctx.eq(f:GetWidth(),440)
end)
lab("goes on after a reload",function(ctx,me,ns,press)
    me.n,me.w=500,500
    for i,s in ipairs(ns.scenarios) do if s.id=="stop-resume" then ns.Load(i) end end
    ns.Judge("good");ns.SetNote("Fine");ns.Set("scale",1.5)
    ctx.advance(.3);me.n,me.w=565,480;ctx.advance(.4);ctx.eq(ns.guide.Status().title,"Resumed finish")
    ctx.reload()
    local now=world(ctx);now.n,now.w=565,480
    ctx.advance(1.5)
    ns=ctx.ns
    ctx.ok(ns.guide.Active());ctx.eq(ns.guide.Status().title,"Resumed finish");ctx.ok(ns.panel.frame:IsShown())
    ctx.eq(ns.Scenario().id,"stop-resume");ctx.eq(ns.Result("stop-resume").verdict,"good");ctx.eq(ns.Result("stop-resume").note,"Fine")
    ctx.eq(ns.db.settings.scale,1.5)
end)
lab("keeps names out of the results and asks before it clears them",function(ctx,me,ns,press)
    ns.Load(1)
    local name,realm=UnitName("player"),GetRealmName()
    ns.Judge("work")
    ns.SetNote("Arrow shook near Dusty Well for "..name:lower().." on "..realm.." in Redrock | ok")
    local boxes={}
    local function find(f) for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then if c:IsObjectType("EditBox") then boxes[#boxes+1]=c end; find(c) end end end
    find(ns.panel.frame);ctx.eq(#boxes,1);ctx.ok(boxes[1]:GetText():find("Arrow shook",1,true))
    ns.db.results["sharp-turn"]={verdict="good",note="Seen by "..name} -- an older note goes through the same filter
    for i=1,#ns.scenarios do
        ns.Load(i);ctx.advance(.3)
        local text=ns.Report()
        for _,bad in ipairs({name,realm,"Redrock","Dusty Well","Dryland","Greenwood","Farland"}) do ctx.eq(text:lower():find(bad:lower(),1,true),nil,bad.." in scenario "..i) end
    end
    ns.Load(1)
    local text=ns.Report()
    for _,part in ipairs({"Client: "..ns.client,"Build: ","LibThatThat: minor 22","Active scenario: 1/15 Straight line 100 yards","Active verdict: Needs work — Arrow shook","[Good] 3. Sharp turn","Size=100%","(2/15 reviewed)"}) do
        ctx.ok(text:find(part,1,true),part)
    end
    press("Copy results");ctx.ok(ns.panel.copy.IsOpen());ns.panel.copy.Close()
    tab(ns,press,"Status 2");press("Clear results")
    ctx.eq(ns.Counts(),1);press("Cancel",ns.panel.ask.frame);ctx.eq(ns.Counts(),1)
    press("Clear results");press("Clear results",ns.panel.ask.frame)
    ctx.eq(select("#",ns.Counts()),2);ctx.eq(ns.Counts(),0);ctx.eq(next(ns.db.results) and ns.Result("straight-100").note,nil)
end)
lab("shows every page without a cut text",function(ctx,me,ns,press)
    local f=ns.panel.frame
    local function look(name)
        ctx.advance(.3)
        for _,e in ipairs(rows(f)) do ctx.ok(e.r:GetRight()<=f:GetRight()+1,e.t.." is cut on "..name) end
        if ctx.capture then ctx.capture("lab."..name) end
    end
    ns.Load(8);ns.Judge("good")
    for _,name in ipairs({"Routes","Drawing","Control","Status"}) do
        tab(ns,press,name);look(name:lower())
        -- The rest of a long page.
        local function down(p) for _,c in ipairs({p:GetChildren()}) do
            if c:IsVisible() then if c:IsObjectType("ScrollFrame") and c:GetVerticalScrollRange()>1 then c:SetVerticalScroll(c:GetVerticalScrollRange());c.moved=true end;down(c) end
        end end
        if name=="Drawing" or name=="Control" then down(f);look(name:lower().."-end") end
    end
    press("Small bar");look("small")
    -- The arrow of LTT: ahead and behind.
    ns.Set("provider","ltt")
    for _,v in ipairs({{"ahead",1},{"behind",4}}) do
        ns.Load(v[2]);ctx.advance(2)
        ctx.eq(ns.lib.guides.arrow.pic.drawn,v[1]);look("arrow-"..v[1])
    end
end)
-- Only WoW Forever has a waypoint of the game.
local function slot(name,run) lab(name,function(ctx,me,ns,press) if H.native then run(ctx,me,ns,press) else ctx.eq(ns.slot,false) end end) end
slot("starts and restores while the game hides the waypoint",function(ctx,me,ns)
    H.setPin(1411,.2,.2,true)
    local old,hidden=C_Map.GetUserWaypoint,{}
    -- What the game hides cannot be read at all.
    C_Map.GetUserWaypoint=function() return setmetatable({},{__index=function() error("hidden") end}) end
    ns.Load(1);ctx.advance(.3);ctx.ok(ns.guide.Active())
    ns.RestorePin();ctx.ok(ns.message.text:find("cannot tell",1,true),ns.message.text)
    C_Map.GetUserWaypoint=function() return {uiMapID=hidden,position={x=hidden,y=hidden}} end
    issecretvalue=function(v) return v==hidden end
    ns.Load(1);ctx.advance(.3);ns.RestorePin();ctx.ok(ns.message.text:find("cannot tell",1,true),ns.message.text)
    issecretvalue=nil;C_Map.GetUserWaypoint=old
end)
slot("forgets the pin of an earlier trip",function(ctx,me,ns)
    H.setPin(1411,.2,.2,false)
    ns.Load(10);ctx.advance(.5);ctx.eq(ns.guide.Status().state,"arrived")
    C_Map.ClearUserWaypoint();ctx.advance(.3)
    ns.Load(1);ctx.advance(.3);ns.RestorePin()
    ctx.ok(ns.message.text:find("had no pin",1,true),ns.message.text)
end)
slot("sees a pin that came back in another place or without tracking",function(ctx,me,ns)
    H.setPin(1411,.2,.2,true)
    ns.Load(1);ctx.advance(.3)
    local stop=ns.guide.Stop
    ns.guide.Stop=function() stop();H.setPin(1411,.2005,.2,true) end
    ns.RestorePin();ctx.ok(ns.message.text:find("This is a fault",1,true),ns.message.text)
    ns.guide.Stop=stop
    H.setPin(1411,.2,.2,true);ns.Load(1);ctx.advance(.3)
    ns.guide.Stop=function() stop();C_SuperTrack.SetSuperTrackedUserWaypoint(false) end
    ns.RestorePin();ctx.ok(ns.message.text:find("does not track",1,true),ns.message.text)
    ns.guide.Stop=stop
end)
lab("takes back the last trip only once",function(ctx,me,ns)
    for i,s in ipairs(ns.scenarios) do if s.id=="sharp-turn" then ns.Load(i) end end
    ctx.advance(.3);ns.TakeOver();ctx.ok(ns.second.Active())
    ns.second.Stop();ctx.advance(.3)
    ns.Load(1);ns.guide.Stop();ctx.advance(.3) -- now scenario 1 is the current one
    ns.Ask();ctx.ok(ns.second.Active());ns.TakeOver();ctx.advance(.3)
    ctx.ok(ns.guide.Active());ctx.eq(ns.guide.Status().title,"Marker (100 yd ahead)")
end)
lab("does not record again after the player stops it",function(ctx,me,ns)
    ns.Record();ctx.ok(ns.Recording());ctx.advance(.3)
    ns.ClearTrail();ctx.ok(ns.Recording(),"it goes on by itself")
    ns.Record();ctx.ok(not ns.Recording());ctx.advance(1);ctx.ok(not ns.Recording());ctx.eq(ns.db.settings.back,nil)
    ns.Record();ctx.advance(.3);ns.ClearTrail();ctx.advance(1);ctx.ok(ns.Recording());ctx.eq(ns.db.settings.back,true)
end)
lab("stays under the mouse while the player drags it",function(ctx,me,ns)
    ns.Load(1);ctx.advance(.5)
    local f=ns.panel.frame
    local bar for _,c in ipairs({f:GetChildren()}) do if c:GetScript("OnDragStart") then bar=c end end
    bar:GetScript("OnDragStart")(bar)
    f:ClearAllPoints();f:SetPoint("TOPLEFT",300,-150) -- what the mouse does
    for i=1,10 do me.n=me.n+2;ctx.advance(.3) end
    ctx.eq(math.floor(f:GetLeft()+.5),300)
    bar:GetScript("OnDragStop")(bar);me.n=me.n+5;ctx.advance(.5)
    ctx.eq(math.floor(f:GetLeft()+.5),300);ctx.ok(ns.db.panel.position)
end)
lab("reports the library that runs now",function(ctx,me,ns)
    local old=LibStub.minors["LibThatThat-1.0"]
    LibStub.minors["LibThatThat-1.0"]=99
    local text=ns.Report()
    LibStub.minors["LibThatThat-1.0"]=old
    ctx.ok(text:find("LibThatThat: minor 99",1,true))
end)
-- Both maps, and how many shapes, pictures and words the lab draws on each.
local function maps()
    local map=H.map(1411)
    Minimap:SetSize(140,140)
    return function()
        local n={0,0}
        for i,parent in ipairs({map.canvas,Minimap}) do
            for _,f in ipairs({parent:GetChildren()}) do
                if f:IsVisible() and not f:GetName() then
                    for _,t in ipairs({f:GetRegions()}) do if t:IsShown() and (t.ink or t.value or t.path) then n[i]=n[i]+1 end end
                end
            end
        end
        return n[1],n[2]
    end
end
local function words(text) return function(ns) for _,v in ipairs(ns.lib.guides.members.LTTGuideLab.notes or {}) do if v.title==text then return true end end end end
local practice=words("Practice area")
lab("leaves nothing on the maps after each way to end a test",function(ctx,me,ns,press)
    local count=maps()
    local arrow
    local function full(what)
        ctx.advance(.3)
        local a,b=count()
        ctx.ok(a>20 and b>0,("%s: %d and %d shapes"):format(what,a,b));ctx.ok(practice(ns),what)
    end
    local function empty(what)
        ctx.advance(.3)
        local a,b=count()
        ctx.eq(a,0,what.." on the world map");ctx.eq(b,0,what.." on the minimap")
        arrow=ns.lib.guides.arrow
        ctx.ok(not arrow or not arrow:IsVisible(),what.." arrow");ctx.ok(not ns.Guiding(),what)
    end
    ns.Set("provider","ltt")
    for _,key in ipairs({"danger","detour"}) do ns.db.notes[key]=true end
    empty("before the first test")
    ns.Load(1);full("scenario")
    press("Stop");empty("Stop")
    -- A kind that the player turns on waits for the next test.
    tab(ns,press,"Drawing")
    press("Danger circle");press("Danger circle");empty("Drawing")
    press("Resume");full("Resume");press("Stop")
    ns.Load(1);full("scenario again")
    ns.db.current=15;ns.runAll=true;ns.Step(1);ctx.ok(ns.message.text:find("All 15",1,true));empty("Run all complete")
    ns.Load(1);full("scenario")
    local start=ns.guide.Start
    ns.guide.Start=function() return nil,"points" end
    ns.Load(2);ns.guide.Start=start;ctx.ok(ns.problem:find("did not accept",1,true));empty("route not accepted")
    ns.Load(1);full("scenario")
    me.n=nil;ns.Load(1);ctx.ok(ns.problem:find("Go outdoors",1,true));me.n=500;empty("no position")
    ns.Load(1);full("scenario");ns.RestorePin();empty("Restore")
    -- The second addon has no notes. Take back brings the notes of the lab again.
    ns.Load(1);full("scenario");ns.TakeOver();ctx.advance(.3)
    ctx.ok(ns.second.Active());ctx.ok(not practice(ns));ctx.ok((count())>0)
    press("Stop");empty("Stop of the second addon")
    ns.Load(1);ns.TakeOver();ns.TakeOver();full("Take back")
    ns.TakeOver();ns.RestorePin();empty("Restore from the second addon")
end)
lab("clears the notes together with the arrival sign in every scenario",function(ctx,me,ns)
    local count=maps()
    ns.Set("provider","ltt")
    for i,s in ipairs(ns.scenarios) do
        me.n,me.w,me.inst=500,500,1
        ns.Load(i);ctx.advance(.3)
        -- Walk to each stop that is left.
        for _=1,20 do
            local trip=LTTGuideLabCharDB.trip
            if not trip then break end
            local at=ns.World(trip.points[trip.at])
            me.n,me.w,me.inst=at.n,at.w,at.inst
            ctx.advance(.5)
        end
        ctx.eq(ns.guide.Status().state,"arrived",s.id);ctx.ok(ns.lib.guides.arrow:IsVisible(),s.id)
        ctx.ok(#(ns.lib.guides.members.LTTGuideLab.notes or {})>0,s.id.." keeps its notes with the sign")
        ctx.advance(7)
        ctx.eq(ns.guide.Status().state,"off",s.id);ctx.ok(not ns.lib.guides.arrow:IsVisible(),s.id)
        local a,b=count()
        ctx.eq(a,0,s.id.." on the world map");ctx.eq(b,0,s.id.." on the minimap")
    end
end)
lab("ends the test when the player closes it, and offers the same stop again",function(ctx,me,ns,press)
    local count=maps()
    local f=ns.panel.frame
    ns.Set("provider","ltt")
    local function empty(what)
        ctx.advance(.3)
        local a,b=count()
        ctx.eq(a,0,what);ctx.eq(b,0,what);ctx.ok(not ns.Guiding(),what);ctx.ok(not ns.lib.guides.arrow:IsVisible(),what)
    end
    local function close() ctx.slash("/guidelab");ctx.ok(not f:IsShown()) end
    local function open() ctx.slash("/guidelab");ctx.advance(.3);ctx.ok(f:IsShown()) end
    for i,s in ipairs(ns.scenarios) do if s.id=="stop-resume" then ns.Load(i) end end
    ctx.advance(.3);me.n,me.w=565,480;ctx.advance(.4);ctx.eq(ns.guide.Status().title,"Resumed finish")
    -- A large map or Alt+Z hides the panel without an end.
    UIParent:Hide();ctx.advance(.5);ctx.ok(ns.guide.Active());UIParent:Show();ctx.advance(.3);ctx.ok(ns.guide.Active())
    f:Hide();ctx.advance(.3);ctx.ok(ns.guide.Active());f:Show();ctx.advance(.3)
    press("Small bar");ctx.ok(ns.guide.Active());ns.db.panel.small=nil;ns.panel.Refresh()
    close();empty("the command")
    ctx.eq(LTTGuideLabCharDB.trip,nil)
    open();empty("open again");press("Resume");ctx.eq(ns.guide.Status().title,"Resumed finish");ctx.ok((count())>0)
    -- The X of the title bar.
    local x
    for _,b in ipairs({f:GetChildren()}) do if type(b.glyph)=="table" and b.glyph.name=="close" then x=b end end
    ctx.ok(x,"the X");ctx.click(x);ctx.ok(not f:IsShown());empty("the X")
    open();press("Resume");ctx.eq(ns.guide.Status().title,"Resumed finish")
    -- While the second addon guides, the lab remembers its own trip.
    ns.TakeOver();close();empty("the second addon");open();press("Resume");ctx.eq(ns.guide.Status().title,"Resumed finish")
    -- The arrival sign goes too.
    for i,s in ipairs(ns.scenarios) do if s.id=="arrive-now" then ns.Load(i) end end
    ctx.advance(.3);ctx.eq(ns.guide.Status().state,"arrived");close();empty("the arrival sign");open()
    ctx.ok(named(f,"Start"),"nothing to resume")
end)
lab("ends the way back when the player closes it",function(ctx,me,ns,press)
    local count=maps()
    ns.Set("provider","ltt");ns.Record()
    for _=1,12 do me.n=me.n+10;ctx.advance(.2) end
    ctx.ok((count())>0,"the path shows while it records")
    ns.GoBack();ctx.advance(.3);ctx.eq(ns.guide.Status().back,true)
    ctx.slash("/guidelab");ctx.advance(.3)
    local a,b=count()
    ctx.eq(a,0);ctx.eq(b,0);ctx.ok(not ns.Guiding());ctx.ok(not ns.lib.guides.arrow:IsVisible())
    ctx.eq(ns.db.settings.world,nil,"no choice of the player changes")
    ctx.slash("/guidelab");ctx.advance(.3);press("Resume")
    ctx.eq(ns.guide.Status().back,true);ctx.eq(ns.guide.Status().title,"Start of your path");ctx.ok((count())>0)
end)
lab("shows notes after a reload only with the trip",function(ctx,me,ns,press)
    ns.Set("provider","ltt");ns.Load(1);ctx.advance(.3);ctx.ok(practice(ns));press("Stop")
    ctx.reload();local now=world(ctx);now.n,now.w=500,500
    local count=maps();ctx.advance(2);ns=ctx.ns
    ctx.ok(not ns.Guiding());local a,b=count();ctx.eq(a,0);ctx.eq(b,0)
    ns.Load(1);ctx.advance(.3)
    ctx.reload();now=world(ctx);now.n,now.w=500,500
    count=maps();ctx.advance(.5);ns=ctx.ns;ctx.ok(not practice(ns));ctx.eq((count()),0)
    ctx.advance(1.5);ctx.ok(ns.guide.Active());ctx.ok(practice(ns));ctx.ok((count())>20)
    -- Close the lab before the trip comes back.
    ctx.reload();now=world(ctx);now.n,now.w=500,500
    count=maps();ctx.advance(.3);ns=ctx.ns;ctx.slash("/guidelab");ctx.advance(2)
    ctx.ok(not ns.Guiding());ctx.eq((count()),0)
    ctx.slash("/guidelab");ctx.advance(.3)
    local b2=named(ns.panel.frame,"Resume");ctx.ok(b2);ctx.click(b2);ctx.advance(.3);ctx.ok(ns.guide.Active())
end)
lab("sizes the maps and the start of the addon",function(ctx,me,ns,press)
    local map=H.map(1411)
    ns.Set("provider","ltt");ns.Set("spark",false)
    for i,s in ipairs(ns.scenarios) do if s.id=="stop-resume" then ns.Load(i) end end
    ctx.advance(.3);me.n,me.w=565,480;ctx.advance(.4)
    local function size() ctx.advance(.3);local m=0;for _,d in ipairs(H.drawn(map.canvas)) do if d.round then m=math.max(m,d.size) end end return m end
    local usual=size();ctx.ok(usual>0)
    tab(ns,press,"Control")
    local function pick(now,entry) press(now);press(entry,UIParent) end
    pick("100%","150%")
    ctx.eq(ns.db.start,1.5);ctx.eq(ns.guide.Status().title,"Resumed finish","the same stop goes on")
    ctx.ok(math.abs(size()-1.5*usual)<.01);ctx.eq(ns.MapSize("worldScale"),150)
    ctx.ok(ns.Report():find("World map=150%, Minimap=150%, Addon starting size=150%",1,true),ns.Report())
    ns.Set("worldScale",1);ctx.ok(math.abs(size()-usual)<.01,"100% wins over the start of 150%")
    ctx.ok(ns.Report():find("World map=100%, Minimap=150%, Addon starting size=150%",1,true))
    ns.TakeOver();ctx.ok(ns.second.Active());ns.Set("worldScale",nil);ctx.ok(math.abs(size()-1.5*usual)<.01,"the second addon starts there too")
    ns.TakeOver();pick("150%","75%");ctx.ok(math.abs(size()-.75*usual)<.01);ctx.eq(ns.guide.Status().title,"Resumed finish")
    press("Stop");pick("75%","100%");ctx.ok(not ns.Guiding());ctx.ok(named(ns.panel.frame,"Resume"))
    press("Resume");ctx.eq(ns.guide.Status().title,"Resumed finish");ctx.ok(math.abs(size()-usual)<.01)
end)
lab("leaves the trip of another addon alone after a reload",function(ctx,me,ns,press)
    ns.Set("provider","ltt")
    for i,s in ipairs(ns.scenarios) do if s.id=="stop-resume" then ns.Load(i) end end
    ctx.advance(.3);me.n,me.w=565,480;ctx.advance(.4);ctx.eq(ns.guide.Status().title,"Resumed finish")
    ctx.reload();local now=world(ctx);now.n,now.w=565,480
    local other,log=H.guide("Other",{settings={provider="ltt"}})
    ctx.ok(other.Start({H.at(900,500,"Elsewhere")}));ctx.advance(2)
    ns=ctx.ns
    ctx.eq(table.concat(log,","),"started");ctx.ok(other.Active() and not ns.guide.Active())
    ctx.ok(ns.message.text:find("Another addon",1,true),ns.message.text);ctx.eq(ns.problem,nil)
    -- Resume is a choice of the player.
    press("Resume",ns.panel.frame);ctx.ok(ns.guide.Active());ctx.eq(ns.guide.Status().title,"Resumed finish")
    other.Release()
end)
