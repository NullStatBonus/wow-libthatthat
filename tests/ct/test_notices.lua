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

test("unreadable choices do not stop the bus",function(ctx,lib,source,take)
    local mine,muted={},{}
    local a=source("A",{saved={notices={scopes={default=mine,other={detached=muted,own=muted}}}}})
    lib.notices.settings={addons={A={muted=muted,maximum=muted},B=mine}}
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

test("the check after combat judges the notice as it is now",function(ctx,lib,source,take)
    local mine={maximum="low"}
    lib.notices.settings={addons={A=mine}}
    local seen,a={}
    a=source("A",{valid=function(r)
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
    local handler,errors=geterrorhandler,{}
    geterrorhandler=function() return function(e) errors[#errors+1]=e end end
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
    geterrorhandler=handler
    ctx.eq(#errors,1);ctx.ok(errors[1]:find("x$"),"the player's error display gets the error")
end)

test("the player can lower or mute a source",function(ctx,lib,source,take)
    local a=source("A")
    local mine={maximum="low"}
    lib.notices.settings={addons={A=mine}}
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
    a.SetScope("other")
    mine.muted=true
    local ok,why=send(a,"hush","high",{sound={id=1}})
    ctx.eq(ok,true);ctx.eq(why,"muted") -- not a failure, so the addon shows nothing of its own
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
    a.Cancel()
    ctx.eq(send(a,"pack","normal",{sound={file=567482}}),true) -- sound packs can use a file ID
    ctx.advance(.1)
    ctx.eq(sounds[3],"567482:Master")
    for _,bad in ipairs({{},true,0/0}) do
        local ok,why=send(a,"bad","normal",{sound={file=bad}})
        ctx.eq(ok,nil);ctx.eq(why,"sound")
    end
end)

test("samples show above windows, real notices below",function(ctx,lib,source)
    local a=source("A")
    send(a,"real","high");send(a,"sample","normal",{temporary=true})
    ctx.advance(.1)
    local rows=lib.notices.root.places.shared.rows
    ctx.eq(rows[1]:GetFrameStrata(),"HIGH");ctx.eq(rows[2]:GetFrameStrata(),"FULLSCREEN")
    a.Cancel()
    send(a,"next","normal")
    ctx.advance(.1)
    ctx.eq(rows[1].notice.title,"next");ctx.eq(rows[1]:GetFrameStrata(),"HIGH")
    a.Cancel()
    send(a,"sample","normal",{temporary=true})
    ctx.advance(.1)
    ctx.eq(rows[1]:GetFrameStrata(),"FULLSCREEN") -- the same row, used again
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
    for i=1,4 do send(a,"a"..i) end
    send(b,"b1");send(b,"b2")
    ctx.advance(.1)
    ctx.eq(take(),"shown a1, shown a2, shown a3, waited a4, shown b1, shown b2")
end)

test("a late listener hears each event once, in order",function(ctx,lib,source)
    local a=source("A")
    send(a,"a",nil,{key=1})
    ctx.advance(.1)
    local got={}
    send(a,"a",nil,{key=1}) -- recorded, not sent yet
    local late=assert(lib.ObserveNotices("late",function(_,r) got[#got+1]=r.sequence end))
    ctx.eq(#got,0,"a listener hears nothing before it has its handle")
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
    ctx.eq(#early,0)
    ctx.advance(.01)
    ctx.eq(table.concat(early," "),"1 2 3 4 5 6 7")
    late.Release();first.Release();second.Release()
end)

test("a listener that joins during many events misses none",function(ctx,lib,source)
    local a,heard,late=source("A"),{}
    local first=assert(lib.ObserveNotices("first",function()
        if not late then
            late=assert(lib.ObserveNotices("late",function(_,r) heard[#heard+1]=r.sequence end))
            send(a,"new",nil,{key="new"})
        end
    end))
    for _=1,150 do send(a,"x",nil,{key="same"}) end
    ctx.advance(.01);ctx.eq(#heard,0)
    ctx.advance(.01)
    for i=2,#heard do ctx.eq(heard[i],heard[i-1]+1) end
    ctx.ok(#heard>=150);ctx.eq(heard[#heard],lib.notices.nextEvent)
    first.Release();late.Release()
end)

test("listeners cannot break each other",function(ctx,lib,source,take)
    local handler,errors=geterrorhandler,0
    geterrorhandler=function() return function() errors=errors+1 end end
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
    geterrorhandler=handler
    ctx.eq(errors,5) -- two from the addon and three from the listener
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
    ctx.ok(places.shared.rows[1]:GetFlattensRenderLayers() and places["display:mid"].rows[1]:GetFlattensRenderLayers(),
        "another addon can show through a notice")
    ctx.ok(math.abs(places["display:mid"].rows[1].fill:GetAlpha()-.4)<.001)
    ctx.ok(math.abs(places.shared.rows[1].fill:GetAlpha()-1)<.001)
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
    saved.notices.shared.addons={A={category="combat"}}
    local a=source("A",{category="loot",saved=saved})
    ctx.eq((send(a,"One","normal",{category="loot"})),true)
    ctx.advance(.1)
    ctx.eq(shows(lib,"display:mid"),"One")
    local moved={notices={version=1,scopes={default={detached=true}}}}
    local b=source("B",{saved=moved})
    send(b,"Two","normal",{category="combat"})
    local ok,why=send(b,"Three","normal",{category="loot"})
    ctx.eq(ok,true); ctx.eq(why,"muted")
    ctx.advance(.1)
    ctx.eq(shows(lib,"own:B"),"Two")
end)

settled("the lower maximum of the addon and the category counts",function(ctx,lib,source)
    local saved=shared(1,{categories={combat={maximum="normal"},loot={maximum="high"}}})
    saved.notices.shared.addons={A={maximum="high"}}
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
    ctx.eq(lib.notices.settings.displays,nil);ctx.eq(lib.notices.settings.changed,nil)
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

local function handle(ctx,lib,run)
    local calls,saved=0,{}
    local s=assert(lib.NoticeSettings("S",{saved=saved,changed=function() calls=calls+1 end}))
    run(s,saved,function() local n=calls; calls=0; return n end)
    s.Release()
    ctx.eq(next(lib.notices.handles),nil)
    ctx.eq(lib.notices.move,nil)
end
settled("settings give reasons for bad input",function(ctx,lib,source)
    local function why(want,call,...) local ok,reason=call(...); ctx.eq(ok,nil); ctx.eq(reason,want) end
    why("id",lib.NoticeSettings,nil,{saved={}})
    why("saved",lib.NoticeSettings,"S")
    why("changed",lib.NoticeSettings,"S",{saved={},changed=1})
    source("A")
    handle(ctx,lib,function(s)
        why("registered",lib.NoticeSettings,"S",{saved={}})
        why("fields",s.SetLook)
        for field,bad in pairs({rows=21,grow="left",scale=3,opacity=2,color={1},point="MIDDLE",x="1"}) do why(field,s.SetLook,{[field]=bad}) end
        why("display",s.SetDisplay,"",{})
        why("title",s.SetDisplay,"raid",{title=""})
        why("category",s.SetCategory,nil,{})
        why("maximum",s.SetCategory,"loot",{maximum="loud"})
        why("addon",s.SetAddon,"missing",{})
        why("fields",s.SetAddon,"A")
        why("muted",s.SetAddon,"A",{muted="yes"})
        why("display",s.Move,"raid")
        issecretvalue=function(v) return v=="secret" end
        why("protected",s.SetLook,{grow="secret"})
        why("protected",s.SetLook,{color={"secret",1,1}})
        why("protected",s.SetDisplay,"secret",{})
        issecretvalue=nil
        ctx.eq(lib.notices.settings,nil) -- nothing changed, so there is no stamp
        assert(s.SetLook({rows=4,later=true}))
        s.Release()
        for _,name in ipairs({"Get","SetLook","SetDisplay","SetCategory","SetAddon","Move","Reset"}) do why("released",s[name]) end
        ctx.ok(s.Release())
    end)
end)
settled("settings reach every addon and return as they were read",function(ctx,lib,source)
    local a,b={},{notices={version=1,scopes={default={own={point="LEFT",x=5,y=0},later=1}}}}
    source("A",{saved=a,category="loot",icon="i"})
    source("B",{saved=b})
    handle(ctx,lib,function(s,saved,calls)
        local got=s.Get()
        ctx.eq(got.point..got.x..got.y..got.rows..got.scale,"TOP0-14031")
        ctx.eq(got.opacity,1);ctx.eq(#got.order,10);ctx.eq(got.readOnly,false)
        ctx.eq(got.sources.A.title..got.sources.A.defaultCategory..got.sources.B.defaultCategory,"Alootother")
        got.rows,got.color=5,{.1,.2,.3}
        assert(s.SetLook(got))
        assert(s.SetDisplay("raid",{title="Raid",rows=2}))
        assert(s.SetCategory("loot",{display="raid",maximum="low"}))
        assert(s.SetAddon("B",{detached=true,maximum="high"}))
        ctx.eq(calls(),0)
        ctx.advance(.1)
        ctx.eq(calls(),1) -- one call for all changes
        ctx.advance(.1)
        ctx.eq(calls(),0)
        for _,t in ipairs({a,b,saved}) do
            local shared=t.notices.shared
            ctx.eq(shared.rows,5);ctx.eq(shared.color[2],.2);ctx.eq(shared.displays.raid.title,"Raid")
            ctx.eq(shared.categories.loot.display,"raid");ctx.eq(shared.writer,"S");ctx.eq(shared.revision,4)
            ctx.eq(shared.addons.B.maximum,"high")
        end
        local mine=b.notices.scopes.default
        ctx.eq(mine.own.x..mine.later,"51");ctx.ok(mine.detached);ctx.eq(mine.maximum,nil)
        -- A field left out stays. False clears it. Unknown fields and the own place stay.
        lib.notices.settings.later=7
        assert(s.SetLook({rows=6}));assert(s.SetAddon("B",{muted=true}));assert(s.SetDisplay("raid",{scale=1.5}));assert(s.SetCategory("loot",{muted=false}))
        got=s.Get()
        ctx.eq(got.addons,nil);ctx.eq(got.color[2],.2);ctx.eq(got.sources.B.maximum,"high");ctx.eq(got.sources.B.detached,true)
        ctx.eq(got.displays.raid.title..got.displays.raid.rows,"Raid2");ctx.eq(got.categories.loot.maximum..got.categories.loot.display,"lowraid")
        assert(s.SetAddon("B",{detached=false,maximum=false,muted=false}));assert(s.SetLook({color=false}));assert(s.SetCategory("loot",{maximum=false}))
        ctx.ok(not mine.detached);ctx.eq(mine.own.x,5);ctx.eq(s.Get().sources.B.maximum,nil);ctx.eq(s.Get().categories.loot.maximum,nil)
        got=s.Get()
        assert(s.SetAddon("B",got.sources.B));assert(s.SetLook(got)) -- a copy from Get changes nothing
        ctx.eq(s.Get().rows,6)
        ctx.eq(a.notices.shared.color,nil);ctx.eq(a.notices.shared.later,7);ctx.eq(a.notices.shared.displays.raid.rows,2)
        got.displays.raid.title="changed by the caller"
        ctx.eq(s.Get().displays.raid.title,"Raid")
        assert(s.SetCategory("loot"));assert(s.SetDisplay("raid"))
        ctx.eq(next(a.notices.shared.displays),nil);ctx.eq(next(a.notices.shared.categories),nil)
    end)
end)
settled("reset returns to one display and keeps mutes, levels and the look",function(ctx,lib,source)
    local a=source("A",{category="loot"})
    local saved={}
    source("B",{saved=saved})
    handle(ctx,lib,function(s)
        assert(s.SetLook({rows=6}));assert(s.SetDisplay("raid",{}))
        assert(s.SetCategory("loot",{display="raid",maximum="low"}));assert(s.SetAddon("B",{detached=true,muted=true}))
        assert(s.Reset())
        local got=s.Get()
        ctx.eq(next(got.displays),nil);ctx.eq(got.categories.loot.maximum,"low");ctx.eq(got.categories.loot.display,nil)
        ctx.eq(got.rows,6);ctx.eq(got.sources.B.detached,nil);ctx.eq(got.sources.B.muted,true)
        send(a,"one")
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"one")
        -- A mute also takes away what shows now.
        assert(s.SetCategory("loot",{muted=true}))
        ctx.eq(shows(lib,"shared"),"")
    end)
end)
settled("new displays and own places start clear of the others",function(ctx,lib,source)
    source("A",{category="loot"});local b=source("B")
    handle(ctx,lib,function(s)
        assert(s.SetDisplay("one",{}));assert(s.SetDisplay("two",{}))
        local got=s.Get().displays
        ctx.ok(got.one.point and got.two.point)
        local function apart(p,q) return math.abs(p.x-q.x)>=280 or math.abs(p.y-q.y)>=184 end
        local shared={x=0,y=-140}
        ctx.ok(apart(got.one,shared) and apart(got.two,shared) and apart(got.one,got.two))
        assert(s.SetAddon("B",{detached=true}))
        send(b,"own")
        ctx.advance(.1)
        local p=lib.notices.root.places["own:B"]
        local x,y=p:GetCenter()
        local own={x=x-UIParent:GetWidth()/2,y=y+28-UIParent:GetHeight()}
        ctx.ok(apart(own,shared) and apart(own,got.one) and apart(own,got.two))
        -- With no room left, a display still opens.
        assert(s.SetLook({rows=20}));for i=1,8 do assert(s.SetDisplay("more"..i,{scale=2})) end
        ctx.ok(s.Get().displays.more8.point)
    end)
end)
settled("the player drags one sample to move a display",function(ctx,lib,source)
    local a=source("A")
    handle(ctx,lib,function(s,saved,calls)
        local function why(want,...) local ok,reason=s.Move(...); ctx.eq(ok,nil); ctx.eq(reason,want) end
        assert(s.SetDisplay("raid",{title="Raid"}))
        combat=true; why("combat"); combat=false
        local before=s.Get()
        assert(s.Move())
        why("busy","raid")
        local p
        for _,f in ipairs({UIParent:GetChildren()}) do if f.rows and f.buttons and f:IsShown() then p=f end end
        ctx.ok(p);ctx.eq(p.rows[1].title:GetText(),"Drag to move");ctx.eq(#p.rows,1)
        ctx.eq(p.rows[1].detail:GetText(),"Notices stack down from here.")
        p:ClearAllPoints();p:SetPoint("BOTTOM",UIParent,"BOTTOM",50,90)
        p:GetScript("OnDragStop")(p)
        ctx.eq(p.rows[1].detail:GetText(),"Notices stack up from here.") -- from the lower half
        ctx.ok(math.abs(p.rows[1]:GetBottom()-90)<.01)
        lib.notices.move.Finish(false)
        ctx.eq(s.Get().y,before.y);ctx.ok(not p:IsShown())
        assert(s.Move())
        p:ClearAllPoints();p:SetPoint("BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",0,90)
        p:GetScript("OnDragStop")(p)
        ctx.ok(p.buttons:GetRight()<=UIParent:GetRight()+.01)
        p:ClearAllPoints();p:SetPoint("BOTTOM",UIParent,"BOTTOM",50,90)
        ctx.advance(.1);calls()
        lib.notices.move.Finish(true)
        local got=s.Get()
        ctx.eq(got.point,"BOTTOM");ctx.ok(math.abs(got.x-50)<.01 and math.abs(got.y-90)<.01)
        ctx.eq(saved.notices.shared.point,"BOTTOM")
        ctx.advance(.1);ctx.eq(calls(),1)
        send(a,"one")
        ctx.advance(.1)
        ctx.ok(math.abs(lib.notices.root.places.shared.rows[1]:GetBottom()-90)<.01)
        assert(s.Move("raid"))
        p:ClearAllPoints();p:SetPoint("TOP",UIParent,"TOP",-20,-30)
        lib.notices.move.Finish(true)
        got=s.Get()
        ctx.ok(math.abs(got.displays.raid.x+20)<.01);ctx.eq(got.displays.raid.title,"Raid");ctx.eq(got.point,"BOTTOM")
        -- Combat, a removed display and the end of the handle cancel the move.
        assert(s.Move());lib.notices.impl.Event("PLAYER_REGEN_DISABLED")
        ctx.eq(lib.notices.move,nil)
        assert(s.Move("raid"));assert(s.SetDisplay("raid"))
        ctx.eq(lib.notices.move,nil)
        assert(s.Move());ctx.ok(p:IsShown())
    end)
    for _,f in ipairs({UIParent:GetChildren()}) do ctx.ok(not (f.rows and f.buttons and f:IsShown())) end
end)
settled("settings from a newer library are read only",function(ctx,lib,source)
    local saved={notices={version=2,shared={rows=9}}}
    local s,why=lib.NoticeSettings("S",{saved=saved})
    ctx.eq(why,"version");ctx.eq(s.Get().readOnly,true)
    for _,call in ipairs({s.SetLook,s.SetDisplay,s.SetCategory,s.SetAddon,s.Move,s.Reset}) do
        local ok,reason=call();ctx.eq(ok,nil);ctx.eq(reason,"version")
    end
    ctx.eq(saved.notices.shared.rows,9)
    s.Release()
    source("A",{saved={notices={version=2}}})
    handle(ctx,lib,function(h)
        ctx.eq(h.Get().sources.A.readOnly,true)
        local ok,reason=h.SetAddon("A",{detached=true});ctx.eq(ok,nil);ctx.eq(reason,"version")
        assert(h.SetAddon("A",{muted=true}));ctx.eq(h.Get().sources.A.muted,true) -- a mute needs none of the addon's own data
        assert(h.Reset())
    end)
end)

settled("a profile from a newer library is never overwritten",function(ctx,lib,source)
    local saved={}
    source("A",{saved=saved})
    handle(ctx,lib,function(s,mine)
        saved.notices={version=2,shared={rows=9}}
        assert(s.SetLook({rows=2}))
        ctx.eq(saved.notices.shared.rows,9)
        ctx.eq(select(2,s.SetAddon("A",{muted=true,detached=true})),"version");ctx.eq(saved.notices.scopes,nil)
        ctx.eq(s.Get().sources.A.muted,nil) -- all or nothing
        assert(s.Move())
        mine.notices={version=2}
        lib.notices.move.Finish(true)
        ctx.eq(mine.notices.shared,nil);ctx.eq(lib.notices.settings.y,nil)
        ctx.eq(select(2,s.Reset()),"version")
    end)
end)
settled("damaged settings do no harm",function(ctx,lib,source)
    source("A",{saved=shared(3,{rows=5})})
    source("B",{saved={notices={version=1,shared={changed=4}}}})
    ctx.eq(lib.notices.settings.rows,5) -- an incomplete stamp never wins
    local c=source("C",{saved={notices={version=1,scopes={default={muted=0}}}}})
    ctx.ok(send(c,"one"))
    lib.notices.settings.displays={[true]={point="TOP",x=0,y=0}}
    local hidden={}
    source("D",{saved={notices={version=1,scopes=hidden}}})
    handle(ctx,lib,function(s)
        assert(s.SetDisplay("raid",{}))
        canaccesstable=function(v) return v~=hidden end
        ctx.eq(select(2,s.SetAddon("D",{detached=true})),"protected")
        assert(s.Get())
        canaccesstable=nil
        ctx.eq(lib.notices.sources.D.saved.notices.scopes,hidden)
    end)
end)
settled("newer settings from another addon count at once",function(ctx,lib,source,take)
    local a=source("A",{category="loot"})
    handle(ctx,lib,function(s)
        assert(s.SetDisplay("loot",{rows=1}));assert(s.SetCategory("loot",{display="loot"}))
        send(a,"one");send(a,"two")
        ctx.advance(.1);take()
        assert(s.Move("loot"))
        source("B",{saved=shared(9e9,{categories={loot={muted=true}}})})
        ctx.eq(lib.notices.move,nil)
        ctx.advance(.1)
        ctx.eq(take(),"cancelled one, muted two") -- two never showed
    end)
end)
settled("fewer rows send the least important notices back to wait",function(ctx,lib,source,take)
    local a=source("A")
    handle(ctx,lib,function(s)
        assert(s.SetLook({rows=3}))
        send(a,"high","high");send(a,"one");send(a,"two")
        ctx.advance(.1);take()
        assert(s.SetLook({rows=1,scale=2}))
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"high");ctx.eq(take(),"waited two, waited one");ctx.eq(#sounds,0)
        a.Cancel("nothing")
        assert(s.SetLook({rows=3}))
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"high,one,two");ctx.eq(take(),"") -- no second shown event
    end)
end)
settled("a lower maximum counts for what shows, also in combat",function(ctx,lib,source,take)
    local a=source("A",{category="loot"})
    handle(ctx,lib,function(s)
        send(a,"one")
        ctx.advance(.1);take()
        assert(s.SetCategory("loot",{maximum="low"}))
        combat=true
        lib.notices.impl.Event("PLAYER_REGEN_DISABLED")
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"");ctx.eq(take(),"waited one")
        combat=false
    end)
end)
settled("a replaced notice returns to its own display",function(ctx,lib,source)
    local a=source("A",{category="group"})
    handle(ctx,lib,function(s)
        assert(s.SetDisplay("raid",{rows=1}));assert(s.SetCategory("group",{display="raid"}))
        send(a,"one","low",{key="k"})
        ctx.advance(.1)
        send(a,"fire","emergency",{key="f"})
        ctx.advance(.1)
        assert(s.SetCategory("group"))
        send(a,"one again","low",{key="k"})
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"");ctx.eq(shows(lib,"display:raid"),"fire")
        a.Cancel("f")
        ctx.advance(.1)
        ctx.eq(shows(lib,"display:raid"),"one again")
    end)
end)
settled("moved addons do not cover each other and follow the scale",function(ctx,lib,source)
    local a,b=source("A"),source("B")
    handle(ctx,lib,function(s)
        assert(s.SetAddon("A",{detached=true}));assert(s.SetAddon("B",{detached=true}))
        send(a,"a");send(b,"b")
        ctx.advance(.1)
        local p,q=lib.notices.root.places["own:A"],lib.notices.root.places["own:B"]
        ctx.ok(p:GetLeft()>=q:GetRight() or q:GetLeft()>=p:GetRight() or p:GetBottom()>=q:GetTop() or q:GetBottom()>=p:GetTop())
        assert(s.SetLook({scale=2}))
        ctx.advance(.1)
        ctx.eq(p:GetScale(),2)
    end)
end)
settled("the sample marks the first notice, and callbacks hear of later changes",function(ctx,lib,source)
    handle(ctx,lib,function(s,_,calls)
        assert(s.SetLook({point="TOP",x=0,y=0,rows=5,grow="up"}))
        assert(s.Move())
        local p
        for _,f in ipairs({UIParent:GetChildren()}) do if f.rows and f.buttons and f:IsShown() then p=f end end
        ctx.eq(#p.rows,1);ctx.ok(p.rows[1]:IsMouseEnabled() and p.rows[1]:GetScript("OnDragStart"))
        ctx.eq(p.rows[1].detail:GetText(),"Notices stack up from here.")
        ctx.ok(math.abs(p.rows[1]:GetTop()-p:GetTop())<.01)
        assert(s.SetLook({rows=1}));ctx.eq(p.rows[1].detail:GetText(),"Notices show here.")
        assert(s.SetLook({rows=5}))
        lib.notices.move.Finish(false)
        ctx.advance(.1);calls()
        local seen
        local a=source("A",{notify=function(event) if event=="shown" then assert(s.SetLook({rows=2})); seen=calls() end end})
        ctx.advance(.1);calls() -- the new addon itself
        send(a,"one")
        lib.notices.impl.Tick(0)
        ctx.eq(seen,0);ctx.eq(calls(),0)
        lib.notices.impl.Tick(0)
        ctx.eq(calls(),1)
    end)
end)

local function text(frame,want)
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or ""):find(want,1,true) then return frame end
    end
    for _,child in ipairs({frame:GetChildren()}) do
        local found=child:IsVisible() and text(child,want)
        if found then return found end
    end
end
local function box(frame)
    if frame:GetObjectType()=="CheckButton" then return frame end
    for _,child in ipairs({frame:GetChildren()}) do
        local found=box(child)
        if found then return found end
    end
end
settled("any addon opens the one settings window",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a,b=source("Alpha",{saved=saved}),source("Beta",{saved={notices={version=2}}})
    ctx.ok(a.OpenSettings() and b.OpenSettings())
    local panel=lib.notices.panel
    local f=panel.frame
    ctx.ok(f:IsVisible() and text(f,"Alpha") and text(f,"Beta") and text(f,"No notices yet."))
    ctx.ok(not text(f,"Put everything in one stack"))
    ctx.click(box(text(f,"Show in its own group")))
    ctx.advance(.1)
    ctx.eq(saved.notices.scopes.default.detached,true)
    ctx.ok(text(f,"Put everything in one stack"))
    ctx.click(text(f,"Put everything in one stack"))
    ctx.advance(.1)
    ctx.eq(saved.notices.scopes.default.detached,nil)
    ctx.ok(not text(f,"Put everything in one stack"))
    -- Combat blocks the move, not the window.
    ctx.click(box(text(f,"Mute")))
    ctx.eq(saved.notices.shared.addons.Alpha.muted,true)
    a.SetScope("another profile")
    send(a,"quiet")
    ctx.advance(.1)
    ctx.ok(text(f,"Alpha: quiet (muted)"))
    -- An addon that loads or ends later shows at once.
    local c=source("Gamma")
    ctx.ok(text(f,"Gamma"))
    c.Release()
    ctx.ok(not text(f,"Gamma"))
    ctx.click(text(f,"Move"))
    local first=lib.notices.move
    ctx.click(text(f,"Move"))
    ctx.ok(lib.notices.move and lib.notices.move~=first) -- a second click starts again
    ctx.eq(lib.notices.move.place,"shared")
    panel.Close()
    ctx.ok(lib.notices.move) -- the player can close the window to see the screen
    lib.notices.move.Finish(true)
    ctx.eq(saved.notices.shared.writer,"LibThatThat")
    a.Release()
    ctx.eq(select(2,a.OpenSettings()),"released")
end)
settled("the player moves one addon and drops it on the stack to join again",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{saved=saved})
    a.OpenSettings()
    local h=lib.notices.handles.LibThatThat
    local record=lib.notices.sources.A
    assert(lib.notices.impl.Change(h,"addon","A",{detached=true}))
    local mine=saved.notices.scopes.default
    local function drag(point,x,y)
        assert(lib.notices.impl.Move(h,nil,record))
        local p
        for _,f in ipairs({UIParent:GetChildren()}) do if f.rows and f.buttons and f:IsShown() then p=f end end
        ctx.ok(p.rows[1]:IsShown() and not (p.rows[2] and p.rows[2]:IsShown()))
        p:ClearAllPoints();p:SetPoint(point,UIParent,point,x,y)
        p.rows[1]:GetScript("OnDragStop")(p.rows[1])
        lib.notices.move.Finish(true)
    end
    drag("TOPLEFT",100,-400)
    ctx.eq(mine.detached,true);ctx.ok(mine.own and mine.own.y<-300)
    send(a,"one")
    ctx.advance(.1)
    ctx.ok(math.abs(lib.notices.root.places["own:A"]:GetLeft()-100)<.01)
    local x=mine.own.x
    drag("TOP",10,-150)
    ctx.eq(mine.detached,nil);ctx.eq(mine.own.x,x) -- the own place is remembered
    assert(lib.notices.impl.Change(h,"addon","A",{detached=true}))
    assert(lib.notices.impl.Move(h,nil,record))
    a.SetScope("other")
    ctx.eq(lib.notices.move,nil)
    lib.notices.panel.Close()
end)

local function sampleFrame()
    for _,f in ipairs({UIParent:GetChildren()}) do if f.rows and f.buttons and f:IsShown() then return f end end
end
settled("hidden versions and the reserved name are safe",function(ctx,lib,source)
    local saved={notices={version="hidden",shared={rows=9}}}
    issecretvalue=function(v) return v=="hidden" end
    local a=source("A",{saved=saved})
    ctx.eq(select(2,lib.NoticeSettings("LibThatThat",{saved={}})),"registered")
    handle(ctx,lib,function(s)
        assert(s.SetLook({rows=2}))
        ctx.eq(select(2,s.SetAddon("A",{detached=true})),"protected")
        ctx.eq(select(2,a.Migrate()),"protected")
        ctx.eq(saved.notices.version,"hidden");ctx.eq(saved.notices.shared.rows,9)
    end)
    issecretvalue=nil
    -- An incomplete copy is replaced, not only ignored.
    source("B",{saved=shared(3,{rows=5})})
    local broken={notices={version=1,shared={changed=4}}}
    lib.notices.settings=nil
    source("C",{saved=shared(3,{rows=5})});source("D",{saved=broken})
    ctx.eq(broken.notices.shared.rows,5)
end)
settled("a level lowered in combat waits for the check after combat",function(ctx,lib,source,take)
    local a=source("A",{valid=function() return false end})
    handle(ctx,lib,function(s)
        combat=true
        send(a,"one","high")
        assert(s.SetAddon("A",{maximum="low"}))
        combat=false
        ctx.advance(.1)
        ctx.eq(take(),"cancelled one")
        -- A change inside that check is for the next update.
        local calls=0
        lib.notices.handles.S.changed=function() calls=calls+1 end
        a.Release()
        local b=source("B",{valid=function() assert(s.SetLook({rows=2})); return true end})
        ctx.advance(.1);calls=0
        combat=true;send(b,"two","low");ctx.advance(.1);combat=false
        lib.notices.impl.Tick(0);ctx.eq(calls,0)
        lib.notices.impl.Tick(0);ctx.eq(calls,1)
    end)
end)
settled("the sample follows the size and keeps its buttons on the screen",function(ctx,lib,source)
    UIParent:SetSize(768,768)
    handle(ctx,lib,function(s)
        assert(s.SetLook({scale=2}))
        assert(s.Move())
        local p=sampleFrame()
        p:ClearAllPoints();p:SetPoint("TOPLEFT",UIParent,"TOPLEFT",0,-50)
        p:GetScript("OnDragStop")(p)
        ctx.ok(p.buttons:GetLeft()>=0 and p.buttons:GetRight()*2<=768.01)
        assert(s.SetLook({scale=1}))
        ctx.eq(p:GetScale(),1)
    end)
end)
settled("an automatic place does not follow to another profile",function(ctx,lib,source)
    local one={detached=true,own={point="TOP",x=0,y=-140}}
    local a=source("A",{saved={notices={version=1,scopes={one=one,two={detached=true}}}},scope="one"})
    send(a,"one");ctx.advance(.1)
    local p=lib.notices.root.places["own:A"]
    local x,y=p:GetCenter()
    a.SetScope("two")
    send(a,"two");ctx.advance(.1)
    local x2,y2=p:GetCenter()
    ctx.ok(math.abs(x-x2)>=280 or math.abs(y-y2)>=184)
end)
settled("placement uses exact gaps on a small screen",function(ctx,lib,source)
    UIParent:SetSize(1024,UIParent:GetHeight())
    handle(ctx,lib,function(s)
        local H=UIParent:GetHeight()
        -- The shared stack fills the bottom and leaves just enough room above it.
        local rows=math.floor((H-250+16)/128)
        assert(s.SetLook({scale=2,rows=rows,point="BOTTOM",x=0,y=0,grow="up"}))
        assert(s.SetDisplay("raid",{rows=1,grow="down"}))
        local spot=s.Get().displays.raid
        ctx.ok(-spot.y+112<=H-(rows*128-16)+.1,"the display covers the shared stack")
    end)
end)
settled("the settings window follows profiles and addons that come back",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{saved=saved})
    a.OpenSettings()
    local f=lib.notices.panel.frame
    a.SetScope("second")
    ctx.click(box(text(f,"Mute")))
    ctx.click(box(text(f,"Show in its own group")))
    ctx.eq(saved.notices.scopes.second.detached,true);ctx.eq(saved.notices.scopes.default,nil)
    ctx.eq(saved.notices.shared.addons.A.muted,true)
    ctx.click(box(text(f,"Show in its own group")))
    local function count(frame) local n=1; for _,c in ipairs({frame:GetChildren()}) do n=n+count(c) end; return n end
    source("B").Release()
    local n=count(f)
    for _=1,5 do source("B").Release() end
    ctx.eq(count(f),n) -- layouts are kept, not made again
    lib.notices.panel.Close()
    a.Release()
    local again={notices={version=1,scopes={default={detached=true}}}}
    a=source("A",{saved=again})
    a.OpenSettings()
    ctx.click(box(text(f,"Lock position")))
    ctx.eq(again.notices.scopes.default.locked,true)
    ctx.click(box(text(f,"Lock position")))
    assert(lib.notices.impl.Move(lib.notices.handles.LibThatThat,nil,lib.notices.sources.A))
    lib.notices.move.Finish(true)
    ctx.ok(again.notices.scopes.default.own)
    lib.notices.panel.Close()
end)
settled("an old place moves over once and never replaces a choice",function(ctx,lib,source)
    local saved={}
    local a=source("A",{saved=saved})
    ctx.eq(select(2,a.Migrate({point="TOP",x=1})),"y")
    ctx.eq(select(2,a.Migrate("TOP")),"place")
    ctx.eq(saved.notices,nil)
    assert(a.Migrate({point="CENTER",x=120,y=-80,locked=true}))
    local mine=saved.notices.scopes.default
    ctx.eq(mine.own.point..mine.own.x..mine.own.y,"CENTER120-80");ctx.ok(mine.detached and mine.locked and mine.migrated)
    mine.detached=nil -- the player joined the stack
    local ok,why=a.Migrate({point="CENTER",x=1,y=1})
    ctx.eq(ok,false);ctx.eq(why,"migrated");ctx.eq(mine.detached,nil);ctx.eq(mine.own.x,120)
    a.SetScope("other") -- each profile moves over on its own
    assert(a.Migrate())
    ctx.eq(saved.notices.scopes.other.detached,nil);ctx.eq(saved.notices.scopes.other.migrated,true)
    local kept={notices={version=1,scopes={default={detached=false}}}}
    assert(source("B",{saved=kept}).Migrate({point="TOP",x=0,y=0}))
    ctx.eq(kept.notices.scopes.default.detached,false)
end)
settled("joining, locking and late changes leave nothing behind",function(ctx,lib,source)
    local a,b=source("A"),source("B")
    handle(ctx,lib,function(s,_,calls)
        local function alone(id,on) assert(s.SetAddon(id,{detached=on or nil})) end
        alone("A",true);send(a,"a");ctx.advance(.1);alone("A");a.Cancel()
        alone("B",true);send(b,"b");ctx.advance(.1)
        alone("A",true);send(a,"a");ctx.advance(.1)
        local p,q=lib.notices.root.places["own:A"],lib.notices.root.places["own:B"]
        ctx.ok(math.abs(p:GetLeft()-q:GetLeft())>=280 or math.abs(p:GetTop()-q:GetTop())>=56)
        assert(lib.notices.impl.Move(lib.notices.handles.S,nil,lib.notices.sources.A))
        lib.notices.sources.A.saved.notices.scopes.default.locked=true
        lib.notices.impl.Settle()
        ctx.eq(lib.notices.move,nil)
        a.Cancel();b.Cancel()
        local c=source("C",{valid=function() assert(s.SetLook({rows=2})); return false end})
        ctx.advance(.2);calls()
        combat=true;send(c,"c","low");ctx.advance(.1);combat=false
        lib.notices.impl.Event("PLAYER_REGEN_ENABLED")
        ctx.advance(.3)
        ctx.eq(calls(),1)
    end)
end)
settled("a notice that still shows keeps its place free of others",function(ctx,lib,source)
    local a,b=source("A"),source("B")
    handle(ctx,lib,function(s)
        assert(s.SetAddon("A",{detached=true}));assert(s.SetAddon("B",{detached=true}))
        send(a,"a");ctx.advance(.1)
        assert(s.SetAddon("A",{}));ctx.advance(.1)
        local p=lib.notices.root.places["own:A"]
        local function apart() local q=lib.notices.root.places["own:B"]
            ctx.ok(math.abs(p:GetLeft()-q:GetLeft())>=280 or math.abs(p:GetTop()-q:GetTop())>=56) end
        send(b,"b");ctx.advance(.1);apart()
        a.Cancel();ctx.advance(.1)
        assert(s.SetAddon("A",{detached=true}))
        send(a,"again");ctx.advance(.1);apart()
    end)
end)
settled("a temporary notice says so in every record",function(ctx,lib,source)
    local seen={}
    local function hear(id) return assert(lib.ObserveNotices(id,function(event,r) seen[#seen+1]=id.." "..event.." "..r.title.." "..tostring(r.temporary) end)) end
    hear("early")
    local a=source("A")
    local demo=source("Demo",{temporary=true})
    ctx.eq(select(2,lib.RegisterNotices("Bad",{title="Bad",saved={},temporary="yes"})),"temporary")
    ctx.eq(select(2,a.Send({type="t",title="x",temporary=1})),"temporary")
    local function has(text) for _,line in ipairs(seen) do if line==text then return true end end return false end
    assert(a.Send({type="t",title="real",key="k"}))
    -- One key is either real or temporary.
    local ok,why=a.Send({type="t",title="fake",key="k",temporary=true})
    ctx.eq(ok,nil);ctx.eq(why,"temporary")
    assert(a.Send({type="t",title="real again",key="k",temporary=false}))
    assert(a.Send({type="t",title="sample",temporary=true}))
    -- A temporary source cannot send a real notice by mistake.
    assert(demo.Send({type="t",title="demo",key="d",temporary=false}))
    assert(demo.Send({type="t",title="demo two",key="d"}))
    ctx.advance(6)
    ctx.ok(has("early shown real again nil"));ctx.ok(has("early expired real again nil"))
    ctx.ok(has("early shown sample true"));ctx.ok(has("early expired sample true"))
    ctx.ok(has("early shown demo two true"));ctx.ok(has("early expired demo two true"))
    hear("late");ctx.advance(.1)
    ctx.ok(has("late shown sample true"));ctx.ok(has("late shown real again nil"))
end)

settled("a mute that arrives late reads as muted, unless the notice already showed",function(ctx,lib,source,take)
    local a=source("A")
    send(a,"seen",nil,{category="loot"});ctx.advance(.1)
    ctx.eq(take(),"shown seen")
    send(a,"early",nil,{category="loot"});send(a,"kept")
    source("B",{saved=shared(9e9,{categories={loot={muted=true}}})}) -- the saved mute joins before the next update
    ctx.advance(.1)
    ctx.eq(take(),"cancelled seen, muted early, shown kept")
    -- The same when the player mutes one addon, or the addon that a notice came from.
    combat=true
    handle(ctx,lib,function(s)
        send(a,"held","low");send(a,"sent","low",{origin={id="B",title="B"}});ctx.advance(.1);take()
        assert(s.SetAddon("B",{muted=true}));ctx.advance(.1)
        ctx.eq(take(),"muted sent")
        assert(s.SetAddon("A",{muted=true}));ctx.advance(.1)
        combat=false
        local heard=take()
        ctx.ok(heard:find("muted held",1,true));ctx.ok(heard:find("cancelled kept",1,true))
    end)
end)
settled("a mute found by the check after combat also reads as muted",function(ctx,lib,source,take)
    local a=source("A",{valid=function() return true end})
    combat=true
    send(a,"held","low");ctx.advance(.1);take()
    lib.notices.settings={addons={A={muted=true}}}
    combat=false
    lib.notices.impl.Wake()
    ctx.advance(.1)
    ctx.eq(take(),"muted held")
end)
settled("samples show where the real notices go, never in an own place",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={notices={version=1,scopes={default={detached=true}}}}
    local demo=source("Demo",{temporary=true,saved=saved})
    local s=assert(lib.NoticeSettings("S",{saved={}}))
    ctx.eq(s.Get().sources.Demo.temporary,true);ctx.eq(s.Get().sources.Demo.detached,nil)
    ctx.eq(select(2,s.SetAddon("Demo",{detached=true})),"temporary")
    assert(s.SetAddon("Demo",s.Get().sources.Demo))
    assert(s.SetDisplay("loot",{}));assert(s.SetCategory("loot",{display="loot"}))
    send(demo,"plain");send(demo,"coins",nil,{category="loot"})
    ctx.advance(.1)
    ctx.eq(shows(lib,"shared"),"plain");ctx.eq(shows(lib,"display:loot"),"coins");ctx.eq(shows(lib,"own:Demo"),"")
    demo.OpenSettings()
    local f=lib.notices.panel.frame
    ctx.ok(text(f,"Demo") and text(f,"Mute"))
    ctx.ok(not text(f,"Show in its own group") and not text(f,"Lock position"))
    -- A real addon keeps the choice, and the saved one counts again, also after a reset.
    assert(s.Reset())
    demo.Release()
    local real=source("Demo",{saved=saved})
    ctx.ok(text(f,"Show in its own group"));ctx.eq(s.Get().sources.Demo.detached,true)
    ctx.eq(s.Get().sources.Demo.temporary,nil)
    send(real,"real");ctx.advance(.1)
    ctx.eq(shows(lib,"own:Demo"),"real")
    lib.notices.panel.Close()
    s.Release()
end)

settled("mutes and maximums from a newer library still count",function(ctx,lib,source,take)
    local future=shared(9,{rows=9,addons={A={muted=true,later=1},B={maximum="low",muted=0},C={maximum="loud"}},categories={loot={muted=true}}})
    future.notices.version=2
    local a,b=source("A"),source("B")
    source("Later",{saved=future})
    source("Old",{saved=shared(3,{rows=5,addons={B={muted=true}}})}) -- its older choices about mutes lose
    for _,v in ipairs({a,b}) do ctx.eq(send(v,"one","high"),true) end
    ctx.eq(select(2,send(b,"two","high",{category="loot"})),"muted")
    ctx.advance(.1)
    ctx.eq(take(),"muted one, muted two, shown one")
    ctx.eq(lib.notices.shown.shared[1].urgency,"low")
    ctx.eq(lib.notices.settings.rows,5);ctx.eq(future.notices.shared.addons.A.later,1)
    handle(ctx,lib,function(s)
        assert(s.SetAddon("A",{muted=false}))
        source("Second",{saved=future})
        ctx.eq(s.Get().sources.A.muted,false);ctx.eq(s.Get().sources.B.maximum,"low") -- the new choice wins
    end)
    ctx.eq(future.notices.shared.addons.A.muted,true)
end)
settled("a notice for another addon obeys that addon's mute and maximum",function(ctx,lib,source,take)
    local a,b=source("A"),source("B")
    local origin={id="B",title="B"}
    handle(ctx,lib,function(s)
        assert(s.SetAddon("B",{maximum="low"}))
        send(a,"one","emergency",{origin=origin})
        ctx.advance(.1)
        ctx.eq(lib.notices.shown.shared[1].urgency,"low");take()
        assert(s.SetAddon("B",{muted=true}))
        ctx.eq(select(2,send(a,"two",nil,{origin=origin})),"muted")
        send(a,"three")
        ctx.advance(.1)
        ctx.eq(take(),"cancelled one, muted two, shown three")
    end)
end)
settled("a full addon makes room for a more important notice",function(ctx,lib,source,take)
    local a=source("A")
    for i=1,18 do send(a,"n"..i) end
    send(a,"low1","low");send(a,"low2","low")
    ctx.eq(select(2,send(a,"no","low")),"full")
    ctx.eq(send(a,"yes","high"),true)
    for _=1,2 do ctx.eq(send(a,"fire","emergency"),true) end
    ctx.eq(#lib.notices.waiting,20)
    ctx.advance(.01)
    ctx.eq(take():sub(1,65),"skipped low2, skipped low1, skipped n18, shown fire, shown fire, ")
    a.Cancel();ctx.advance(.1);take()
    -- An emergency gets in even when all twenty show.
    UIParent:SetSize(1920,2000)
    handle(ctx,lib,function(s)
        assert(s.SetLook({rows=20}))
        for i=1,20 do send(a,"n"..i) end
        ctx.advance(.1);ctx.eq(#lib.notices.shown.shared,20);take()
        ctx.eq(select(2,send(a,"no","high")),"full")
        ctx.eq(send(a,"fire","emergency"),true)
        ctx.advance(.1)
        ctx.eq(take(),"expired n20, shown fire")
        a.Cancel()
        for _=1,20 do send(a,"fire","emergency") end
        ctx.eq(select(2,send(a,"no","emergency")),"full")
    end)
end)
settled("a private notice shows, carries its mark and stays out of the recent list",function(ctx,lib,source)
    local last
    local a=source("A",{notify=function(_,r) last=r end})
    a.OpenSettings()
    ctx.eq(select(2,a.Send({type="t",title="A",private=1})),"private")
    send(a,"Whisper",nil,{private=true,key=1})
    ctx.advance(.1)
    ctx.eq(last.private,true);ctx.eq(shows(lib,"shared"),"Whisper")
    ctx.ok(not text(lib.notices.panel.frame,"A: Whisper"))
    ctx.eq(select(2,send(a,"Open",nil,{key=1})),"private")
    send(a,"Plain")
    ctx.advance(.1)
    ctx.eq(last.private,nil);ctx.ok(text(lib.notices.panel.frame,"A: Plain"))
    source("B",{private=true,notify=function(_,r) last=r end})
    send(lib.notices.sources.B and {Send=function(o) return lib.notices.impl.Send(lib.notices.sources.B,o) end},"All",nil,{private=false})
    ctx.advance(.1)
    ctx.eq(last.private,true)
    lib.notices.panel.Close()
end)
settled("a settings handle opens the shared window",function(ctx,lib,source)
    handle(ctx,lib,function(s,saved)
        ctx.ok(s.OpenSettings() and lib.notices.panel.frame:IsVisible())
        ctx.click(text(lib.notices.panel.frame,"Reset position"))
        ctx.eq(saved.notices.shared.point,"TOP")
        s.Release()
        ctx.eq(select(2,s.OpenSettings()),"released")
        lib.notices.panel.Close()
        lib.notices.handles.LibThatThat=nil
    end)
end)

settled("a new choice about a mute wins in every login order",function(ctx,lib,source)
    local now=time()
    local future=shared(now+50,{revision=8,addons={A={muted=true}}})
    future.notices.version=2
    local a,b={},{}
    source("Later",{saved=future});source("A",{saved=a});source("B",{saved=b})
    ctx.eq(a.notices.shared.addons.A.muted,true)
    handle(ctx,lib,function(s)
        assert(s.SetLook({rows=7})) -- these say nothing about the mute
        assert(s.SetAddon("A",{category="loot"}));assert(s.SetCategory("loot",{display="raid"}))
        ctx.eq(b.notices.shared.rules.changed,now+50)
        assert(s.SetAddon("A",{muted=false}))
    end)
    for _,first in ipairs({future,a}) do
        lib.notices.settings=nil
        for id in pairs({Later=1,A=1,B=1}) do if lib.notices.sources[id] then lib.notices.impl.Release(lib.notices.sources[id]) end end
        source("Later",{saved=first==future and future or a});source("A",{saved=first==future and a or future})
        ctx.eq(lib.notices.settings.addons.A.muted,false);ctx.eq(lib.notices.settings.rows,7)
    end
end)
settled("every copy agrees after mutes and the look come from different addons",function(ctx,lib,source)
    local future=shared(9,{categories={other={muted=true},rain={muted=false}},addons={A={muted=true}}})
    future.notices.version=2
    local a,b=shared(3,{rows=5,categories={weather={muted=true,display="gone"}}}),{}
    source("Later",{saved=future});source("A",{saved=a});source("B",{saved=b})
    for _,saved in ipairs({a,b}) do
        local s=saved.notices.shared
        ctx.eq(s.rows,5);ctx.eq(s.addons.A.muted,true);ctx.eq(s.rules.changed,9);ctx.eq(s.changed,3)
    end
    ctx.eq(future.notices.shared.rows,nil)
    local c=source("C")
    lib.notices.settings.categories.weather={muted=0} -- damaged, so it does not count
    ctx.eq(select(2,send(c,"one",nil,{category="weather"})),"muted") -- weather has no choice of its own now
    ctx.eq(select(2,send(c,"two",nil,{category="rain"})),nil)
end)
settled("one coordinate keeps the others",function(ctx,lib,source)
    source("A")
    handle(ctx,lib,function(s)
        assert(s.SetDisplay("raid",{point="BOTTOM",x=300,y=400}));assert(s.SetDisplay("raid",{x=false,y=55}))
        local d=s.Get().displays.raid
        ctx.eq(d.point..d.y,"BOTTOM55");ctx.ok(d.x)
        assert(s.SetLook({x=50}))
        local got=s.Get()
        ctx.eq(got.point..got.x..got.y,"TOP50-140")
        assert(s.SetLook({y=false}));ctx.eq(s.Get().x,50)
        assert(s.SetLook({point=false,x=false,y=false}))
        ctx.eq(s.Get().x,0)
    end)
end)
settled("settings pages hear about new addons and profiles, and get only valid values",function(ctx,lib,source)
    handle(ctx,lib,function(s,_,calls)
        local a=source("A")
        ctx.advance(.1);ctx.eq(calls(),1)
        a.SetScope("raid")
        ctx.advance(.1);ctx.eq(calls(),1)
        a.Release()
        ctx.advance(.1);ctx.eq(calls(),1)
        assert(s.SetCategory("loot",{maximum="low"}));assert(s.SetDisplay("raid",{rows=2}))
        local all=lib.notices.settings
        all.categories.loot.maximum,all.categories.rain,all.displays.raid.scale="critical",5,"big"
        all.displays[3]={}
        local got=s.Get()
        ctx.eq(got.categories.loot.maximum,nil);ctx.eq(got.categories.rain,nil)
        ctx.eq(got.displays.raid.scale,nil);ctx.eq(got.displays.raid.rows,2);ctx.eq(got.displays[3],nil)
        for id,t in pairs(got.displays) do assert(s.SetDisplay(id,t)) end
    end)
end)
settled("an addon in its own group can have its own look",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a,b=source("A",{saved=saved}),source("B")
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetLook({scale=1.2,opacity=.6,textOpacity=.7}))
    assert(h.SetAddon("A",{detached=true,scale=1.5,textOpacity=.5,rows=2,color={.1,.2,.3}}))
    for i=1,3 do send(a,"a"..i,nil,{image=1}) end
    send(b,"b",nil,{image=1})
    ctx.advance(.1)
    ctx.eq(shows(lib,"own:A"),"a1,a2")
    ctx.eq(shows(lib,"shared"),"b")
    local mine,all=lib.notices.root.places["own:A"],lib.notices.root.places.shared
    ctx.eq(mine:GetScale(),1.5);ctx.eq(all:GetScale(),1.2)
    local function near(got,want) ctx.ok(math.abs(got-want)<.01,got.." is not "..want) end
    near(mine.rows[1].fill:GetAlpha(),.6) -- the shared look fills the gaps
    near(mine.rows[1].title:GetAlpha(),.5);near(mine.rows[1].icon:GetAlpha(),.5) -- icons follow the text
    near(all.rows[1].title:GetAlpha(),.7);near(all.rows[1].icon:GetAlpha(),.7)
    assert(h.SetAddon("A",{iconOpacity=1}))
    ctx.advance(.01)
    near(mine.rows[1].icon:GetAlpha(),1);near(mine.rows[1].title:GetAlpha(),.5)
    local got=h.Get()
    ctx.eq(got.sources.A.scale,1.5);ctx.eq(got.sources.A.color[2],.2);ctx.eq(got.textOpacity,.7)
    ctx.eq(select(2,h.SetAddon("A",{scale=9})),"scale")
    -- The look belongs to one profile, and leaving the group keeps it for later.
    assert(h.SetAddon("A",{detached=false}))
    ctx.eq(saved.notices.scopes.default.own.scale,1.5)
    a.SetScope("other")
    ctx.eq(h.Get().sources.A.scale,nil)
    a.SetScope("default")
    assert(h.SetAddon("A",{scale=false}))
    ctx.eq(h.Get().sources.A.scale,nil);ctx.eq(h.Get().sources.A.rows,2)
    h.Release()
end)
settled("an old look moves over once and changes no other addon",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a,b=source("A",{saved=saved}),source("B")
    ctx.eq(select(2,a.Migrate({scale=9})),"scale")
    ctx.eq(select(2,a.Migrate({scale=1.5,x=1})),"point")
    assert(a.Migrate({scale=1.5,opacity=.3,textOpacity=.4}))
    local mine=saved.notices.scopes.default
    ctx.eq(mine.detached,true);ctx.eq(mine.own.scale,1.5);ctx.eq(mine.own.point,nil)
    send(a,"a");send(b,"b")
    ctx.advance(.1)
    ctx.eq(shows(lib,"own:A"),"a");ctx.eq(shows(lib,"shared"),"b")
    ctx.eq(lib.notices.root.places.shared:GetScale(),1)
    local ok,why=a.Migrate({scale=2})
    ctx.eq(ok,false);ctx.eq(why,"migrated");ctx.eq(mine.own.scale,1.5)
    -- A test build already moved the place over. The look still follows, unless the player chose the shared stack.
    local chosen={notices={version=1,scopes={default={migrated=true,detached=false}}}}
    assert(source("E",{saved=chosen}).Migrate({scale=.8}))
    ctx.eq(chosen.notices.scopes.default.own.scale,.8);ctx.eq(chosen.notices.scopes.default.detached,false)
    local early={notices={version=1,scopes={default={migrated=true}}}}
    assert(source("C",{saved=early}).Migrate({scale=.8}))
    ctx.eq(early.notices.scopes.default.own.scale,.8);ctx.eq(early.notices.scopes.default.detached,true)
    ctx.eq(select(2,source("D",{saved=early}).Migrate({scale=.8})),"migrated")
end)
settled("an addon shows the shared settings on its own page",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a,b=source("Alpha",{saved=saved}),source("Beta")
    ctx.eq(select(2,a.NewSettings()),"parent")
    ctx.eq(select(2,a.NewSettings(UIParent,1)),"reflow")
    local style,window="toast",nil
    ctx.eq(select(2,a.SettingsTab({before=1})),"before")
    local tab=assert(a.SettingsTab({visible=function() return style=="toast" end,
        before={{kind="choice",title="Style",choices={{id="toast",title="Toast"},{id="warning",title="Warning"}},
            get=function() return style end,set=function(v) style=v end}},
        after={{description="Rows of the addon"}}}))
    ctx.eq(tab.id,"notices");ctx.eq(tab.title,"Notices")
    local page=assert(lib.NewTabbedPage({id="appearance",title="Appearance",tabs={tab,
        {id="more",title="More",render=function() return 20 end}}}))
    window=assert(lib.NewSettingsWindow({title="Alpha options",app="Alpha",native=true,pages={{id="home",title="Home",render=function() return 20 end},page}}))
    window.Open("appearance")
    local f=window.frame
    for _,want in ipairs({"Style","Look and place","Show at once","Size","Stack direction","Background opacity","Text opacity","Icon opacity",
        "Background color","All compatible addons","Alpha","Rows of the addon"}) do
        ctx.ok(text(f,want),want.." is missing")
    end
    ctx.ok(not text(f,"Beta") and not text(f,"Lock position") and not text(f,"Change settings for"))
    ctx.click(box(text(f,"Show in its own group")))
    ctx.advance(.1)
    ctx.eq(saved.notices.scopes.default.detached,true)
    ctx.ok(text(f,"Lock position") and text(f,"Change settings for"))
    ctx.ok(text(f,"only the notices of this addon"))
    -- The same slider changes this addon or all of them, and the bar says which.
    local function slide(want,value)
        local row=text(f,want)
        while row and not row.sliderForTest do
            local found
            local function find(x) if x:GetObjectType()=="Slider" then found=x end for _,c in ipairs({x:GetChildren()}) do find(c) end end
            find(row)
            if found then found:SetValue(value);return end
            row=row:GetParent()
        end
    end
    slide("Size",150)
    ctx.advance(.1)
    ctx.eq(saved.notices.scopes.default.own.scale,1.5)
    ctx.eq(saved.notices.shared and saved.notices.shared.scale,nil)
    ctx.click(text(f,"All compatible addons"))
    ctx.ok(text(f,"every compatible addon") and not text(f,"Lock position"))
    slide("Size",80)
    ctx.advance(.1)
    ctx.eq(saved.notices.scopes.default.own.scale,1.5);ctx.eq(saved.notices.shared.scale,.8)
    ctx.click(text(f,"Only this addon"))
    ctx.ok(text(f,"Lock position"))
    ctx.click(text(f,"Show sample"))
    ctx.advance(.1)
    ctx.eq(shows(lib,"own:Alpha"),"Alpha")
    ctx.eq(lib.notices.shown["own:Alpha"][1].temporary,true)
    -- A change from another place shows here at once.
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetAddon("Alpha",{detached=false}))
    ctx.advance(.1)
    ctx.ok(not text(f,"Lock position"))
    ctx.click(text(f,"All addons and recent notices"))
    ctx.ok(lib.notices.panel.frame:IsVisible() and text(lib.notices.panel.frame,"Beta"))
    lib.notices.panel.Close()
    -- The addon hides the shared settings when they do not apply.
    style="warning"
    window.Refresh()
    ctx.ok(not text(f,"Look and place") and text(f,"Style") and text(f,"Rows of the addon"))
    style="toast"
    window.Refresh()
    ctx.ok(text(f,"Look and place"))
    a.Release()
    ctx.eq(select(2,a.NewSettings(UIParent)),"released")
    ctx.eq(select(2,a.SettingsTab()),"released")
    window.Refresh() -- the page stays open without an error
    window.Close()
    h.Release()
end)
settled("the commands of an addon read and change the look that shows now",function(ctx,lib,source)
    local saved={}
    local a=source("A",{saved=saved})
    ctx.eq(a.Look().scale,1);ctx.eq(a.Look().rows,3);ctx.eq(a.Look(false).rows,3)
    ctx.eq(select(2,a.SetLook()),"fields");ctx.eq(select(2,a.SetLook({scale=9})),"scale")
    assert(a.SetLook({scale=1.2}))
    ctx.eq(saved.notices.shared.scale,1.2)
    assert(a.Migrate({opacity=.4}))
    assert(a.SetLook({scale=.8}))
    ctx.eq(saved.notices.shared.scale,1.2);ctx.eq(saved.notices.scopes.default.own.scale,.8)
    ctx.eq(a.Look().scale,.8);ctx.eq(a.Look().opacity,.4);ctx.eq(a.Look(true).scale,1.2)
    a.Release()
    ctx.eq(select(2,a.Look()),"released");ctx.eq(select(2,a.SetLook({})),"released")
end)
settled("an old look also shows after an earlier move, and a lock needs no place",function(ctx,lib,source)
    local tested={}
    local a=source("A",{saved=tested})
    assert(a.Migrate(nil))
    ctx.eq(tested.notices.scopes.default.detached,nil)
    assert(a.Migrate({scale=.8}))
    ctx.eq(tested.notices.scopes.default.detached,true);ctx.eq(a.Look().scale,.8)
    local locked={}
    assert(source("B",{saved=locked}).Migrate({locked=true}))
    ctx.eq(locked.notices.scopes.default.locked,true);ctx.eq(locked.notices.scopes.default.detached,true)
    ctx.eq(select(2,source("C",{saved={}}).Migrate({})),"point")
end)
settled("a copied, reset or deleted profile takes its notice settings along",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{saved=saved})
    a.SetScope("One");assert(a.Migrate({scale=1.5,locked=true}))
    ctx.eq(a.Look().locked,true)
    a.SetScope("Two");assert(a.Migrate(nil))
    ctx.eq(a.Look().scale,1)
    ctx.eq(select(2,a.CopyScope()),"scope");ctx.eq(select(2,a.ForgetScope("")),"scope")
    assert(a.CopyScope("One"))
    ctx.eq(a.Look().scale,1.5)
    assert(a.SetLook({scale=.7}))
    ctx.eq(saved.notices.scopes.One.own.scale,1.5,"a copy, not the same table")
    assert(a.CopyScope("Two"));ctx.eq(a.Look().scale,.7)
    assert(a.ForgetScope())
    ctx.eq(a.Look().scale,1);ctx.eq(a.Look().locked,false)
    assert(a.Migrate({scale=.9}));ctx.eq(a.Look().scale,.9)
    assert(a.ForgetScope("One"));ctx.eq(saved.notices.scopes.One,nil);ctx.eq(a.Look().scale,.9)
    local revision=lib.notices.settings and lib.notices.settings.revision
    ctx.eq(select(2,a.SetLook({locked=1})),"locked")
    assert(a.SetLook({locked=true}));ctx.eq(a.Look().locked,true)
    ctx.eq(lib.notices.settings and lib.notices.settings.revision,revision,"a lock changes no other addon")
    assert(a.SetLook({locked=false}));ctx.eq(a.Look().locked,false)
    a.Release()
    ctx.eq(select(2,a.ForgetScope()),"released");ctx.eq(select(2,a.CopyScope("Two")),"released")
end)
settled("an addon with its own sample hides the one of LTT, and knows its group",function(ctx,lib,source)
    local a=source("A",{saved={}})
    local function has(view)
        local hit
        local function find(f)
            for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetText()=="Show sample" then hit=true end end
            for _,c in ipairs({f:GetChildren()}) do find(c) end
        end
        view.frame:SetPoint("TOPLEFT");view.frame:Show();view.Refresh(600);find(view.frame)
        return hit or false
    end
    ctx.eq(has(assert(a.NewSettings(UIParent))),true)
    ctx.eq(has(assert(a.NewSettings(UIParent,nil,{sample=false}))),false)
    ctx.eq(select(2,a.SettingsTab({sample=1})),"sample");ctx.eq(select(2,a.SettingsTab(1)),"options")
    -- The addon's own sample uses the same button. It stays when another style hides the shared settings.
    local style,shown,muted="toast",0,nil
    local tab=assert(a.SettingsTab({sample=function() shown=shown+1 end,visible=function() return style=="toast" end}))
    local page=assert(lib.NewSettingsWindow({title="A",app="A",native=true,pages={{id="home",title="Home",render=function() return 20 end},
        assert(lib.NewTabbedPage({id="appearance",title="Appearance",tabs={tab,{id="more",title="More",render=function() return 20 end}}}))}}))
    page.Open("appearance")
    local function button()
        local hits={}
        local function find(f)
            for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetText()=="Show sample" then hits[#hits+1]=f end end
            for _,c in ipairs({f:GetChildren()}) do find(c) end
        end
        find(page.frame)
        ctx.eq(#hits,1,"one sample button")
        return hits[1]
    end
    ctx.click(button());ctx.eq(shown,1)
    style="warning";page.Refresh();ctx.click(button());ctx.eq(shown,2)
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetAddon("A",{muted=true}))
    page.Refresh();ctx.click(button());ctx.eq(shown,3,"mute stops only shared notices")
    style="toast";page.Refresh();button():Click();ctx.eq(shown,3)
    assert(h.SetAddon("A",{muted=false}));page.Close()
    ctx.eq(a.Look().shared,true)
    assert(a.Migrate({scale=.8}));ctx.eq(a.Look().shared,false)
end)
settled("each group shows three notices until it gets its own number",function(ctx,lib,source,_,handle)
    UIParent:SetSize(1920,1080)
    local a,b=source("A",{saved={}}),source("B",{category="loot",saved={}})
    assert(a.Migrate({scale=1.1}))
    local s=assert(lib.NoticeSettings("Rows",{saved={}}))
    assert(s.SetDisplay("side",{title="Side"}));assert(s.SetCategory("loot",{display="side"}))
    local function count(place) return #(lib.notices.shown[place] or {}) end
    for i=1,6 do send(a,"a"..i);send(b,"b"..i) end
    ctx.advance(.1)
    ctx.eq(count("own:A"),3);ctx.eq(count("display:side"),3)
    -- The main number changes no other group, and each group can have its own.
    assert(s.SetLook({rows=5}));assert(a.SetLook({rows=4},false));assert(s.SetDisplay("side",{rows=2}))
    ctx.advance(.1)
    ctx.eq(count("own:A"),4);ctx.eq(a.Look(false).rows,4)
    a.Cancel();b.Cancel();ctx.advance(1)
    for i=1,6 do send(b,"c"..i) end
    ctx.advance(.1)
    ctx.eq(count("display:side"),2)
    s.Release()
end)
settled("a group can be locked and gets a free place back",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{category="loot",saved=saved})
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetDisplay("side",{title="Side",point="TOPLEFT",x=10,y=-300}));assert(h.SetCategory("loot",{display="side"}))
    ctx.eq(select(2,h.SetDisplay("side",{locked=1})),"locked")
    assert(h.SetDisplay("side",{locked=true}));ctx.eq(h.Get().displays.side.locked,true)
    ctx.eq(select(2,h.Move("side")),"locked")
    assert(h.SetDisplay("side",{locked=false}));assert(h.Move("side"));lib.notices.move.Finish(false)
    assert(h.SetDisplay("side",{point=false,x=false,y=false}));ctx.ok(h.Get().displays.side.point)
    assert(a.Migrate({point="TOPLEFT",x=10,y=-300,locked=true}))
    local own=saved.notices.scopes.default.own
    ctx.eq(own.x,10)
    ctx.eq(select(2,lib.notices.impl.ResetPosition(lib.notices.sources.A)),"locked");ctx.eq(own.x,10)
    assert(a.SetLook({locked=false}))
    assert(lib.notices.impl.ResetPosition(lib.notices.sources.A));ctx.eq(own.point,nil)
    ctx.ok(send(a,"again"))
end)
settled("an unknown setting or a reserved name changes nothing",function(ctx,lib,source)
    local saved={}
    local a=source("A",{saved=saved})
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetLook({rows=4}))
    local stamp=lib.notices.settings.revision
    assert(h.SetLook({later=1}));assert(h.SetCategory("loot",{later=1}));assert(a.SetLook({later=1},true))
    ctx.eq(lib.notices.settings.revision,stamp);ctx.eq(lib.notices.settings.categories,nil)
    local got=h.Get();ctx.eq(got.changed,nil);ctx.eq(got.revision,nil);ctx.eq(got.writer,nil)
    ctx.eq(saved.notices.version,1)
    ctx.eq(select(2,lib.RegisterNotices("LibThatThat",{title="x",saved={}})),"registered")
    ctx.eq(select(2,lib.ObserveNotices("LibThatThat",function() end)),"registered")
    h.Release();ctx.eq(select(2,h.MoveAddon("A")),"released")
end)

settled("a notice addon gives another addon its own place, lock, and sample",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{saved=saved})
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    ctx.eq(select(2,h.MoveAddon("no")),"addon");ctx.eq(select(2,h.SampleAddon()),"addon")
    ctx.eq(select(2,h.MoveAddon("A")),"shared","an addon in the shared stack has no own place")
    assert(h.SetAddon("A",{detached=true,point="TOPLEFT",x=20,y=-200}))
    local own=saved.notices.scopes.default.own
    ctx.eq(own.x,20)
    ctx.eq(select(2,h.SetAddon("A",{x=5})),"point");ctx.eq(own.x,20)
    assert(h.SetAddon("A",{locked=true}));ctx.eq(h.Get().sources.A.locked,true);ctx.eq(a.Look().locked,true)
    ctx.eq(select(2,h.MoveAddon("A")),"locked")
    ctx.eq(select(2,h.SetAddon("A",{point=false,x=false,y=false,scale=1.5})),"locked");ctx.eq(own.x,20);ctx.eq(own.scale,nil)
    assert(h.SetAddon("A",{locked=false}));ctx.eq(h.Get().sources.A.locked,nil)
    assert(h.MoveAddon("A"));lib.notices.move.Finish(false)
    assert(h.SetAddon("A",{point=false,x=false,y=false}));ctx.eq(own.point,nil)
    assert(h.SampleAddon("A"));ctx.advance(.1);ctx.eq(#(lib.notices.shown["own:A"] or {}),1)
    assert(h.SetAddon("A",{muted=true}));ctx.eq(select(2,h.SampleAddon("A")),"muted")
    ctx.eq(h.Get().opacity,1)
    h.Release();ctx.eq(select(2,h.SampleAddon("A")),"released")
end)
