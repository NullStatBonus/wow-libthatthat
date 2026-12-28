-- The theme and look of one addon, or of all compatible addons.
local ct=...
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
local function addon(lib,id,db)
    db=db or {profile={look={}},global={}}
    local told={}
    local themes=assert(lib.NewThemes({id=id,addon=id,saved=db.global,look=function() return db.profile.look end,
        get=function() return db.profile.theme end,set=function(v) db.profile.theme=v end,
        applied=function(style) told[#told+1]=style end}))
    local win=assert(lib.NewWindow({title=id,width=400,height=300,style=themes.Style(),render=function() return 10 end}))
    win.Open()
    return themes,win,db,told
end
local function near(ctx,got,want,note) ctx.ok(math.abs(got-want)<.01,(note or "")..tostring(got).." is not "..want) end
local function clear(lib) lib.sharedTheme.settings=nil; for id in pairs(lib.sharedTheme.members) do lib.sharedTheme.members[id]=nil end end

ct.test("theme settings/bad input gives a reason, and an addon without a look has none",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    local o={get=function() end,set=print}
    local function why(key,value) o[key]=value; local ok,reason=lib.NewThemes(o); o[key]=nil; ctx.eq(ok,nil); return reason end
    ctx.eq(why("look",1),"look");ctx.eq(why("id",""),"id");ctx.eq(why("addon",1),"addon");ctx.eq(why("saved",1),"saved")
    local plain=assert(lib.NewThemes(o))
    ctx.eq(select(2,plain.SetLook({scale=1})),"look");ctx.eq(select(2,plain.Join(true)),"shared")
    ctx.eq(select(2,plain.SelectShared("frostguard")),"shared")
    ctx.eq(next(plain.Style()),nil)
    local a=addon(lib,"A")
    ctx.eq(select(2,a.SetLook()),"fields");ctx.eq(select(2,a.SetLook({scale=9})),"scale");ctx.eq(select(2,a.SelectShared("no")),"theme")
    ctx.eq(next(a.Style()),nil,"no change, no style")
end)

ct.test("theme settings/a look changes the windows of one addon at once",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local a,win,db,told=addon(lib,"A")
    local _,other=addon(lib,"B")
    ctx.advance(1)
    local x=win.frame:GetCenter()
    assert(a.SetLook({color={.2,.3,.4},opacity=.5,textOpacity=.6,scale=1.5}))
    ctx.advance(.1)
    near(ctx,win.surface.fill:GetAlpha(),.5,"fill ")
    near(ctx,win.frame:GetScale(),1.5,"size ")
    near(ctx,win.frame:GetCenter()*1.5,x,"the window keeps its center ")
    near(ctx,select(4,win.status:GetTextColor()),.6,"text ")
    ctx.eq(told[#told].look.scale,1.5);near(ctx,told[#told].surface[2],.3)
    near(ctx,other.frame:GetScale(),1);near(ctx,other.surface.fill:GetAlpha(),1)
    ctx.eq(db.profile.look.scale,1.5)
    -- A window made later looks the same.
    local late=assert(lib.NewWindow({title="Late",style=a.Style(),render=function() return 10 end}))
    late.Open()
    near(ctx,late.surface.fill:GetAlpha(),.5);near(ctx,select(4,late.status:GetTextColor()),.6)
    assert(a.SetLook({color=false,opacity=false,textOpacity=false,scale=false}))
    ctx.advance(.1)
    near(ctx,win.surface.fill:GetAlpha(),1);near(ctx,win.frame:GetScale(),1);near(ctx,select(4,win.status:GetTextColor()),1)
    ctx.eq(next(a.Style()),nil);ctx.eq(db.profile.look.shared,false)
    for name in pairs(db.profile.look) do ctx.eq(name,"shared") end
    -- A big window never leaves the screen. Its frame gets smaller, so its content still grows to the whole size.
    win.frame:SetSize(1200,800)
    for _,size in ipairs({2,2.5,.25}) do
        assert(a.SetLook({scale=size}));ctx.advance(.1)
        near(ctx,win.frame:GetScale(),size)
        ctx.ok(win.frame:GetWidth()*size<=UIParent:GetWidth() and win.frame:GetHeight()*size<=UIParent:GetHeight(),"on the screen")
    end
    near(ctx,win.frame:GetWidth(),1200);near(ctx,win.frame:GetHeight(),800)
    -- Also on the smallest usual screen.
    local W,H=UIParent:GetSize()
    UIParent:SetSize(1024,768)
    for _,size in ipairs({2,2.5}) do
        assert(a.SetLook({scale=size}));ctx.advance(.1);near(ctx,win.frame:GetScale(),size)
    end
    UIParent:SetSize(W,H);assert(a.SetLook({scale=1}));ctx.advance(.1)
    -- What the player drags to at a big size stays.
    assert(a.SetLook({scale=2}));ctx.advance(.1);win.frame:SetSize(500,300)
    assert(a.SetLook({scale=false}));ctx.advance(.1)
    near(ctx,win.frame:GetScale(),1);near(ctx,win.frame:GetWidth(),500);near(ctx,win.frame:GetHeight(),300)
    ctx.eq(select(2,a.SetLook({scale=.24})),"scale");ctx.eq(select(2,a.SetLook({scale=2.51})),"scale")
    win.Close();other.Close();late.Close()
end)

ct.test("theme settings/a change for all compatible addons reaches each one at once",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    local a,winA,dbA=addon(lib,"A")
    local b,winB,dbB=addon(lib,"B")
    dbB.profile.theme="wildgrove";b.Refresh()
    ctx.advance(1)
    -- Choosing nothing changes nothing.
    assert(a.SetLook({},true));ctx.advance(1)
    ctx.eq(a.Joined(),false);ctx.eq(b.Joined(),false);ctx.eq(b.Selected(),"wildgrove")
    assert(a.SelectShared("frostguard"));ctx.advance(1)
    ctx.eq(a.Joined(),true);ctx.eq(b.Joined(),true)
    ctx.eq(a.Selected(),"frostguard");ctx.eq(b.Selected(),"frostguard")
    near(ctx,lib.styles[winA.frame].surface[1],46/255);near(ctx,lib.styles[winB.frame].surface[1],46/255)
    -- Size, color and opacity follow the same rule.
    assert(b.SetLook({opacity=.4,scale=1.2,color={.2,.3,.4}},true));ctx.advance(1)
    for _,win in ipairs({winA,winB}) do
        near(ctx,win.surface.fill:GetAlpha(),.4);near(ctx,win.frame:GetScale(),1.2);near(ctx,lib.styles[win.frame].surface[2],.3)
    end
    -- Each addon kept its own theme. It comes back and stays while the others change.
    ctx.eq(dbB.profile.theme,"wildgrove");ctx.eq(dbB.profile.look.opacity,nil)
    assert(b.Join(false));ctx.advance(1)
    ctx.eq(b.Selected(),"wildgrove");near(ctx,winB.surface.fill:GetAlpha(),1);near(ctx,winB.frame:GetScale(),1)
    assert(a.SelectShared("hearthforge"));assert(a.SetLook({opacity=.6}));ctx.advance(1)
    ctx.eq(a.Selected(),"hearthforge");ctx.eq(b.Selected(),"wildgrove");near(ctx,winB.surface.fill:GetAlpha(),1)
    -- A new addon, profile or character follows the shared theme. An older theme or look that the player set stays.
    local c,winC,dbC=addon(lib,"C")
    ctx.advance(1)
    ctx.eq(c.Selected(),"hearthforge");near(ctx,winC.surface.fill:GetAlpha(),.6)
    dbC.profile={look={},theme="tidecaller"};c.Refresh();ctx.advance(1);ctx.eq(c.Selected(),"tidecaller")
    dbC.profile={look={scale=1.1}};c.Refresh();ctx.advance(1);ctx.eq(c.Selected(),"classic")
    dbC.profile={look={}};c.Refresh()
    assert(a.SetLook({opacity=.7}));ctx.advance(1)
    ctx.eq(c.Selected(),"hearthforge");near(ctx,winC.surface.fill:GetAlpha(),.7);ctx.eq(b.Selected(),"wildgrove")
    -- Clearing the last own value is still a choice for the own look.
    dbC.profile={look={opacity=.8}};c.Refresh();assert(c.SetLook({opacity=false},false));ctx.advance(1)
    ctx.eq(c.Joined(),false);ctx.eq(c.Selected(),"classic")
    dbC.profile={look={}};c.Refresh()
    -- An older test version could save a shared text that nobody can read.
    lib.sharedTheme.settings.textOpacity=0;near(ctx,c.Look().textOpacity,.2);lib.sharedTheme.settings.textOpacity=nil
    -- Nobody can read a shared text at 0%.
    assert(a.SetLook({textOpacity=0}));near(ctx,c.Look().textOpacity,.2);assert(a.SetLook({textOpacity=false}))
    -- All compatible addons means all, also when the player chooses it in an addon with its own theme.
    assert(c.Join(false));assert(b.SelectShared("frostguard"));ctx.advance(1)
    ctx.eq(a.Selected(),"frostguard");ctx.eq(b.Selected(),"frostguard");ctx.eq(c.Selected(),"frostguard")
    -- Picking a theme for one addon also leaves.
    b.Select("tidecaller");ctx.advance(1)
    ctx.eq(b.Joined(),false);ctx.eq(b.Selected(),"tidecaller");ctx.eq(b.Look(true).theme,"frostguard");ctx.eq(a.Selected(),"frostguard")
    assert(a.SelectShared("hearthforge"));ctx.advance(1)
    ctx.eq(b.Selected(),"tidecaller")
    winC.Close();lib.sharedTheme.members.C=nil
    -- Every addon keeps a copy. The newest change wins at the next login, in both orders.
    ctx.eq(dbA.global.sharedTheme.theme,"hearthforge");ctx.eq(dbB.global.sharedTheme.theme,"hearthforge")
    local old=lib.sharedTheme.settings
    for order=1,2 do
        clear(lib)
        local fresh={profile={look={shared=true}},global={sharedTheme={version=1,theme="frostguard",changed=1,revision=1,writer="C"}}}
        local kept={profile={look={shared=true}},global={sharedTheme={version=1,theme=old.theme,changed=old.changed,revision=old.revision,writer="A"}}}
        local c,d
        if order==1 then c=addon(lib,"C",fresh);d=addon(lib,"D",kept) else d=addon(lib,"D",kept);c=addon(lib,"C",fresh) end
        ctx.eq(c.Selected(),"hearthforge");ctx.eq(d.Selected(),"hearthforge")
        ctx.eq(fresh.global.sharedTheme.theme,"hearthforge")
    end
    -- LTT leaves alone what a newer version wrote.
    clear(lib)
    local later={profile={look={}},global={sharedTheme={version=2,theme="frostguard",changed=9e9,revision=1,writer="Z"}}}
    local e=addon(lib,"E",later)
    assert(e.SelectShared("wildgrove"))
    ctx.eq(later.global.sharedTheme.theme,"frostguard");ctx.eq(e.Look(true).theme,"wildgrove")
    winA.Close();winB.Close()
end)

ct.test("theme settings/one tab with the rows of the addon around it",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local a,win,db=addon(lib,"Alpha")
    local b,winB=addon(lib,"Beta")
    win.Close()
    ctx.eq(select(2,a.SettingsTab({before=1})),"before");ctx.eq(select(2,a.NewSettings()),"parent")
    local tab=assert(a.SettingsTab({after={{description="Status window follows"}},strings={Size="Groesse"}}))
    ctx.eq(tab.id,"theme");ctx.eq(tab.title,"Theme")
    local page=assert(lib.NewTabbedPage({id="appearance",title="Appearance",tabs={tab,{id="more",title="More",render=function() return 20 end}}}))
    local window=assert(lib.NewSettingsWindow({title="Alpha options",app="Alpha",native=true,style=a.Style(),
        pages={{id="home",title="Home",render=function() return 20 end},page}}))
    window.Open("appearance")
    local f=window.frame
    for _,want in ipairs({"Use its own theme","Change settings for","Only this addon","LTT Classic","Frostguard","Groesse","Background color",
        "Background opacity","Text opacity","Icon opacity","Default look","Status window follows"}) do
        ctx.ok(text(f,want),want.." is missing")
    end
    ctx.click(text(f,"Frostguard"));ctx.advance(1)
    ctx.eq(db.profile.theme,"frostguard");ctx.eq(b.Selected(),"classic")
    ctx.click(text(f,"All compatible addons"))
    ctx.ok(text(f,"gives every compatible addon this theme"))
    ctx.eq(a.Joined(),false);ctx.eq(a.Selected(),"frostguard")
    ctx.click(text(f,"Tidecaller"));ctx.advance(1)
    ctx.eq(db.profile.theme,"frostguard");ctx.eq(a.Look(true).theme,"tidecaller")
    ctx.eq(a.Joined(),true);ctx.eq(a.Selected(),"tidecaller");ctx.eq(b.Selected(),"tidecaller")
    ctx.eq(box(text(f,"Use its own theme")):GetChecked() and true or false,false)
    ctx.ok(text(f,"every compatible addon that shares this theme"))
    ctx.ok(not text(f,"Change settings for"),"one choice left")
    -- A change in another addon shows here at once.
    b.SelectShared("wildgrove");ctx.advance(1)
    near(ctx,lib.styles[f].surface[1],30/255)
    ctx.click(box(text(f,"Use its own theme")));ctx.advance(1)
    ctx.eq(a.Selected(),"frostguard")
    ctx.ok(text(f,"only the windows of this addon"),"the choice starts at this addon again")
    window.Close();winB.Close()
end)

ct.test("theme settings/an addon that builds its tab again keeps the choice of the player",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local a,win,db=addon(lib,"A")
    local function open()
        local f=CreateFrame("Frame",nil,UIParent);f:SetSize(700,900);f:SetPoint("CENTER")
        a.SettingsTab().render(f,700,{Refresh=function() end,OnLeave=function() end})
        return f
    end
    local f=open()
    ctx.click(text(f,"All compatible addons"));f:Hide()
    f=open()
    ctx.click(text(f,"Frostguard"));ctx.advance(1)
    ctx.eq(a.Look(true).theme,"frostguard");ctx.eq(a.Joined(),true);ctx.eq(db.profile.theme,nil)
    f:Hide();win.Close()
end)

ct.test("theme settings/an older theme, size and opacity stay after the update",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local db={profile={theme="frostguard",look={}},global={sharedTheme={version=1,theme="tidecaller",changed=5,revision=1,writer="B"}}}
    local a,win=addon(lib,"A",db)
    ctx.eq(a.Joined(),false);ctx.eq(a.Selected(),"frostguard") -- a shared theme never replaces the player's own
    ctx.eq(select(2,a.Migrate({scale=9})),"scale")
    assert(a.Migrate({opacity=.8,scale=1.1}))
    ctx.advance(1)
    near(ctx,win.surface.fill:GetAlpha(),.8);near(ctx,win.frame:GetScale(),1.1)
    assert(a.SetLook({opacity=false}))
    ctx.eq(select(2,a.Migrate({opacity=.8})),"migrated");ctx.eq(a.Look().opacity,nil) -- once, so a reset stays
    -- Another profile moves over by itself.
    db.profile={look={}}
    assert(a.Migrate(nil));ctx.eq(a.Look().scale,nil)
    win.Close()
end)

ct.test("theme settings/an addon without LTT windows hears each change once",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    local db,told={profile={look={}},global={}},{}
    local a=assert(lib.NewThemes({id="A",saved=db.global,look=function() return db.profile.look end,builtin=false,
        get=function() return db.profile.theme end,set=function(id) db.profile.theme=id end,
        applied=function(style) told[#told+1]=style end}))
    assert(a.Migrate({opacity=.4}));ctx.advance(1)
    ctx.eq(#told,1);ctx.eq(told[1].look.opacity,.4)
    a.Refresh();ctx.advance(1)
    ctx.eq(#told,1)
    db.profile={look={}}
    a.Refresh();ctx.advance(1)
    ctx.eq(#told,2);ctx.eq(told[2].look,nil)
    -- The shared theme also works for an addon that lists no built-in themes itself.
    assert(a.Join(true));assert(a.SelectShared("frostguard"));ctx.advance(1)
    ctx.eq(a.Selected(),"frostguard");ctx.ok(told[#told].surface)
end)

ct.test("theme settings/values that the game hides give a reason",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    local a,_,db=addon(lib,"A")
    local hidden,old=.7,issecretvalue
    issecretvalue=function(v) return v==hidden end
    local results={}
    for _,call in ipairs({a.SetLook,a.Migrate}) do
        results[#results+1]=select(2,call({opacity=hidden}))
        results[#results+1]=select(2,call({color={hidden,0,0}}))
    end
    issecretvalue=old
    ctx.eq(table.concat(results," "),"protected protected protected protected")
    ctx.eq(db.profile.look.opacity,nil);ctx.eq(db.profile.look.migrated,nil)
end)

ct.test("theme settings/a panel with its own size and opacity takes only the colors",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local a,win=addon(lib,"A")
    local own=assert(lib.NewWindow({title="Own",width=300,height=200,style=a.Style({look=false}),render=function() return 10 end}))
    own.Open()
    local before=own.surface.fill:GetAlpha()
    assert(a.SetLook({opacity=.3,textOpacity=.4,scale=1.3,color={.2,.3,.4}}));ctx.advance(1)
    near(ctx,win.surface.fill:GetAlpha(),.3);near(ctx,win.frame:GetScale(),1.3)
    near(ctx,own.surface.fill:GetAlpha(),before);near(ctx,own.frame:GetScale(),1)
    near(ctx,select(4,own.status:GetTextColor()),1)
    local plain=a.Style({look=false})
    ctx.eq(plain.surface[1],.2,"the color still follows");ctx.eq(plain.look,nil)
    a.Select("frostguard");ctx.advance(1)
    near(ctx,own.frame:GetScale(),1);near(ctx,own.surface.fill:GetAlpha(),before)
    own.Close();win.Close()
end)

ct.test("theme settings/text opacity also counts for the title of a switch",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    local a,win=addon(lib,"A")
    local row=assert(lib.NewControl(win.body or win.frame,{kind="check",look="switch",title="Switch me",get=function() return true end,set=function() return true end}))
    row.Refresh(400)
    assert(a.SetLook({textOpacity=.5}));ctx.advance(1)
    row.Refresh(400)
    local title
    local function find(f)
        for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:GetText()=="Switch me" then title=r end end
        for _,c in ipairs({f:GetChildren()}) do find(c) end
    end
    find(row.frame)
    near(ctx,select(4,title:GetTextColor())*(title:GetAlpha()==1 and 1 or title:GetAlpha()/select(4,title:GetTextColor())),.5)
    win.Close()
end)

ct.test("theme settings/a restored place stays in a window with another size",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    clear(lib)
    UIParent:SetSize(1920,1080)
    local down=IsMouseButtonDown
    for _,held in ipairs({false,true}) do
        IsMouseButtonDown=function() return held end -- the click that opens the window can still be down
        local look={scale=.8}
        local themes=assert(lib.NewThemes({id="P",saved={},look=function() return look end,get=function() end,set=function() return true end}))
        local win=assert(lib.NewWindow({title="P",width=800,height=620,style=themes.Style(),render=function() return 1 end}))
        local at=assert(lib.FitPosition(win.frame,UIParent,{point="TOPLEFT",x=80,y=-72}))
        win.frame:ClearAllPoints();win.frame:SetPoint(at.point,UIParent,at.point,at.x,at.y)
        win.Open();ctx.advance(.5)
        local now=lib.CapturePosition(win.frame,UIParent,"TOPLEFT")
        near(ctx,now.x,80);near(ctx,now.y,-72);near(ctx,win.frame:GetScale(),.8)
        win.Close()
    end
    IsMouseButtonDown=down
end)
