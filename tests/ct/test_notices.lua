-- The shared notice bus: order, merging, combat, sound, events and handles.
local ct=...
local combat,sounds
local function setup()
    local lib=LibStub("LibThatThat-1.0")
    combat,sounds=false,{}
    InCombatLockdown=function() return combat end
    PlaySound=function(id,channel) sounds[#sounds+1]=id..":"..channel end
    PlaySoundFile=function(file,channel) sounds[#sounds+1]=file..":"..channel end
    local log={}
    local open={}
    local function source(id,options)
        options=options or {}
        options.title,options.saved=options.title or id,options.saved or {}
        local v=assert(lib.RegisterNotices(id,options))
        open[#open+1]=v
        return v
    end
    local listener=assert(lib.ObserveNotices("test",function(event,r) log[#log+1]=event.." "..r.title end))
    open[#open+1]=listener
    local function take()
        local text=table.concat(log,", ")
        for i=#log,1,-1 do log[i]=nil end
        return text
    end
    return lib,source,take,function() for _,v in ipairs(open) do v.Release() end end
end
local function send(source,title,urgency,more)
    local o=more or {}
    o.type,o.title,o.urgency="test",title,urgency
    return source.Send(o)
end
local function test(name,run)
    ct.test("notices/"..name,function(ctx)
        local lib,source,take,done=setup()
        run(ctx,lib,source,take)
        done()
        ctx.advance(.1)
        for _,list in pairs(lib.notices.shown) do ctx.eq(#list,0) end
        ctx.eq(#lib.notices.waiting,0)
        ctx.eq(next(lib.notices.sources),nil)
        ctx.eq(lib.notices.frame:GetScript("OnUpdate"),nil)
    end)
end

test("bad input returns a reason",function(ctx,lib,source,take)
    local function why(want,call,...) local ok,reason=call(...); ctx.eq(ok,nil); ctx.eq(reason,want) end
    local good={title="A",saved={}}
    why("id",lib.RegisterNotices,nil,good)
    why("title",lib.RegisterNotices,"A")
    why("saved",lib.RegisterNotices,"A",{title="A"})
    why("valid",lib.RegisterNotices,"A",{title="A",saved={},valid=true})
    why("id",lib.ObserveNotices,"",function() end)
    why("callback",lib.ObserveNotices,"A")
    why("registered",lib.ObserveNotices,"test",function() end)
    local a=source("A",{later=true})
    why("registered",lib.RegisterNotices,"A",good)
    why("type",a.Send)
    why("type",a.Send,{title="A"})
    why("title",a.Send,{type="t"})
    for field,bad in pairs({key={},detail=1,image={},urgency="loud",duration=0,sound={}}) do
        why(field,a.Send,{type="t",title="A",[field]=bad})
    end
    why("scope",a.SetScope,1)
    issecretvalue=function(v) return v=="secret" end
    why("protected",a.Send,{type="t",title="secret"})
    why("protected",a.Send,{type="t",title="A",sound={file="secret"}})
    for _,call in ipairs({a.Cancel,a.SetScope,a.SetEnabled}) do why("protected",call,"secret") end
    local hidden={}
    canaccesstable=function(v) return v~=hidden end
    why("protected",a.Send,hidden)
    why("protected",a.Send,{type="t",title="A",sound=hidden})
    issecretvalue,canaccesstable=nil,nil
    why("sound",a.Send,{type="t",title="A",sound={id="bad",file="a.ogg"}})
    assert(a.Send({type="t",title="A",later=true}))
end)

test("order is level, then fair between sources",function(ctx,_,source,take)
    local a,b=source("A"),source("B")
    send(a,"A1");send(a,"A2");send(b,"B1");send(b,"low","low")
    ctx.eq(take(),"") -- nothing happens before the next update
    ctx.advance(.1)
    ctx.eq(take(),"shown A1, shown B1, shown A2, waited low")
    send(a,"high","high")
    ctx.advance(.1)
    ctx.eq(take(),"waited high")
    ctx.advance(3.3)
    ctx.eq(take(),"expired A1, expired B1, expired A2, shown high, shown low")
end)

test("very low shows only in an empty place",function(ctx,_,source,take)
    local a=source("A")
    send(a,"quiet","very_low")
    ctx.advance(.1)
    ctx.eq(take(),"shown quiet")
    send(a,"second","very_low")
    ctx.advance(.1)
    ctx.eq(take(),"skipped second")
    send(a,"news")
    ctx.advance(.1)
    ctx.eq(take(),"expired quiet, shown news")
end)

test("an emergency replaces one notice, which returns silently",function(ctx,_,source,take)
    local a=source("A")
    send(a,"high","high",{duration=3})
    send(a,"low","low",{duration=3,sound={id=1}})
    send(a,"normal","normal",{duration=3})
    ctx.advance(1)
    ctx.eq(take(),"shown high, shown normal, shown low")
    send(a,"other","low")
    send(a,"fire","emergency",{duration=1,sound={id=9}})
    ctx.advance(.1)
    ctx.eq(take(),"shown fire, waited low, waited other")
    sounds={}
    ctx.advance(1.9)
    ctx.eq(take(),"expired fire") -- low is back, before other and without an event
    ctx.eq(#sounds,0)
    ctx.advance(.95)
    ctx.eq(take(),"expired high, expired normal, shown other")
    ctx.advance(1.8)
    ctx.eq(take(),"expired low") -- waiting used none of its time
end)

test("a burst of emergencies does not flash past",function(ctx,_,source,take)
    local a=source("A")
    for i=1,4 do send(a,"E"..i,"emergency") end
    ctx.advance(.5)
    ctx.eq(take(),"shown E1, shown E2, shown E3, waited E4")
    send(a,"E5","emergency")
    ctx.advance(.5)
    ctx.eq(take(),"shown E5, waited E1")
end)

test("emergencies that replace notices stay fair",function(ctx,_,source,take)
    local a,b=source("A"),source("B")
    for i=1,3 do send(a,"low"..i,"low") end
    ctx.advance(.1);take()
    for _,title in ipairs({"A1","A2","A3"}) do send(a,title,"emergency") end
    send(b,"B1","emergency")
    ctx.advance(.1)
    ctx.eq(take(),"shown A1, waited low1, shown B1, waited low2, shown A2, waited low3, waited A3")
end)

test("a repeat that turns very low gives up its place",function(ctx,_,source,take)
    local a=source("A")
    for i=1,3 do send(a,"n"..i,nil,{key=i}) end
    ctx.advance(.1);take()
    send(a,"n1","very_low",{key=1});send(a,"n2","very_low",{key=2})
    ctx.advance(.1)
    ctx.eq(take(),"updated n1, updated n2, expired n1, expired n2")
    send(a,"n4",nil,{key=4})
    ctx.advance(.1);take()
    send(a,"n3","very_low",{key=3});send(a,"n4","very_low",{key=4})
    ctx.fire("PLAYER_REGEN_DISABLED") -- combat does not save them
    ctx.advance(.1)
    ctx.eq(take(),"updated n3, updated n4, expired n3, expired n4")
end)

test("after combat the usual order applies",function(ctx,_,source,take)
    local a,b=source("A"),source("B")
    send(a,"h1","high",{duration=15});send(a,"h2","high",{duration=15});send(a,"a","low")
    ctx.advance(.1)
    combat=true
    send(b,"b","low")
    ctx.advance(.1);take()
    combat=false
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.1)
    ctx.eq(take(),"shown b") -- A had the last low place, so B is next
    -- A repeat right after combat does not save the place.
    b.Cancel()
    ctx.advance(.1);take()
    a.Cancel()
    send(a,"h1","high",{duration=15});send(a,"h2","high",{duration=15});send(a,"a","low",{key=1})
    ctx.advance(.1);take()
    ctx.fire("PLAYER_REGEN_DISABLED")
    send(b,"b","high")
    ctx.fire("PLAYER_REGEN_ENABLED")
    send(a,"a","low",{key=1})
    ctx.advance(.1)
    ctx.eq(take(),"updated a, waited a, shown b")
end)

test("a waiting notice that becomes an emergency gets one chance",function(ctx,_,source,take)
    local a=source("A")
    for i=1,3 do send(a,"n"..i) end
    send(a,"wait",nil,{key=1})
    ctx.advance(.1);take()
    send(a,"now","emergency",{key=1})
    ctx.advance(.1)
    ctx.eq(take(),"updated now, shown now, waited n1")
end)

test("a notice that returns does not push another out",function(ctx,_,source,take)
    local a=source("A")
    send(a,"back","low",{key=1})
    ctx.advance(.1)
    combat=true
    ctx.fire("PLAYER_REGEN_DISABLED")
    for i=1,3 do send(a,"n"..i) end
    ctx.advance(.1);take()
    send(a,"back","emergency",{key=1})
    ctx.advance(.1)
    ctx.eq(take(),"updated back")
    ctx.advance(3.3)
    ctx.eq(take(),"expired n1, expired n2, expired n3")
end)

test("unreadable choices do not stop the bus",function(ctx,_,source,take)
    local mine,muted={},{}
    local a=source("A",{saved={notices={scopes={default=mine,other={muted=muted,maximum=muted}}}}})
    canaccesstable=function(v) return v~=mine end
    issecretvalue=function(v) return v==muted end
    send(a,"a");send(source("B"),"b")
    ctx.advance(.1)
    ctx.eq(take(),"shown a, shown b")
    a.SetScope("other")
    ctx.eq(send(a,"c"),true)
    ctx.advance(.1)
    ctx.eq(take(),"cancelled a, shown c")
    issecretvalue,canaccesstable=nil,nil
end)

test("combat sets a shown low notice aside",function(ctx,_,source,take)
    local a=source("A",{valid=function(r) return r.title~="stale" end})
    send(a,"low","low",{duration=2,sound={id=1}});send(a,"stale","low")
    ctx.advance(1)
    combat=true
    ctx.advance(10)
    ctx.eq(take(),"shown low, shown stale, waited low, waited stale")
    combat=false
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.5)
    ctx.eq(take(),"cancelled stale")
    ctx.eq(#sounds,1)
    ctx.advance(1.5)
    ctx.eq(take(),"expired low")
    -- Combat can also start and end between two updates.
    combat=true
    send(a,"stale","low")
    combat=false
    ctx.advance(.1)
    ctx.eq(take(),"cancelled stale")
    send(a,"fine","low",{key=1})
    ctx.advance(.1)
    send(a,"stale","low",{key=1})
    ctx.fire("PLAYER_REGEN_DISABLED")
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.1)
    ctx.eq(take(),"shown fine, updated stale, waited stale, cancelled stale")
    -- So can a repeat, or combat while a low notice still waits for a place.
    send(a,"n1",nil,{key=1});send(a,"n2",nil,{duration=1});send(a,"n3")
    ctx.advance(.1)
    combat=true
    send(a,"stale","low",{key=1})
    combat=false
    ctx.advance(.1)
    ctx.eq(take(),"shown n1, shown n2, shown n3, updated stale, waited stale, cancelled stale")
    send(a,"n4");send(a,"stale","low")
    ctx.advance(.1)
    ctx.fire("PLAYER_REGEN_DISABLED")
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(1.8)
    ctx.eq(take(),"shown n4, waited stale, cancelled stale, expired n2")
end)

test("the check after combat judges the notice as it is now",function(ctx,_,source,take)
    local mine={maximum="low"}
    local seen,a={}
    a=source("A",{saved={notices={scopes={default=mine}}},valid=function(r)
        seen[#seen+1]=r.title..":"..r.urgency
        if r.title=="old" then send(a,"fresh","normal",{key="k"}) end
        return false
    end})
    combat=true
    send(a,"old","high",{key="k"})
    ctx.advance(.1);take()
    mine.maximum="very_low"
    combat=false
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.1)
    ctx.eq(table.concat(seen," "),"old:very_low")
    ctx.eq(take(),"updated fresh, shown fresh")
    -- Newer content for another key is not checked either.
    a.Cancel()
    ctx.advance(.1);take()
    seen={}
    local c
    c=source("C",{valid=function(r)
        seen[#seen+1]=r.title
        if r.title=="x" then send(c,"new y",nil,{key="y"}) end
        return r.title=="x"
    end})
    combat=true
    send(c,"x","low",{key="x"});send(c,"y","low",{key="y"})
    combat=false
    ctx.advance(.1)
    ctx.eq(table.concat(seen," "),"x")
    ctx.eq(take(),"updated new y, shown new y, shown x")
    -- A hidden answer counts as no.
    local answer={}
    issecretvalue=function(v) return v==answer end
    local b=source("B",{valid=function() return answer end})
    combat=true
    send(b,"b","low")
    combat=false
    ctx.advance(.1)
    issecretvalue=nil
    ctx.eq(take(),"cancelled b")
end)

test("a repeat updates in place",function(ctx,lib,source,take)
    local a,b=source("A"),source("B")
    local records={}
    local spy=assert(lib.ObserveNotices("spy",function(event,r) records[#records+1]=r end))
    send(a,"one","normal",{key="k",duration=2,sound={id=1}})
    send(b,"other","normal",{key="k"})
    ctx.advance(1)
    send(a,"two","high",{key="k",duration=15,sound={id=1}})
    local ok,why=a.Send({type="different",key="k",title="x"})
    ctx.eq(ok,nil);ctx.eq(why,"type")
    ctx.advance(.1)
    ctx.eq(take(),"shown one, shown other, updated two")
    ctx.eq(#sounds,1)
    ctx.eq(records[3].id,records[1].id);ctx.eq(records[3].count,2)
    ctx.advance(1.8)
    ctx.eq(take(),"expired two")
    send(a,"new","normal",{key="k"})
    ctx.advance(.1)
    ctx.ok(records[#records].id~=records[1].id and records[#records].count==1)
    spy.Release()
end)

test("low levels wait in combat and are checked after it",function(ctx,_,source,take)
    local true_=true
    local a=source("A",{valid=function(r) if r.title=="broken" then error("x") end; return r.title~="stale" or not true_ end})
    combat=true
    for _,title in ipairs({"stale","broken","fine"}) do send(a,title,"low") end
    send(a,"quiet","very_low");send(a,"now")
    ctx.advance(.1)
    ctx.eq(take(),"waited stale, waited broken, waited fine, waited quiet, shown now")
    ctx.advance(20)
    ctx.eq(take(),"expired now")
    combat=false
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.1)
    ctx.eq(take(),"cancelled stale, cancelled broken, shown fine, skipped quiet")
end)

test("the player can lower or mute a source",function(ctx,lib,source,take)
    local saved={notices={scopes={default={maximum="low"},silent={muted=true}}}}
    local a=source("A",{saved=saved})
    local last
    local spy=assert(lib.ObserveNotices("spy",function(_,r) last=r end))
    send(a,"loud","emergency");send(source("B"),"normal")
    ctx.advance(.1)
    ctx.eq(take(),"shown normal, shown loud")
    ctx.eq(last.urgency,"low");ctx.eq(last.requested,"emergency")
    send(a,"tiny","very_low")
    ctx.advance(.1)
    ctx.eq(last.urgency,"very_low") -- a maximum never raises
    take()
    a.SetScope("silent")
    local ok,why=send(a,"hush","high",{sound={id=1}})
    ctx.eq(ok,false);ctx.eq(why,"muted")
    ctx.advance(.1)
    ctx.eq(take(),"cancelled loud, muted hush")
    ctx.eq(#sounds,0)
    spy.Release()
end)

test("one sound per update, from the highest level",function(ctx,_,source)
    local a=source("A")
    send(a,"n","normal",{sound={id=1}});send(a,"h","high",{sound={id=2,channel="SFX"}});send(a,"h2","high",{sound={id=3}})
    ctx.advance(.1)
    ctx.eq(table.concat(sounds," "),"2:SFX")
    a.Cancel()
    send(a,"n","normal",{sound={id=1}});send(a,"h","high")
    ctx.advance(.1)
    ctx.eq(#sounds,1) -- the highest is silent, and nothing takes its place
    a.Cancel()
    send(a,"f","normal",{sound={file="a.ogg"}})
    ctx.advance(.1)
    ctx.eq(sounds[2],"a.ogg:Master")
end)

test("limits, scopes, off and release",function(ctx,lib,source,take)
    local a,b=source("A"),source("B")
    for i=1,20 do ctx.eq(send(a,"n"..i),true) end
    local ok,why=send(a,"n21")
    ctx.eq(ok,false);ctx.eq(why,"full")
    ctx.eq(send(b,"b"),true)
    ctx.advance(.1)
    a.Cancel();ctx.advance(.1);take()
    send(a,"scoped",nil,{key=1})
    ctx.advance(.1)
    a.SetScope("default")
    ctx.advance(.1)
    ctx.eq(take(),"shown scoped") -- the same scope changes nothing
    a.SetScope("raid")
    ctx.advance(.1)
    ctx.eq(take(),"cancelled scoped")
    a.SetEnabled(false)
    ok,why=send(a,"off")
    ctx.eq(ok,false);ctx.eq(why,"disabled")
    a.SetEnabled(true)
    ctx.eq(send(a,"on"),true)
    ctx.eq(a.Release(),true);ctx.eq(a.Release(),true)
    local again=source("A")
    send(again,"mine")
    for _,call in ipairs({function() return send(a,"x") end,a.Cancel,a.SetScope,a.SetEnabled}) do
        ok,why=call()
        ctx.eq(ok,nil);ctx.eq(why,"released")
    end
    ctx.eq(#lib.notices.waiting,1)
end)

test("a detached source has one place of its own",function(ctx,_,source,take)
    local a=source("A",{saved={notices={scopes={default={detached=true}}}}})
    local b=source("B")
    send(a,"a1");send(a,"a2");send(b,"b1");send(b,"b2")
    ctx.advance(.1)
    ctx.eq(take(),"shown a1, waited a2, shown b1, shown b2")
end)

test("a late listener hears each event once, in order",function(ctx,lib,source)
    local a=source("A")
    send(a,"a",nil,{key=1})
    ctx.advance(.1)
    local got={}
    send(a,"a",nil,{key=1}) -- recorded, not sent yet
    local late=assert(lib.ObserveNotices("late",function(_,r) got[#got+1]=r.sequence end))
    ctx.eq(table.concat(got," "),"1")
    ctx.advance(.1)
    ctx.advance(.1)
    ctx.eq(table.concat(got," "),"1 2")
    -- A listener that joins inside a callback does not run ahead of the others.
    local early,second={}
    local first=assert(lib.ObserveNotices("first",function(event,r)
        if event=="shown" and r.title=="b" then
            a.Cancel()
            second=assert(lib.ObserveNotices("second",function(_,x) early[#early+1]=x.sequence end))
        end
    end))
    send(a,"b");send(a,"c")
    ctx.advance(.01)
    ctx.eq(table.concat(early," "),"1 2 3 4") -- c follows b for everyone
    ctx.advance(.01)
    ctx.eq(table.concat(early," "),"1 2 3 4 5 6 7")
    late.Release();first.Release();second.Release()
end)

test("listeners cannot break each other",function(ctx,lib,source,take)
    local own={}
    local a=source("A",{notify=function(event,r) own[#own+1]=event.." "..r.title; error("own") end})
    local b=source("B")
    local bad=assert(lib.ObserveNotices("bad",function(event,r)
        r.title="changed"
        if event=="shown" then a.Cancel() end
        error("bad")
    end))
    send(a,"a");send(b,"b")
    ctx.advance(.01)
    ctx.eq(take(),"shown a, shown b")
    ctx.eq(table.concat(own,", "),"shown a") -- the cancel belongs to the next update for everyone
    ctx.advance(.01)
    ctx.eq(take(),"cancelled a")
    ctx.eq(table.concat(own,", "),"shown a, cancelled a")
    bad.Release();bad.Release()
end)

test("history is short, but live listeners miss nothing",function(ctx,lib,source)
    local a,count=source("A"),0
    local all=assert(lib.ObserveNotices("all",function() count=count+1 end))
    for _=1,120 do send(a,"x",nil,{key="same"}) end
    ctx.advance(.1)
    ctx.eq(count,120) -- 119 updates and one appearance
    ctx.eq(#lib.notices.events,100)
    all.Release()
end)

local function rows(lib,place)
    local out={}
    for _,row in ipairs(lib.notices.root.places[place or "shared"].rows) do
        if row:IsVisible() then out[#out+1]=row end
    end
    return out
end
local function titles(list)
    local out={}
    for i,row in ipairs(list) do out[i]=row.title:GetText() end
    return table.concat(out," ")
end

test("every notice has one size, inside the screen",function(ctx,lib,source)
    local a=source("A")
    local long=string.rep("Translated words ",30)
    send(a,long,"emergency",{detail=long,image="Interface/Icons/INV_Misc_Bag_08"})
    send(a,"short","low")
    send(a,"high","high",{detail="One line"})
    ctx.advance(.1)
    local list=rows(lib)
    ctx.eq(#list,3)
    for i,row in ipairs(list) do
        ctx.eq(row:GetWidth(),280);ctx.eq(row:GetHeight(),56)
        ctx.ok(not row:IsMouseEnabled())
        ctx.ok(row:GetTop()<=UIParent:GetTop() and row:GetBottom()>=UIParent:GetBottom())
        if i>1 then ctx.ok(math.abs(list[i-1]:GetBottom()-row:GetTop()-8)<.01) end
        ctx.ok(row.title:GetTop()<=row:GetTop())
        if row.detail:IsShown() then ctx.ok(row.detail:GetBottom()>=row:GetBottom()-.01) end
    end
    ctx.eq(list[1].icon:GetWidth(),32)
    ctx.ok(list[1].icon:IsShown() and not list[2].icon:IsShown() and not list[3].detail:IsShown())
    ctx.ok(list[1].edges[4]:IsShown() and not list[2].edges[4]:IsShown())
    ctx.ok(list[1].edges[1]:GetWidth()>list[3].edges[1]:GetWidth())
end)

test("the most important notice comes first and rows close up",function(ctx,lib,source)
    local a=source("A")
    send(a,"first",nil,{duration=1})
    ctx.advance(.1)
    send(a,"low","low");send(a,"high","high")
    ctx.advance(.1)
    ctx.eq(titles(rows(lib)),"high first low")
    ctx.advance(1.2)
    local fading=rows(lib)[2]
    ctx.ok(fading:GetAlpha()<1 and fading:GetAlpha()>0)
    ctx.advance(.5)
    local list=rows(lib)
    ctx.eq(titles(list),"high low")
    ctx.eq(list[2]:GetAlpha(),1)
end)

test("a detached source draws in its own place",function(ctx,lib,source)
    local own={point="BOTTOM",x=0,y=5}
    local a=source("A",{saved={notices={scopes={default={detached=true,own=own}}}}})
    send(a,"mine");send(source("B"),"shared")
    ctx.advance(.1)
    ctx.eq(titles(rows(lib)),"shared")
    local mine=rows(lib,"own:A")
    ctx.eq(titles(mine),"mine")
    ctx.ok(mine[1]:GetBottom()<UIParent:GetHeight()/2)
    a.Cancel()
    own.x="broken"
    send(a,"again")
    ctx.advance(.1)
    ctx.eq(titles(rows(lib,"own:A")),"again")
end)

-- Shared settings as a player change would save them.
local function shared(changed,more)
    local s={changed=changed,revision=1,writer="W"}
    for k,v in pairs(more or {}) do s[k]=v end
    return {notices={version=1,shared=s}}
end
local function shows(lib,place)
    local titles={}
    for _,e in ipairs(lib.notices.shown[place] or {}) do titles[#titles+1]=e.title end
    return table.concat(titles,",")
end
local function settled(name,run)
    test(name,function(ctx,lib,...)
        lib.notices.settings=nil
        lib.notices.impl.Wake()
        run(ctx,lib,...)
        lib.notices.settings=nil
    end)
end

settled("every category shares one display until the player splits them",function(ctx,lib,source)
    local a=source("A")
    send(a,"Fight","normal",{category="combat"})
    send(a,"Item","normal",{category="loot"})
    send(a,"Odd","normal",{category="weather"})
    ctx.advance(.1)
    ctx.eq(shows(lib,"shared"),"Fight,Item,Odd")
end)

settled("a split category gets its own display, look and one sound for all",function(ctx,lib,source)
    local a=source("A",{category="loot",saved=shared(1,{
        displays={mid={point="CENTER",x=0,y=50,scale=1.5,opacity=.4,color={.2,.1,0}}},
        categories={combat={display="mid"},quests={display="gone"}}})})
    send(a,"Fight","normal",{category="combat",sound={id=1}})
    send(a,"Item","normal",{sound={id=2}})
    send(a,"Quest","normal",{category="quests"})
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:mid"),"Fight")
    ctx.eq(shows(lib,"shared"),"Item,Quest","a missing display falls back")
    ctx.eq(#sounds,1)
    local places=lib.notices.root.places
    ctx.eq(places["display:mid"]:GetScale(),1.5)
    ctx.eq(places.shared:GetScale(),1)
    ctx.ok(places.shared:GetFlattensRenderLayers() and places["display:mid"]:GetFlattensRenderLayers(),
        "another addon can show through a notice")
    ctx.ok(math.abs(places["display:mid"].rows[1].fill:GetAlpha()-.4)<.001)
    ctx.ok(math.abs(places.shared.rows[1].fill:GetAlpha()-.85)<.001)
end)

settled("an unknown category follows other but keeps its name in the history",function(ctx,lib,source)
    local a=source("A",{saved=shared(1,{displays={rest={}},categories={other={display="rest"}}})})
    send(a,"Odd","normal",{category="weather"})
    send(a,"Plain")
    send(a,"Item","normal",{category="loot"})
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:rest"),"Odd,Plain")
    ctx.eq(shows(lib,"shared"),"Item")
    local e=lib.notices.events
    ctx.eq(e[#e-2].category,"weather")
    ctx.eq(e[#e-1].category,"other")
end)

settled("the player's category wins, and a moved addon keeps its place",function(ctx,lib,source)
    local saved=shared(1,{displays={mid={}},categories={combat={display="mid"},loot={muted=true}}})
    saved.notices.scopes={default={category="combat"}}
    local a=source("A",{category="loot",saved=saved})
    ctx.eq((send(a,"One","normal",{category="loot"})),true)
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:mid"),"One")
    local moved={notices={version=1,scopes={default={detached=true}}}}
    local b=source("B",{saved=moved})
    send(b,"Two","normal",{category="combat"})
    local ok,why=send(b,"Three","normal",{category="loot"})
    ctx.eq(ok,false); ctx.eq(why,"muted")
    ctx.advance(.1)
    ctx.eq(shows(lib,"own:B"),"Two")
end)

settled("the lower maximum of the addon and the category counts",function(ctx,lib,source)
    local saved=shared(1,{categories={combat={maximum="normal"},loot={maximum="high"}}})
    saved.notices.scopes={default={maximum="high"}}
    local a=source("A",{saved=saved})
    for _,c in ipairs({"combat","loot"}) do send(a,c,"emergency",{category=c}) end
    ctx.advance(.1)
    local live=lib.notices.shown.shared
    local got={}
    for _,e in ipairs(live) do got[e.title]=e.urgency end
    ctx.eq(got.combat,"normal"); ctx.eq(got.loot,"high")
end)

settled("a repeat stays in the display where it started",function(ctx,lib,source)
    local a=source("A",{saved=shared(1,{displays={mid={}},categories={combat={display="mid"}}})})
    send(a,"One","normal",{key="k",category="combat"})
    ctx.advance(.1)
    send(a,"Again","normal",{key="k",category="loot"})
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:mid"),"Again")
    ctx.eq(shows(lib,"shared"),"")
end)

settled("removing a display loses no waiting notice",function(ctx,lib,source)
    local a=source("A",{saved=shared(1,{displays={mid={}},categories={combat={display="mid"}}})})
    for i=1,5 do send(a,"N"..i,"normal",{category="combat"}) end
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:mid"),"N1,N2,N3")
    source("B",{saved=shared(2)})
    ctx.advance(.1)
    ctx.eq(shows(lib,"shared"),"N4,N5")
end)

settled("the newest player change wins in both login orders and nothing is merged",function(ctx,lib,source)
    for _,first in ipairs({"old","new"}) do
        lib.notices.settings=nil
        local old=shared(1,{displays={gone={title="Gone"}}})
        local new=shared(2,{displays={kept={title="Kept",later={5}}}})
        source(first.."1",{saved=first=="old" and old or new})
        source(first.."2",{saved=first=="old" and new or old})
        local empty={}
        source(first.."3",{saved=empty})
        for _,saved in ipairs({old,new,empty}) do
            local s=saved.notices.shared
            ctx.eq(s.changed,2)
            ctx.eq(s.displays.gone,nil)
            ctx.eq(s.displays.kept.later[1],5,"unknown fields travel along")
        end
        ctx.ok(old.notices.shared.displays~=new.notices.shared.displays,"copies share a table")
    end
end)

settled("an empty saved table never wins, first or last",function(ctx,lib,source)
    local first,last={},{}
    source("First",{saved=first})
    ctx.eq(first.notices,nil,"joining alone changed the saved table")
    local kept=shared(1,{displays={mid={title="Mid"}}})
    source("Kept",{saved=kept})
    source("Last",{saved=last})
    ctx.eq(kept.notices.shared.displays.mid.title,"Mid")
    ctx.eq(first.notices.shared.displays.mid.title,"Mid")
    ctx.eq(last.notices.shared.displays.mid.title,"Mid")
end)

settled("settings from a newer library are left alone",function(ctx,lib,source)
    local saved=shared(9,{displays={mid={}}})
    saved.notices.version=2
    local v,why=lib.RegisterNotices("Later",{title="L",saved=saved})
    ctx.ok(v); ctx.eq(why,"version")
    ctx.eq(lib.notices.settings,nil)
    source("A",{saved=shared(1)})
    ctx.eq(saved.notices.shared.changed,9)
    v.Release()
end)

settled("the original sender is recorded and the real sender stays",function(ctx,lib,source)
    local a=source("A")
    send(a,"One","normal",{origin={id="X",title="Addon X"}})
    ctx.advance(.1)
    local e=lib.notices.events[#lib.notices.events]
    ctx.eq(e.source,"A"); ctx.eq(e.origin,"X"); ctx.eq(e.originTitle,"Addon X")
    for _,bad in ipairs({1,{},{id="X"},{id="X",title=5}}) do
        local ok,why=a.Send({type="t",title="T",origin=bad})
        ctx.eq(ok,nil); ctx.eq(why,"origin")
    end
    local ok,why=a.Send({type="t",title="T",category=5})
    ctx.eq(ok,nil); ctx.eq(why,"category")
end)

settled("more urgent notices stay longer, and the fade comes on top",function(ctx,lib,source)
    local a=source("A")
    local before,step=0,math.huge
    for _,level in ipairs({"very_low","low","normal","high","emergency"}) do
        send(a,level,level)
        ctx.advance(.01)
        local left=lib.notices.shown.shared[1].left
        ctx.ok(left>before,level.." does not stay longer than the level below")
        if before>0 then
            ctx.ok(left-before<step-.001,level.." adds as much time as the level below did")
            step=left-before
        end
        before=left
        local row=lib.notices.root.places.shared.rows[1]
        ctx.advance(left-.45)
        ctx.eq(row:GetAlpha(),1,level.." fades while it is still being read")
        ctx.advance(.25)
        ctx.ok(row:GetAlpha()>.3 and row:GetAlpha()<.7)
        ctx.advance(.25)
        ctx.eq(shows(lib,"shared"),"")
    end
    send(a,"mine","low",{duration=2})
    ctx.advance(1.9)
    ctx.eq(lib.notices.root.places.shared.rows[1]:GetAlpha(),1,"the addon's own time counts the fade")
end)

settled("the player chooses how many show, as far as the screen allows",function(ctx,lib,source)
    local fits=math.min(20,math.floor((UIParent:GetHeight()+8)/64))
    ctx.ok(fits>5 and fits<20)
    local a=source("A",{saved=shared(1,{rows=1})})
    for i=1,20 do send(a,"N"..i) end
    ctx.advance(.1)
    ctx.eq(shows(lib,"shared"),"N1")
    for i,rows in ipairs({5,20,0,2.5,"3"}) do
        source("S"..i,{saved=shared(i+1,{rows=rows})})
        a.Cancel()
        for n=1,20 do send(a,"N"..n) end
        ctx.advance(.1)
        ctx.eq(#lib.notices.shown.shared,({5,fits,3,3,3})[i])
        for _,row in ipairs(lib.notices.root.places.shared.rows) do
            if row:IsVisible() then ctx.ok(row:GetTop()<=UIParent:GetTop()+.01 and row:GetBottom()>=-.01,"a notice is off the screen") end
        end
    end
end)

settled("the first notice stays where the player put it when more arrive",function(ctx,lib,source)
    for i,y in ipairs({-100,100}) do
        local point=y<0 and "TOP" or "BOTTOM"
        local a=source("A"..i,{saved=shared(i,{point=point,x=0,y=y,rows=4})})
        send(a,"one","low")
        ctx.advance(.1)
        local rows=lib.notices.root.places.shared.rows
        local place=rows[1]:GetTop()
        for n=1,3 do send(a,"more"..n,"low") end
        ctx.advance(.1)
        ctx.ok(math.abs(rows[1]:GetTop()-place)<.01)
        a.Cancel()
        ctx.advance(.1)
    end
end)

settled("the most urgent notice takes the chosen spot and the others follow up or down",function(ctx,lib,source)
    for i,case in ipairs({{"TOP",-300,"up",true},{"TOP",-300,"down"},{"TOP",-300,"auto"},{"BOTTOM",300,"up",true},
            {"BOTTOM",300,"down"},{"BOTTOM",300,nil,true},{"TOP",0,"up",true},{"BOTTOM",0,"down"}}) do
        local a=source("A"..i,{saved=shared(i,{point=case[1],x=0,y=case[2],grow=case[3]})})
        send(a,"one","low")
        ctx.advance(.1)
        local rows=lib.notices.root.places.shared.rows
        local spot=rows[1]:GetTop()
        send(a,"two");send(a,"urgent","high")
        ctx.advance(.1)
        ctx.eq(titles({rows[1],rows[2],rows[3]}),"urgent two one")
        for n=2,3 do
            ctx.ok(math.abs(rows[n]:GetTop()-rows[n-1]:GetTop()-(case[4] and 64 or -64))<.01,i.." grows the wrong way")
        end
        -- Only a stack at the edge of the screen moves away from the spot.
        ctx.ok(case[2]==0 or math.abs(rows[1]:GetTop()-spot)<.01,i.." left the chosen spot")
        for n=1,3 do ctx.ok(rows[n]:GetTop()<=UIParent:GetTop()+.01 and rows[n]:GetBottom()>=-.01,i.." left the screen") end
        a.Cancel()
        ctx.advance(.1)
    end
end)
