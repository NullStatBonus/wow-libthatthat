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
    find(ns.panel.frame);ctx.eq(#boxes,2)
    for i,v in ipairs({"150","60"}) do boxes[i]:SetFocus();boxes[i]:SetText(v);boxes[i]:GetScript("OnTextChanged")(boxes[i],true);boxes[i]:GetScript("OnEnterPressed")(boxes[i]);ctx.advance(.3) end
    ctx.eq(set.scale,1.5);ctx.eq(set.opacity,.6)
    -- Only the look goes back. What shows and who shows the way stay.
    set.provider,set.marker,set.world,set.position="ltt","both",false,{point="CENTER",x=1,y=2}
    press("Default look");ctx.eq(set.scale,nil);ctx.eq(set.opacity,nil)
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
