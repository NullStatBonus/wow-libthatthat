-- The shared notice bus: looks, profiles and groups of one addon.
local ct=...
local H=require("notice_helpers")
local send,shows,text,box=H.send,H.shows,H.text,H.box
local function settled(name,run) ct.test("notices/"..name,H.fresh(run)) end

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
    for _,size in ipairs({.25,2.5}) do
        assert(h.SetAddon("A",{scale=size}));ctx.advance(.01);near(mine:GetScale(),size)
        ctx.ok(mine.rows[1]:GetRight()*size<=UIParent:GetWidth()+1 and mine.rows[1]:GetLeft()*size>=-1,"on the screen")
    end
    assert(h.SetAddon("A",{scale=1.5}))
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
settled("an old look waits for the addon's own group and changes no other addon",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a,b=source("A",{saved=saved}),source("B")
    ctx.eq(select(2,a.Migrate({scale=9})),"scale")
    ctx.eq(select(2,a.Migrate({scale=1.5,x=1})),"point")
    assert(a.Migrate({scale=1.5,opacity=.3,textOpacity=.4}))
    local mine=saved.notices.scopes.default
    ctx.eq(mine.detached,nil);ctx.eq(mine.own.scale,1.5);ctx.eq(mine.own.point,nil)
    send(a,"a");send(b,"b")
    ctx.advance(.1)
    ctx.eq(shows(lib,"shared"),"a,b","an older player joins the stack")
    ctx.eq(lib.notices.root.places.shared:GetScale(),1)
    -- The player gives it its own group again. The old look comes back, and that choice stays.
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetAddon("A",{detached=true}))
    send(a,"again");ctx.advance(.1)
    ctx.eq(shows(lib,"own:A"):find("again",1,true)~=nil,true);ctx.eq(a.Look().scale,1.5)
    ctx.eq(a.Migrate({scale=2}),false);ctx.eq(mine.detached,true)
    local ok,why=a.Migrate({scale=2})
    ctx.eq(ok,false);ctx.eq(why,"migrated");ctx.eq(mine.own.scale,1.5)
    -- A test build already moved the place over. The look still follows, unless the player chose the shared stack.
    local chosen={notices={version=1,scopes={default={migrated=true,detached=false}}}}
    assert(source("E",{saved=chosen}).Migrate({scale=.8}))
    ctx.eq(chosen.notices.scopes.default.own.scale,.8);ctx.eq(chosen.notices.scopes.default.detached,false)
    local early={notices={version=1,scopes={default={migrated=true}}}}
    assert(source("C",{saved=early}).Migrate({scale=.8}))
    ctx.eq(early.notices.scopes.default.own.scale,.8);ctx.eq(early.notices.scopes.default.detached,nil)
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
    ctx.ok(text(f,"This addon keeps its own group") and not text(f,"Lock position"))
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
    assert(a.Migrate({opacity=.4}));saved.notices.scopes.default.detached=true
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
    ctx.eq(tested.notices.scopes.default.detached,nil);ctx.eq(a.Look().scale,1);ctx.eq(a.Look(false).scale,.8)
    local locked={}
    assert(source("B",{saved=locked}).Migrate({locked=true}))
    ctx.eq(locked.notices.scopes.default.locked,true);ctx.eq(locked.notices.scopes.default.detached,nil)
    ctx.eq(select(2,source("C",{saved={}}).Migrate({})),"point")
end)
settled("a copied, reset or deleted profile takes its notice settings along",function(ctx,lib,source)
    UIParent:SetSize(1920,1080)
    local saved={}
    local a=source("A",{saved=saved})
    local function apart(scope) saved.notices.scopes[scope].detached=true end
    a.SetScope("One");assert(a.Migrate({scale=1.5,locked=true}));apart("One")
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
    assert(a.Migrate({scale=.9}));apart("Two");ctx.eq(a.Look().scale,.9)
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
    assert(a.Migrate({scale=.8}));ctx.eq(a.Look().shared,true)
end)
settled("each group shows three notices until it gets its own number",function(ctx,lib,source,_,handle)
    UIParent:SetSize(1920,1080)
    local a,b=source("A",{saved={}}),source("B",{category="loot",saved={}})
    assert(a.Migrate({scale=1.1}));assert(assert(lib.NoticeSettings("Own",{saved={}})).SetAddon("A",{detached=true}))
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
    assert(a.Migrate({point="TOPLEFT",x=10,y=-300,locked=true}));saved.notices.scopes.default.detached=true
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
settled("a notice without a picture shows the icon of its addon",function(ctx,lib,source)
    local a,b,c=source("A",{icon=11}),source("B",{icon=22}),source("C")
    for _,ok in ipairs({(send(a,"own")),(send(a,"picture",nil,{image=33})),(send(a,"other",nil,{origin={id="B",title="B"}})),(send(c,"none")),
        (send(c,"named",nil,{origin={id="B",title="B"}})),(send(a,"gone",nil,{origin={id="Z",title="Z"}}))}) do ctx.eq(ok,true) end
    ctx.advance(.1)
    local seen={}
    for _,place in pairs(lib.notices.shown) do for _,e in ipairs(place) do seen[e.title]=e.image or "none" end end
    for _,e in ipairs(lib.notices.waiting) do seen[e.title]=e.image or "none" end
    ctx.eq(seen.own,11);ctx.eq(seen.picture,33);ctx.eq(seen.other,22);ctx.eq(seen.none,"none");ctx.eq(seen.named,22);ctx.eq(seen.gone,11)
    local row=lib.notices.root.places.shared.rows[1]
    ctx.ok(row.icon:IsVisible() and row.icon:GetTexture()==11,"the first row shows the icon")
end)
settled("a sample follows the category that the player chose",function(ctx,lib,source)
    local a=source("A",{category="loot"})
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SetAddon("A",{category="combat"}));assert(h.SetCategory("loot",{muted=true}))
    ctx.eq((h.SampleAddon("A")),true)
    ctx.advance(.1);ctx.eq(shows(lib,"shared"),"A")
    assert(h.SetCategory("loot",{muted=false}));assert(h.SetCategory("combat",{muted=true}))
    ctx.eq(select(2,h.SampleAddon("A")),"muted")
end)
settled("recent notices show the latest text of a notice",function(ctx,lib,source)
    local a=source("A")
    send(a,"Ore x1",nil,{key="ore"});ctx.advance(.1);send(a,"Ore x3",nil,{key="ore"});ctx.advance(.1)
    a.OpenSettings()
    local function lists(want) return text(lib.notices.panel.frame,want) end
    ctx.ok(lists("A: Ore x3"));ctx.ok(not lists("Ore x1"))
    -- Many updates push its first event out of the list, and later the notice ends. It stays listed.
    for i=4,120 do send(a,"Ore x"..i,nil,{key="ore"}) end
    ctx.advance(.1);lib.notices.panel.Refresh();ctx.ok(lists("A: Ore x120"),"after many updates")
    ctx.advance(20);ctx.eq(shows(lib,"shared"),"");lib.notices.panel.Refresh();ctx.ok(lists("A: Ore x120"),"after its end")
    lib.notices.panel.Close()
end)
settled("a new sample moves to the group that the player just chose",function(ctx,lib,source)
    source("A")
    local h=assert(lib.NoticeSettings("S",{saved={}}))
    assert(h.SampleAddon("A"));ctx.advance(.1);ctx.eq(shows(lib,"shared"),"A")
    assert(h.SetAddon("A",{detached=true}))
    assert(h.SampleAddon("A"));ctx.advance(.1)
    ctx.eq(shows(lib,"own:A"),"A");ctx.eq(shows(lib,"shared"),"")
    -- A second click only updates it.
    assert(h.SampleAddon("A"));ctx.advance(.1);ctx.eq(shows(lib,"own:A"),"A")
end)
