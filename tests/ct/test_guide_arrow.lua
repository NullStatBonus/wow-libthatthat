-- What the arrow shows, when it shows, and how the player moves it.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/arrow "..name,H.fresh(run)) end
local function arrow(lib) return lib.guides.arrow end
local function shown(lib) return arrow(lib)~=nil and arrow(lib):IsVisible() end
local function words(lib) return arrow(lib).title:GetText().." | "..arrow(lib).meta:GetText() end
-- Where the tip of the chevron points, in degrees to the left of straight up.
local function tip(lib)
    local x,y=arrow(lib).pic.shapes[3]:GetVertexOffset(1)
    return math.floor(math.deg(math.atan2(-(x-.5),y+.5))+.5)
end

test("points to the next point and tells the distance",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(700,500,"Roost"),at(700,900,"Goal",{kind="flight"})}));ctx.advance(.3)
    ctx.ok(shown(lib));ctx.eq(words(lib),"Roost | Walk · 600 yd");ctx.eq(tip(lib),0)
    ctx.eq(arrow(lib).pic.drawn,"ahead")
    -- The player turns to the right, so the goal is on the left.
    me.facing=math.rad(270);ctx.advance(2)
    ctx.eq(tip(lib),90);ctx.eq(arrow(lib).pic.drawn,"side")
    me.facing=math.rad(180);ctx.advance(2)
    ctx.eq(math.abs(tip(lib)),180);ctx.eq(arrow(lib).pic.drawn,"behind")
    ctx.eq(words(lib),"Turn around · Roost | Walk · 600 yd")
    me.n,me.facing=690,0;ctx.advance(2)
    ctx.eq(words(lib),"Goal | Flight · 400 yd");ctx.eq(tip(lib),89) -- ten yards north too
    me.n,me.w=700,880;ctx.advance(.3)
    ctx.eq(words(lib),"Goal | Arrived");ctx.eq(arrow(lib).pic.drawn,"arrived")
    ctx.advance(7);ctx.ok(not shown(lib))
end)
test("turns smoothly, and in steps when the player wants less motion",function(ctx,me,lib)
    local calm=false
    local g=H.guide("A",{settings={provider="ltt"},reducedMotion=function() return calm end})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.5)
    me.facing=math.rad(-80);ctx.advance(.1)
    ctx.ok(tip(lib)>2 and tip(lib)<78,tip(lib))
    ctx.advance(2);ctx.eq(tip(lib),80)
    calm=true;me.facing=0;ctx.advance(.2);ctx.eq(tip(lib),0)
    me.facing=math.rad(-40);ctx.advance(.2);ctx.eq(tip(lib),45)
end)
test("does no work while the player stands still",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(1)
    local calls,old=0,UnitPosition
    UnitPosition=function(...) calls=calls+1; return old(...) end
    ctx.advance(1);ctx.ok(calls>=8 and calls<=11,calls)
    calls=0;me.w=501;ctx.advance(.2);me.w=502;ctx.advance(.2);me.w=503;ctx.advance(.2)
    ctx.ok(calls>=12,calls)
end)
test("hides where the game gives no position and shows another continent without a direction",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({{map=1429,x=.5,y=.5,title="Far"}}));ctx.advance(.3)
    ctx.eq(words(lib),"Map 1429 | Other continent · no direction");ctx.eq(arrow(lib).pic.drawn,"away")
    me.n=nil;ctx.advance(.3);ctx.ok(not shown(lib))
    me.n,me.inst=900,0;ctx.advance(.3);ctx.advance(1);ctx.eq(words(lib),"Turn around · Far | Walk · 400 yd")
    -- A hidden number must never reach any math.
    issecretvalue=function(v) return v==900 end
    ctx.advance(.3);ctx.ok(not shown(lib))
    issecretvalue=nil
end)
test("stays away while another arrow shows the way",function(ctx,me,lib)
    H.tomtom()
    local g,_,saved=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(1)
    ctx.eq(g.Status().provider,"tomtom");ctx.ok(not shown(lib));ctx.eq(g.Status().arrow,false)
    saved.provider="ltt";g.Refresh();ctx.advance(.3);ctx.ok(shown(lib));ctx.eq(g.Status().arrow,true)
    saved.arrow=false;g.Refresh();ctx.advance(.3);ctx.ok(not shown(lib))
    saved.provider,saved.arrow="tomtom",nil;g.Refresh();ctx.advance(.3)
    me.n=690;ctx.advance(.3);ctx.eq(g.Status().state,"arrived");ctx.ok(not shown(lib))
end)
test("shows while the marker of the game cannot be seen",function(ctx,me,lib)
    if not H.native then return ctx.eq(SuperTrackedFrame,nil) end
    local seen=CreateFrame("Frame",nil,UIParent)
    SuperTrackedFrame=seen
    local g,_,saved=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(1)
    ctx.eq(g.Status().provider,"native");ctx.ok(not shown(lib))
    seen:SetAlpha(0);ctx.advance(.2);ctx.ok(not shown(lib),"a short blink changes nothing")
    ctx.advance(.8);ctx.ok(shown(lib))
    seen:SetAlpha(1);ctx.advance(1);ctx.ok(not shown(lib))
    seen:Hide();ctx.advance(1);ctx.ok(shown(lib));seen:Show();ctx.advance(1)
    saved.marker="both";g.Refresh();ctx.advance(.3);ctx.ok(shown(lib))
    saved.marker=nil;g.Refresh();ctx.advance(1);ctx.ok(not shown(lib))
    C_SuperTrack.SetSuperTrackedUserWaypoint(false);ctx.advance(1) -- the marker now shows something else
    ctx.ok(shown(lib))
end)
test("has a place, a size and an opacity",function(ctx,me,lib)
    local g,_,saved=H.guide("A",{settings={provider="ltt",scale=2,opacity=.4}})
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    local f=arrow(lib)
    ctx.eq(f:GetScale(),2);ctx.ok(math.abs(f.pic:GetAlpha()-.4)<.01);ctx.ok(math.abs(f.title:GetAlpha()-.75)<.01)
    ctx.ok(not f:IsMouseEnabled(),"clicks go through to the game")
    ctx.ok(f:GetLeft()>=0 and f:GetTop()*2<=UIParent:GetHeight()+1)
    saved.scale,saved.opacity=1,1;saved.position={point="CENTER",x=-5000,y=0};g.Refresh();ctx.advance(.3)
    ctx.ok(math.abs(f:GetLeft())<1,f:GetLeft().." a place outside the screen comes back")
end)
test("moves with the mouse and the keys until the player locks it",function(ctx,me,lib)
    local g,_,saved=H.guide("A",{settings={position={point="CENTER",x=10,y=20}}})
    ctx.ok(g.Lock(false));ctx.advance(.3);ctx.eq(g.Status().moving,true)
    local f=arrow(lib)
    ctx.ok(shown(lib) and f.mover:IsVisible(),"it shows a sample when there is no trip")
    ctx.ok(not f:IsMouseEnabled() and f.mover:IsMouseEnabled())
    local function key(k) f.mover:GetScript("OnKeyDown")(f.mover,k);ctx.advance(.1) end
    key("RIGHT");key("UP")
    ctx.eq(math.floor(saved.position.x+.5),12);ctx.eq(math.floor(saved.position.y+.5),22)
    key("ESCAPE")
    ctx.eq(saved.position.x,10);ctx.ok(not f.mover:IsVisible());ctx.ok(not shown(lib))
    ctx.ok(g.Lock(false));key("LEFT");key("ENTER")
    ctx.eq(math.floor(saved.position.x+.5),8);ctx.ok(not f.mover:IsVisible())
    ctx.ok(g.Lock(false))
    InCombatLockdown=function() return true end
    ctx.fire("PLAYER_REGEN_DISABLED");ctx.advance(.1)
    ctx.ok(not f.mover:IsKeyboardEnabled(),"no key is taken in combat")
    ctx.ok(g.Lock(true));ctx.eq(g.Status().moving,false);ctx.advance(.1);ctx.ok(not f.mover:IsVisible())
    InCombatLockdown=function() return false end
end)
test("shows a sample over the real trip and then the trip again",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"}})
    local b=H.guide("B")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    ctx.ok(b.Sample(true));ctx.advance(.3);ctx.eq(words(lib),"Sample stop | Walk · 420 yd")
    ctx.ok(g.Active())
    ctx.ok(b.Sample());ctx.advance(.3);ctx.eq(words(lib),"Goal | Walk · 200 yd")
end)
test("uses the words and the style of the addon",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"},strings={Walk="Gehen",yd="m",["Turn around"]="Umdrehen"},
        style={["guide.arrow.fill"]={0,0,1},text={0,1,0}}})
    ctx.ok(g.Start({at(300,500,"Ziel")}));ctx.advance(1)
    ctx.eq(words(lib),"Umdrehen · Ziel | Gehen · 200 m")
    local r,gr,b=arrow(lib).pic.shapes[3]:GetVertexColor();ctx.eq(r..gr..b,"001")
    r,gr,b=arrow(lib).title:GetTextColor();ctx.eq(r..gr..b,"010")
    local h=H.guide("B",{settings={provider="ltt"}})
    ctx.ok(h.Start({at(300,500)},{takeOver=true}));ctx.advance(.3)
    ctx.eq(arrow(lib).title:GetText(),"Turn around · B") -- a trip without titles shows the addon
    ctx.eq(math.floor(select(2,arrow(lib).pic.shapes[3]:GetVertexColor())*100+.5),82)
end)
test("the sign for another continent stays solid in every style",function(ctx,me,lib)
    for _,alpha in ipairs({0,.45,1}) do
        local g=H.guide("A",{settings={provider="ltt"},style={["guide.route.later"]={1,1,1,alpha}}})
        ctx.ok(g.Start({{map=1429,x=.5,y=.5,title="Far"}}));ctx.advance(.3)
        ctx.eq(g.Status().state,"away");ctx.eq(lib.guides.arrow.pic.drawn,"away")
        local pic,n=lib.guides.arrow.pic,0
        for _,t in ipairs({pic.dots[1],pic.shapes[3],pic.shapes[4]}) do
            n=n+1;ctx.ok(t:IsShown());ctx.eq(select(4,t:GetVertexColor()),1,alpha)
        end
        ctx.eq(n,3);g.Release();ctx.advance(.3)
    end
end)
test("a theme colors the arrow and never hides it",function(ctx,me,lib)
    local id,look="wildgrove",{iconOpacity=0,textOpacity=0}
    local themes=assert(lib.NewThemes({get=function() return id end,set=function(v) id=v;return true end,look=function() return look end}))
    local map=H.map(1411)
    local g=H.guide("A",{settings={provider="ltt",spark=false},style=themes.Style()})
    ctx.ok(g.Start({at(700,500,"Roost"),at(900,900,"Goal")}));ctx.advance(.3)
    local f=arrow(lib)
    local function solid(what)
        ctx.ok(shown(lib),what);ctx.eq(f.pic:GetAlpha(),1,what)
        for i,t in ipairs(f.pic.shapes) do if t:IsShown() then ctx.ok(select(4,t:GetVertexColor())>.9,what.." shape "..i) end end
        ctx.ok((select(4,f.title:GetTextColor()) or 1)==1,what.." title")
    end
    local function color() return ("%.2f %.2f %.2f"):format(f.pic.shapes[3]:GetVertexColor()) end
    solid("faint look")
    -- The window opacity of the player has nothing to do with the dots of a later leg.
    for _,d in ipairs(H.drawn(map.canvas)) do if d.ink=="later" then ctx.ok(select(4,d.t:GetVertexColor())>.3);break end end
    local before=color()
    look.iconOpacity,look.textOpacity=nil,nil
    ctx.ok(themes.Select("hearthforge"));ctx.advance(1)
    ctx.ok(color()~=before,"the new theme shows");solid("new theme")
    look.iconOpacity,look.textOpacity=.01,0;themes.Refresh();ctx.advance(1);solid("faint again")
    g.Release()
    -- Colors that a style makes clear, too.
    g=H.guide("A",{settings={provider="ltt"},style={icon={1,0,0,0},text={0,1,0,0}}})
    ctx.ok(g.Start({at(700,500,"Roost")}));ctx.advance(.3);solid("clear colors");ctx.eq(color(),"1.00 0.00 0.00")
end)
test("keeps the style that the addon gave at the start",function(ctx,me,lib)
    local style={["guide.arrow.fill"]={0,0,1}}
    local g=H.guide("A",{settings={provider="ltt"},style=style})
    style["guide.arrow.fill"]={1,0,0}
    ctx.ok(g.Start({at(700,500,"Roost")}));ctx.advance(.3)
    local r,gr,b=arrow(lib).pic.shapes[3]:GetVertexColor();ctx.eq(r..gr..b,"001")
end)
test("a new theme puts nothing over the arrow",function(ctx,me,lib)
    local id="wildgrove"
    local themes=assert(lib.NewThemes({get=function() return id end,set=function(v) id=v;return true end}))
    local covers,open=0,lib.NewLoading
    lib.NewLoading=function(...) covers=covers+1;return open(...) end
    local g=H.guide("A",{settings={provider="ltt"},style=themes.Style()})
    ctx.ok(g.Start({at(700,500,"Roost")}));ctx.advance(.3)
    local function color() return ("%.2f %.2f %.2f"):format(arrow(lib).pic.shapes[3]:GetVertexColor()) end
    local seen={[color()]=true}
    for _,name in ipairs({"hearthforge","tidecaller"}) do
        ctx.ok(themes.Select(name));ctx.advance(1)
        ctx.eq(covers,0);ctx.ok(not seen[color()],name);seen[color()]=true
        ctx.ok(g.Lock(name=="tidecaller")) -- the second time the player moves the arrow
    end
    lib.NewLoading=open
end)
