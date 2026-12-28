-- The shared notice bus: categories, displays and how many show.
local ct=...
local H=require("notice_helpers")
local state,send,titles,shared,shows=H.state,H.send,H.titles,H.shared,H.shows
local function settled(name,run) ct.test("notices/"..name,H.fresh(run)) end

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
    ctx.eq(#state.sounds,1)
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
