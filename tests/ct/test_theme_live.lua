local ct=...
local function library() return LibStub("LibThatThat-1.0") end

-- Record what each region was last painted with.
local function recorder()
    local seen,create=setmetatable({},{__mode="k"}),CreateFrame
    local function watch(region,method,read)
        local set=region[method]
        if not set then return end
        region[method]=function(self,...) seen[self]=read(...); return set(self,...) end
    end
    local function plain(r,g,b,a) return {r,g,b,a or 1} end
    CreateFrame=function(...)
        local f=create(...)
        local texture,line=f.CreateTexture,f.CreateLine
        f.CreateTexture=function(self,...)
            local t=texture(self,...)
            watch(t,"SetColorTexture",plain)
            watch(t,"SetGradient",function(_,a,b) return {a.r,a.g,a.b,1,b.r,b.g,b.b} end)
            return t
        end
        f.CreateLine=function(self,...) local t=line(self,...);watch(t,"SetColorTexture",plain);return t end
        return f
    end
    return seen,function() CreateFrame=create end
end
local function busy(lib,style)
    local on,kept={check=true,switch=true,text="Wool",money=12345,range=3,color={.2,.7,.9,.5},choice="a",tab="a"},{}
    local function bind(key,o)
        o.get=function() return on[key] end
        o.set=function(v) on[key]=v end
        return o
    end
    local c
    local win
    win=assert(lib.NewWindow({title="Busy",width=700,height=900,style=style,
        status=function() return "Ready" end,actions={{title="Save",emphasis="secondary",run=print},{title="Go",primary=true,run=print}},
        render=function(body,w)
        if not c then
            c={}
            c[1]=assert(lib.NewForm(body,{{heading="Selling"},
                bind("check",{kind="check",title="Check",help="Help"}),bind("switch",{kind="check",look="switch",title="Switch"}),
                bind("text",{title="Text"}),bind("money",{kind="money",title="Money"}),
                bind("range",{kind="range",title="Range",min=1,max=9}),
                bind("color",{kind="color",pick=true,opacity=true,title="Color"}),
                bind("choice",{kind="choice",title="Choice",choices={{id="a",title="A"},{id="b",title="B"}}})}))
            for i,look in ipairs({"steel","gold","outline","steel"}) do
                local host=CreateFrame("Frame",nil,body);host:SetSize(120,30)
                assert(lib.SetButtonStyle(host,look))
                c[#c+1]=assert(lib.NewControl(host,{kind="button",title=look,run=print,disabled=function() return i==4 end}))
                c[#c].host=host
            end
            c[#c+1]=assert(lib.NewControl(body,bind("tab",{kind="segments",choices={{id="a",title="A"},{id="b",title="B"}}})))
            c[#c+1]=assert(lib.NewCommandList(body,{{"/x <item>","Do it"},{"/y","Other"}}))
            c.status=assert(lib.NewStatus(body))
            c.table=assert(lib.NewDataTable(body,{alternating=true,columns={{id="n",title="Item"}},select=print,selected=function() return 2 end}))
        end
        local y=0
        for _,v in ipairs(c) do
            (v.host or v.frame):SetPoint("TOPLEFT",0,-y)
            if v.host then v.frame:SetPoint("TOPLEFT") end
            v.Refresh(v.host and 120 or w)
            y=y+math.max(30,v.frame:GetHeight() or 0)
        end
        c.status.frame:SetPoint("TOPLEFT",0,-y);y=y+c.status.Render(w,"warning","Careful","Text","Show",print)
        c.table.frame:SetPoint("TOPLEFT",0,-y)
        assert(c.table.Render({{id=1,n="A"},{id=2,n="B"},{id=3,n="C"}},w,112))
        return y+112
    end}))
    return win,function() return c end
end
-- List each visible region in tree order. Hidden art of the other look does not count.
local function look(frame,seen,out,path)
    out,path=out or {},path or "w"
    for i,r in ipairs({frame:GetRegions()}) do
        if r:IsShown() and r:GetAlpha()>0 then
            local text=r.GetTextColor and {r:GetTextColor()}
            local c=text or seen[r]
            local parts={}
            for k,v in ipairs(c or {}) do parts[k]=("%.2f"):format(v) end
            if c then out[#out+1]=path.."/"..r:GetObjectType().." "..(r.GetText and tostring(r:GetText()) or "").." "..table.concat(parts," ") end
        end
    end
    for i,child in ipairs({frame:GetChildren()}) do
        if child:IsShown() and not child.isCover then look(child,seen,out,path.."."..i) end
    end
    return out
end
local function compare(ctx,got,want,note)
    table.sort(got);table.sort(want)
    local bad={}
    for i=1,math.max(#got,#want) do
        if got[i]~=want[i] then bad[#bad+1]="\n  got  "..tostring(got[i]).."\n  want "..tostring(want[i]) end
    end
    ctx.ok(#got>60,note.." regions "..#got)
    ctx.eq(#bad,0,note..table.concat(bad,"",1,math.min(4,#bad)))
end
local function themes(lib,db,extra)
    local o={get=function() return db.theme end,set=function(id) db.theme=id end}
    for k,v in pairs(extra or {}) do o[k]=v end
    return assert(lib.NewThemes(o))
end

ct.test("#89 a live theme gives the same colors as a window built with it",function(ctx)
    local lib=library()
    local seen,stop=recorder()
    local ok,why=pcall(function()
        local db={}
        local set=themes(lib,db)
        local win=busy(lib,set.Style())
        win.Open();ctx.advance(1)
        local function fresh(style)
            local other=busy(lib,style)
            other.Open();ctx.advance(1)
            local list=look(other.frame,seen)
            other.Close()
            return list
        end
        for _,id in ipairs({"classic","hearthforge","tidecaller","classic","arcane-spire"}) do
            assert(set.Select(id)~=false);ctx.advance(1)
            compare(ctx,look(win.frame,seen),fresh(id~="classic" and id or nil),id)
        end
    end)
    stop()
    assert(ok,why)
end)

ct.test("#89 a theme change locks its window, then unlocks it, and leaves others alone",function(ctx)
    local lib=library()
    local db,told={},0
    local set=themes(lib,db,{applied=function(style) told=told+1;ctx.ok(style.surface) end})
    local win,other=busy(lib,set.Style()),busy(lib)
    win.Open();ctx.advance(1)
    local before=#{win.frame:GetChildren()}
    assert(set.Select("frostguard")~=false)
    local cover=select(before+1,win.frame:GetChildren())
    ctx.ok(cover and cover:IsVisible() and cover:IsMouseEnabled(),"locked at once")
    ctx.eq(told,0)
    ctx.advance(1)
    ctx.eq(cover:IsShown(),false,"unlocked");ctx.eq(told,1)
    set.Refresh();ctx.advance(1)
    ctx.eq(told,1,"the same theme does nothing")
    -- A closed window changes too, without a cover.
    win.Close()
    set.Select("hearthforge");ctx.advance(1)
    win.Open()
    ctx.eq(cover:IsShown(),false)
    ctx.ok(math.abs(lib.styles[win.frame].surface[1]-0x1d/255)<.002)
    ctx.eq(lib.styles[other.frame],nil)
end)

ct.test("#89 a page that fails during a theme change still unlocks",function(ctx)
    local lib=library()
    local db,broken={},false
    local set=themes(lib,db)
    local win=assert(lib.NewWindow({title="Broken",style=set.Style(),render=function() if broken then error("page") end return 10 end}))
    win.Open();ctx.advance(1)
    broken=true
    local before=#{win.frame:GetChildren()}
    set.Select("frostguard")
    local cover=select(before+1,win.frame:GetChildren())
    ctx.ok(cover:IsVisible())
    pcall(ctx.advance,.1);pcall(ctx.advance,1)
    ctx.eq(cover:IsShown(),false)
    if ctx.errors then pcall(ctx.errors) end
end)

ct.test("#89 menus and questions follow a live theme",function(ctx)
    local lib=library()
    local seen,stop=recorder()
    local ok,why=pcall(function()
        local db={}
        local set=themes(lib,db)
        local win=busy(lib,set.Style())
        local menu,ask=assert(lib.NewActionMenu(win.frame)),assert(lib.NewConfirmation(win.frame))
        local function fill(f) return seen[(f:GetRegions())][1] end
        win.Open();ctx.advance(1)
        ctx.ok(math.abs(fill(menu.frame)-.055)<.002)
        set.Select("frostguard");ctx.advance(1)
        ctx.ok(math.abs(fill(menu.frame)-46/255)<.002,"menu")
        ctx.ok(math.abs(fill(ask.frame)-46/255)<.002,"question")
        local own=assert(lib.NewActionMenu(win.frame,{rgb={0,0,0}}))
        set.Select("hearthforge");ctx.advance(1)
        ctx.eq(fill(own.frame),0,"the addon's own color stays")
    end)
    stop()
    assert(ok,why)
end)

ct.test("NewLoading covers a frame, takes the mouse and frees the keyboard",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,200);host:SetPoint("CENTER")
    local box=CreateFrame("EditBox",nil,host);box:SetSize(80,20);box:SetPoint("CENTER");box:SetFocus()
    local v=assert(lib.NewLoading(host,{text="Scanning"}))
    ctx.eq(v.frame:IsShown(),false)
    ctx.eq(v.Open(),true)
    ctx.ok(v.frame:IsMouseEnabled() and not v.frame:IsKeyboardEnabled())
    ctx.eq(box:HasFocus(),false)
    ctx.advance(.3)
    ctx.eq(select(2,v.Open("")),"text")
    v.Close();ctx.eq(v.frame:IsShown(),false)
    v.Open();host:Hide();host:Show()
    ctx.eq(v.frame:IsShown(),false,"closing the window ends the cover")
    host:Hide();ctx.eq(select(2,v.Open()),"hidden")
    ctx.eq(select(2,lib.NewLoading()),"parent");ctx.eq(select(2,lib.NewLoading(UIParent)),"parent")
    ctx.eq(select(2,lib.NewLoading(host,{text=5})),"text");ctx.eq(select(2,lib.NewLoading(host,{style="no"})),"style")
end)

ct.test("#89 a failing addon never leaves a window locked and can try again",function(ctx)
    local lib=library()
    local db,bad,told={},false,0
    local o={get=function() if bad then error("get") end return db.theme end,set=function(id) db.theme=id end,applied=function() told=told+1 end}
    local set=assert(lib.NewThemes(o))
    local broken=false
    local win=assert(lib.NewWindow({title="A",style=set.Style(),render=function() if broken then error("page") end return 10 end}))
    win.Open();ctx.advance(1)
    local n=#{win.frame:GetChildren()}
    set.Select("frostguard");bad=true
    local cover=select(n+1,win.frame:GetChildren())
    ctx.ok(cover:IsShown())
    pcall(ctx.advance,.1);pcall(ctx.advance,1)
    ctx.eq(cover:IsShown(),false,"the choice could not be read")
    bad=false
    set.Refresh();ctx.advance(1)
    ctx.ok(math.abs(lib.styles[win.frame].surface[1]-46/255)<.002,"tried again");ctx.eq(told,1)
    broken=true;set.Select("hearthforge")
    pcall(ctx.advance,.1);pcall(ctx.advance,1)
    ctx.eq(told,1,"applied waits for every window")
    broken=false;set.Refresh();ctx.advance(1)
    ctx.eq(told,2)
end)

ct.test("#89 a window leaves its theme when the addon gives it another style",function(ctx)
    local lib=library()
    local db={}
    local set=themes(lib,db)
    local style=set.Style()
    local a,b=CreateFrame("Frame",nil,UIParent),CreateFrame("Frame",nil,UIParent)
    lib.SetStyle(a,style);lib.SetStyle(b,style)
    lib.SetStyle(a,nil)
    set.Select("frostguard")
    lib.SetStyle(b,{surface={1,0,0}})
    ctx.advance(1)
    ctx.eq(lib.styles[a],nil);ctx.eq(lib.styles[b].surface[1],1)
    lib.SetStyle(a,style)
    ctx.ok(math.abs(lib.styles[a].surface[1]-46/255)<.002,"an old Style() table gives the current theme")
end)

ct.test("#89 a quick second theme keeps the lock until it is done",function(ctx)
    local lib=library()
    local set=themes(lib,{})
    local win=assert(lib.NewWindow({title="A",style=set.Style(),render=function() return 10 end}))
    win.Open();ctx.advance(1)
    local n=#{win.frame:GetChildren()}
    set.Select("frostguard");ctx.advance(.3)
    local cover=select(n+1,win.frame:GetChildren())
    set.Select("hearthforge");ctx.advance(.25)
    ctx.eq(cover:IsShown(),true)
    ctx.advance(1);ctx.eq(cover:IsShown(),false)
end)

ct.test("#89 disabled boxes, charts and addon colors survive a live theme",function(ctx)
    local lib=library()
    local seen,stop=recorder()
    local ok,why=pcall(function()
        local set=themes(lib,{})
        local host=CreateFrame("Frame",nil,UIParent)
        host:SetSize(500,300);host:SetPoint("CENTER")
        lib.SetStyle(host,set.Style())
        local box=assert(lib.NewFieldRow(host,{kind="check",title="A",get=function() return true end,set=print,disabled=function() return "No" end}))
        box.frame:SetPoint("TOPLEFT");box.Refresh(400)
        local toast=assert(lib.NewToastStack(host,300,1))
        assert(toast.Render({{title="Sold",accent={1,0,1}}},1,1,1,{color={0,0,1}}))
        local panel,surface=lib.NewPanel(host)
        lib.NewChoices(host,200,{{id="a",title="A"}},function() end,print)
        surface.SetEdgeColor(1,1,1)
        local edge
        for _,r in ipairs({panel:GetRegions()}) do if r~=surface.fill then edge=r end end
        set.Select("hearthforge");ctx.advance(1)
        ctx.ok(math.abs(box.control:GetAlpha()-.48)<.01,"themed box looks disabled")
        ctx.eq(seen[toast.rows[1].fill][3],1);ctx.eq(seen[toast.rows[1].accent][3],1);ctx.eq(seen[edge][1],1)
        set.Select("classic");ctx.advance(1)
        ctx.eq(box.control:GetAlpha(),1,"Blizzard's box shows its own disabled art")
    end)
    stop()
    assert(ok,why)
end)

ct.test("NewLoading leaves other addons' keyboard focus alone",function(ctx)
    local lib=library()
    local host,other=CreateFrame("Frame",nil,UIParent),CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,200);host:SetPoint("CENTER");other:SetSize(9,9);other:SetPoint("CENTER")
    local released=0
    local before=lib.focus.release
    lib.focus.release,lib.focus.target=function() released=released+1 end,other
    local v=assert(lib.NewLoading(host))
    v.Open();ctx.eq(released,0);v.Close()
    lib.focus.target=host
    v.Open();ctx.eq(released,1);v.Close()
    lib.focus.release,lib.focus.target=before,nil
    local box=CreateFrame("EditBox",nil,host);box:SetSize(80,20);box:SetPoint("CENTER");box:SetFocus()
    box:SetScript("OnEditFocusLost",function() host:Hide() end)
    ctx.eq(select(2,v.Open()),"hidden");host:Show();ctx.eq(v.frame:IsShown(),false)
end)
