-- The shared notice bus: temporary and private notices, mutes and maximums.
local ct=...
local H=require("notice_helpers")
local state,send,shared,shows,handle,text=H.state,H.send,H.shared,H.shows,H.handle,H.text
local function settled(name,run) ct.test("notices/"..name,H.fresh(run)) end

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
    state.combat=true
    handle(ctx,lib,function(s)
        send(a,"held","low");send(a,"sent","low",{origin={id="B",title="B"}});ctx.advance(.1);take()
        assert(s.SetAddon("B",{muted=true}));ctx.advance(.1)
        ctx.eq(take(),"muted sent")
        assert(s.SetAddon("A",{muted=true}));ctx.advance(.1)
        state.combat=false
        local heard=take()
        ctx.ok(heard:find("muted held",1,true));ctx.ok(heard:find("cancelled kept",1,true))
    end)
end)
settled("a mute found by the check after combat also reads as muted",function(ctx,lib,source,take)
    local a=source("A",{valid=function() return true end})
    state.combat=true
    send(a,"held","low");ctx.advance(.1);take()
    lib.notices.settings={addons={A={muted=true}}}
    state.combat=false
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
