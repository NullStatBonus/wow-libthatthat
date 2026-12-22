local ct = ...
local black, bad = {0,0,0}, {{1,2,3}, {}, "black", {0,0}}
local function library() return LibStub("LibThatThat-1.0") end
local function host()
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(600,500);f:SetPoint("CENTER")
    return f
end
-- Record what each constructor paints. A solid texture has no color getter.
local function painted(run)
    local seen,create={},CreateFrame
    CreateFrame=function(...)
        local f=create(...)
        local texture=f.CreateTexture
        f.CreateTexture=function(self,...)
            local t=texture(self,...)
            local set=t.SetColorTexture
            t.SetColorTexture=function(region,r,g,b,a)
                seen[#seen+1]={r,g,b,frame=self}
                return set(region,r,g,b,a)
            end
            return t
        end
        return f
    end
    local result={pcall(run)}
    CreateFrame=create
    assert(result[1],result[2])
    return seen,result[2],result[3]
end
local function first(seen,frame)
    for _,c in ipairs(seen) do if c.frame==frame then return {c[1],c[2],c[3]} end end
end
local function surfaces(lib)
    return {
        drawer={function(c) return lib.NewDrawer(host(),{back="Back",render=function()return 1 end,rgb=c}) end,{.055,.059,.067}},
        confirmation={function(c) return lib.NewConfirmation(host(),{rgb=c}) end,{.055,.059,.067}},
        menu={function(c) return lib.NewActionMenu(host(),{rgb=c}) end,{.055,.059,.067}},
        companion={function(c) return lib.NewCompanionWindow(host(),{title="Side",width=320,height=240,rgb=c}) end,{.06,.08,.11}},
        window={function(c) return lib.NewWindow({title="Window",render=function()return 1 end,rgb=c}) end,{.055,.059,.067}},
    }
end

ct.test("#108 each surface paints the host color and keeps its default",function(ctx)
    for name,case in pairs(surfaces(library())) do
        local seen,view=painted(function() return assert(case[1](black)) end)
        ctx.same(first(seen,view.frame),black,name)
        seen,view=painted(function() return assert(case[1]()) end)
        ctx.same(first(seen,view.frame),case[2],name.." default")
    end
end)

ct.test("#108 multiline and copy windows paint the host color",function(ctx)
    local lib=library()
    for _,o in ipairs({{mode="history",get=function()return "x" end},
        {mode="paste",maxBytes=9,validate=function()return true,"ok" end,commit=function()end,
            submitTitle="Import",cancelTitle="Cancel",limitReason="Long",invalidReason="Bad"}}) do
        o.rgb=black
        local seen,view=painted(function() return assert(lib.NewMultiline(host(),o)) end)
        local owner=view.edit:GetParent()
        while owner and not first(seen,owner) do owner=owner:GetParent() end
        ctx.same(first(seen,owner),black,o.mode)
    end
    local seen=painted(function()
        local copy=assert(lib.NewCopyWindow(nil,{native=true,rgb=black}))
        assert(copy.Show("export","Copy","text","Ctrl+C"))
        copy.Close()
    end)
    -- The window and the text panel both follow the host.
    local hits=0
    for _,c in ipairs(seen) do
        if c[1]==0 and c[2]==0 and c[3]==0 then hits=hits+1 end
        ctx.ok(not (c[1]==.055 and c[2]==.059),"default fill left behind")
    end
    ctx.ok(hits>=2)
end)

ct.test("#108 popups inside a window follow popupRgb",function(ctx)
    local lib=library()
    local row,prompt,plain
    local seen=painted(function()
        local win=assert(lib.NewWindow({title="W",popupRgb=black,render=function(body,w)
            row=row or assert(lib.NewControl(body,{kind="dropdown",choices={{id="one",title="One"}},
                get=function()return "one" end,set=function()end}))
            row.frame:SetPoint("TOPLEFT")
            return row.Refresh(w)
        end}))
        win.Open()
        prompt=assert(lib.NewConfirmation(win.frame))
        plain=assert(lib.NewActionMenu(host()))
    end)
    ctx.same(first(seen,row.menu.frame),black)
    ctx.same(first(seen,prompt.frame),black)
    ctx.same(first(seen,plain.frame),{.055,.059,.067})
    local field
    seen=painted(function()
        field=assert(lib.NewFieldRow(host(),{kind="choice",title="Sort",choices={{id="one",title="One"}},
            get=function()return "one" end,set=function()end,popupRgb=black}))
    end)
    ctx.same(first(seen,field.menu.frame),black)
end)

ct.test("#108 an invalid color returns a reason and creates no frame",function(ctx)
    local lib,render=library(),function()return 1 end
    local pages={{id="home",title="Home",render=render}}
    local cases={
        rgb={
            function(c) return lib.NewDrawer(UIParent,{back="Back",render=render,rgb=c}) end,
            function(c) return lib.NewConfirmation(UIParent,{rgb=c}) end,
            function(c) return lib.NewActionMenu(UIParent,{rgb=c}) end,
            function(c) return lib.NewCompanionWindow(UIParent,{title="Side",width=320,height=240,rgb=c}) end,
            function(c) return lib.NewWindow({title="W",render=render,rgb=c}) end,
            function(c) return lib.NewSettingsWindow({native=true,app="A",title="A",pages=pages,rgb=c}) end,
            function(c) return lib.NewCopyWindow(nil,{native=true,rgb=c}) end,
            function(c) return lib.NewCollectionBrowser(UIParent,{groups=render,detail=render,rgb=c}) end,
            function(c) return lib.NewMultiline(UIParent,{mode="history",get=function()return "" end,rgb=c}) end,
        },
        popupRgb={
            function(c) return lib.NewWindow({title="W",render=render,popupRgb=c}) end,
            function(c) return lib.NewSettingsWindow({native=true,app="A",title="A",pages=pages,popupRgb=c}) end,
            function(c) return lib.NewControl(UIParent,{kind="button",title="A",run=render,popupRgb=c}) end,
            function(c) return lib.NewFieldRow(UIParent,{kind="check",title="A",get=render,set=render,popupRgb=c}) end,
        },
    }
    local create,made=CreateFrame,0
    CreateFrame=function(...) made=made+1;return create(...) end
    local failures={}
    for reason,list in pairs(cases) do
        for i,build in ipairs(list) do
            for _,c in ipairs(bad) do
                local ok,value,why=pcall(build,c)
                if not ok or value~=nil or why~=reason then failures[#failures+1]=reason..i..":"..tostring(why or value) end
            end
        end
    end
    CreateFrame=create
    ctx.same(failures,{})
    ctx.eq(made,0)
end)
