-- The shared notice bus: what players set, and settings from other addons and versions.
local ct=...
local H=require("notice_helpers")
local state,send,shared,shows,handle=H.state,H.send,H.shared,H.shows,H.handle
local function settled(name,run) ct.test("notices/"..name,H.fresh(run)) end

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
settled("a new group starts beside the moved stack at the same height",function(ctx,lib,source)
    local b=source("B")
    handle(ctx,lib,function(s)
        -- The first notice of each group, measured from the top of the screen.
        local function first(id)
            local p=lib.notices.root.places[id]
            return UIParent:GetHeight()-p.rows[1]:GetTop()*p:GetScale(),p.rows[1]:GetLeft()*p:GetScale()
        end
        for _,spot in ipairs({{"TOP",0,-420},{"BOTTOM",-320,300},{"TOPRIGHT",0,-300},{"CENTER",0,40},{"CENTER",0,-40}}) do
            assert(s.SetLook({point=spot[1],x=spot[2],y=spot[3]}))
            assert(s.SetAddon("B",{detached=false}));send(b,"shared")
            ctx.advance(.1)
            local y,x=first("shared")
            ctx.advance(20)
            assert(s.SetAddon("B",{detached=true,point=false,x=false,y=false}));send(b,"own")
            ctx.advance(.1)
            local top,left=first("own:B")
            ctx.ok(math.abs(top-y)<1,spot[1]..": "..top.." beside "..y)
            ctx.ok(math.abs(math.abs(left-x)-296)<1,spot[1]..": "..left.." from "..x)
            ctx.advance(20)
            local id="d"..spot[1]..spot[3]
            assert(s.SetDisplay(id,{}))
            local d=s.Get().displays[id]
            ctx.ok(math.abs(-d.y-y)<1,id..": "..d.y.." beside "..y)
            assert(s.SetDisplay(id))
        end
    end)
end)
settled("the player drags one sample to move a display",function(ctx,lib,source)
    local a=source("A")
    handle(ctx,lib,function(s,saved,calls)
        local function why(want,...) local ok,reason=s.Move(...); ctx.eq(ok,nil); ctx.eq(reason,want) end
        assert(s.SetDisplay("raid",{title="Raid"}))
        state.combat=true; why("combat"); state.combat=false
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
        ctx.eq(shows(lib,"shared"),"high");ctx.eq(take(),"waited two, waited one");ctx.eq(#state.sounds,0)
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
        state.combat=true
        lib.notices.impl.Event("PLAYER_REGEN_DISABLED")
        ctx.advance(.1)
        ctx.eq(shows(lib,"shared"),"");ctx.eq(take(),"waited one")
        state.combat=false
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
