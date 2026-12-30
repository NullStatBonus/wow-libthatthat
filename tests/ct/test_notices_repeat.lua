-- The shared notice bus: order, merging, combat, sound, events and drawing.
local ct=...
local H=require("notice_helpers")
local state,send,rows,titles=H.state,H.send,H.rows,H.titles
local function test(name,run) ct.test("notices/"..name,H.check(run)) end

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
