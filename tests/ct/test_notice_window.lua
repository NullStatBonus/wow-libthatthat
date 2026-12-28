-- The shared notice bus: the settings window, places and samples.
local ct=...
local H=require("notice_helpers")
local state,send,shared,handle,text,box,sampleFrame=H.state,H.send,H.shared,H.handle,H.text,H.box,H.sampleFrame
local function settled(name,run) ct.test("notices/"..name,H.fresh(run)) end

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
    -- The two stacks can have other lengths.
    assert(lib.notices.impl.Change(h,"look",nil,{rows=1}));assert(lib.notices.impl.Change(h,"addon","A",{detached=true,rows=5}))
    drag("TOP",0,-140)
    ctx.eq(mine.detached,nil,"it joins the shorter stack")
    assert(lib.notices.impl.Change(h,"look",nil,{rows=false}));assert(lib.notices.impl.Change(h,"addon","A",{rows=false}))
    assert(lib.notices.impl.Change(h,"addon","A",{detached=true}))
    assert(lib.notices.impl.Move(h,nil,record))
    a.SetScope("other")
    ctx.eq(lib.notices.move,nil)
    lib.notices.panel.Close()
end)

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
        state.combat=true
        send(a,"one","high")
        assert(s.SetAddon("A",{maximum="low"}))
        state.combat=false
        ctx.advance(.1)
        ctx.eq(take(),"cancelled one")
        -- A change inside that check is for the next update.
        local calls=0
        lib.notices.handles.S.changed=function() calls=calls+1 end
        a.Release()
        local b=source("B",{valid=function() assert(s.SetLook({rows=2})); return true end})
        ctx.advance(.1);calls=0
        state.combat=true;send(b,"two","low");ctx.advance(.1);state.combat=false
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
    ctx.eq(mine.own.point..mine.own.x..mine.own.y,"CENTER120-80");ctx.ok(mine.detached==nil and mine.locked and mine.migrated)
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
        state.combat=true;send(c,"c","low");ctx.advance(.1);state.combat=false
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
