-- The shared notice bus: order, merging, combat, sound, events and drawing.
local ct=...
local H=require("notice_helpers")
local state,send,rows,titles=H.state,H.send,H.rows,H.titles
local function test(name,run) ct.test("notices/"..name,H.check(run)) end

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
    state.sounds={}
    ctx.advance(1.9)
    ctx.eq(take(),"expired fire") -- low is back, before other and without an event
    ctx.eq(#state.sounds,0)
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
    state.combat=true
    send(b,"b","low")
    ctx.advance(.1);take()
    state.combat=false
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
    state.combat=true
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
    state.combat=true
    ctx.advance(10)
    ctx.eq(take(),"shown low, shown stale, waited low, waited stale")
    state.combat=false
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(.5)
    ctx.eq(take(),"cancelled stale")
    ctx.eq(#state.sounds,1)
    ctx.advance(1.5)
    ctx.eq(take(),"expired low")
    -- Combat can also start and end between two updates.
    state.combat=true
    send(a,"stale","low")
    state.combat=false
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
    state.combat=true
    send(a,"stale","low",{key=1})
    state.combat=false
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
    state.combat=true
    send(a,"old","high",{key="k"})
    ctx.advance(.1);take()
    mine.maximum="very_low"
    state.combat=false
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
    state.combat=true
    send(c,"x","low",{key="x"});send(c,"y","low",{key="y"})
    state.combat=false
    ctx.advance(.1)
    ctx.eq(table.concat(seen," "),"x")
    ctx.eq(take(),"updated new y, shown new y, shown x")
    -- A hidden answer counts as no.
    local answer={}
    issecretvalue=function(v) return v==answer end
    local b=source("B",{valid=function() return answer end})
    state.combat=true
    send(b,"b","low")
    state.combat=false
    ctx.advance(.1)
    issecretvalue=nil
    ctx.eq(take(),"cancelled b")
end)
