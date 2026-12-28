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
    ctx.eq(#state.sounds,1)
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
    state.combat=true
    for _,title in ipairs({"stale","broken","fine"}) do send(a,title,"low") end
    send(a,"quiet","very_low");send(a,"now")
    ctx.advance(.1)
    ctx.eq(take(),"waited stale, waited broken, waited fine, waited quiet, shown now")
    ctx.advance(20)
    ctx.eq(take(),"expired now")
    state.combat=false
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
    ctx.eq(#state.sounds,0)
    spy.Release()
end)

test("one sound per update, from the highest level",function(ctx,_,source)
    local a=source("A")
    send(a,"n","normal",{sound={id=1}});send(a,"h","high",{sound={id=2,channel="SFX"}});send(a,"h2","high",{sound={id=3}})
    ctx.advance(.1)
    ctx.eq(table.concat(state.sounds," "),"2:SFX")
    a.Cancel()
    send(a,"n","normal",{sound={id=1}});send(a,"h","high")
    ctx.advance(.1)
    ctx.eq(#state.sounds,1) -- the highest is silent, and nothing takes its place
    a.Cancel()
    send(a,"f","normal",{sound={file="a.ogg"}})
    ctx.advance(.1)
    ctx.eq(state.sounds[2],"a.ogg:Master")
    a.Cancel()
    ctx.eq(send(a,"pack","normal",{sound={file=567482}}),true) -- sound packs can use a file ID
    ctx.advance(.1)
    ctx.eq(state.sounds[3],"567482:Master")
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
