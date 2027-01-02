-- #148: an addon reads the colors of the design contract and recolors a panel at any time.
local ct=...
local function near(ctx,got,want,what)
    for i=1,3 do ctx.ok(math.abs(got[i]-want[i])<.005,what.." "..i..": "..tostring(got[i]).." is not "..want[i]) end
end
local function library() return LibStub("LibThatThat-1.0") end
local function themes(lib)
    local id="classic"
    return assert(lib.NewThemes({get=function() return id end,set=function(v) id=v end}))
end

ct.test("role colors/defaults and bad names",function(ctx)
    local lib=library()
    local r,g,b,a=lib.RoleColor("surface.panel.fill")
    ctx.eq(r,.055);ctx.eq(g,.059);ctx.eq(b,.067);ctx.eq(a,1)
    ctx.eq(select(4,lib.RoleColor("surface.panel.edge")),.85)
    near(ctx,{lib.RoleColor("chat.header.text")},{142/255,230/255,194/255},"the mint header")
    near(ctx,{lib.RoleColor("command.standard.text")},{1,.95,.86},"button text")
    ctx.eq(select(2,lib.RoleColor("surface.panel")),"role")
    for _,bad in ipairs({"surface.panel.fill 0.055","surface.panel.fill 0.055 0.059 0.067","surface.panel.fill ","chat.header.text 8ee6c2",""," ","\n"}) do
        local ok,color,why=pcall(lib.RoleColor,bad)
        ctx.ok(ok,bad..": "..tostring(color));ctx.eq(color,nil);ctx.eq(why,"role")
    end
    ctx.eq(select(2,lib.RoleColor("x")),"role");ctx.eq(select(2,lib.RoleColor()),"role")
    ctx.eq(select(2,lib.RoleColor("surface.panel.fill",3)),"frame")
end)

ct.test("role colors/a frame gives the color of its theme",function(ctx)
    local lib=library()
    local root=CreateFrame("Frame",nil,UIParent)
    near(ctx,{lib.RoleColor("surface.panel.fill",root)},{.055,.059,.067},"no theme")
    local style={surface={.2,.1,.1},text={.9,.8,.7},command={.2,.4,.8},["table.row.fill"]={.3,.3,.1}}
    assert(lib.SetStyle(root,style))
    near(ctx,{lib.RoleColor("surface.panel.fill",root)},style.surface,"the group")
    near(ctx,{lib.RoleColor("table.row.fill",root)},style["table.row.fill"],"the role")
    near(ctx,{lib.RoleColor("surface.panel.fill")},{.055,.059,.067},"the default")
    near(ctx,{lib.RoleColor("money.gold.caption",root)},{1,.8,.35},"a group without a color")
    -- A button works out its face from the command color.
    near(ctx,{lib.RoleColor("command.standard.top",root)},style.command,"the button face")
    -- Reading a color paints nothing, also for a region.
    local text=root:CreateFontString(nil,"OVERLAY","GameFontNormal")
    local before={text:GetTextColor()}
    near(ctx,{lib.RoleColor("text.primary",text)},style.text,"the text")
    assert(lib.NewPanel(root))
    near(ctx,{text:GetTextColor()},before,"the text was painted")
end)

ct.test("role colors/a panel changes its fill and goes back to the theme",function(ctx)
    local lib=library()
    local t=themes(lib)
    local w=assert(lib.NewWindow({title="Host",render=function() return 20 end,style=t.Style()}))
    w.Open()
    local _,panel=assert(lib.NewPanel(w.frame))
    for _,surface in ipairs({panel,w.surface}) do
        local last
        local paint=surface.fill.SetColorTexture
        surface.fill.SetColorTexture=function(self,...) last={...}; return paint(self,...) end
        t.Select("classic");ctx.advance(1)
        ctx.ok(surface.SetFill(.2,.3,.4));near(ctx,last,{.2,.3,.4},"own color")
        t.Select("frostguard");ctx.advance(1)
        near(ctx,last,{.2,.3,.4},"own color after a theme change")
        ctx.ok(surface.SetFill())
        near(ctx,last,t.Style().surface,"theme color")
        t.Select("wildgrove");ctx.advance(1)
        near(ctx,last,t.Style().surface,"theme color after a theme change")
        ctx.eq(select(2,surface.SetFill(2,0,0)),"color");ctx.eq(select(2,surface.SetFill(.1)),"color")
        near(ctx,last,t.Style().surface,"a bad color")
    end
    -- A panel with its own color can join the theme.
    local _,own=assert(lib.NewPanel(w.frame,{.5,.5,.5}))
    local last
    own.fill.SetColorTexture=function(_,...) last={...} end
    ctx.ok(own.SetFill());near(ctx,last,t.Style().surface,"from its own color")
end)

ct.test("role colors/a fill with its own color goes back to the role with and without a theme",function(ctx)
    local lib=library()
    local panelColor,blue={.055,.059,.067},{.06,.08,.11}
    local own={.5,.5,.5}
    for _,theme in ipairs({"none","classic","frostguard"}) do
        local t=themes(lib)
        if theme=="frostguard" then t.Select(theme) end
        local style=theme~="none" and t.Style() or nil
        local host=CreateFrame("Frame",nil,UIParent)
        host:SetSize(300,400);host:SetPoint("LEFT")
        local function make(kind,rgb)
            if kind=="panel" then return select(2,assert(lib.NewPanel(UIParent,rgb,style))) end
            if kind=="window" then return assert(lib.NewWindow({title="W",rgb=rgb,style=style,render=function() return 20 end})).surface end
            return assert(lib.NewCompanionWindow(host,{title="C",width=320,height=240,rgb=rgb,style=style,neutral=kind=="neutral"})).surface
        end
        for kind,default in pairs({panel=panelColor,window=panelColor,companion=blue,neutral=panelColor}) do
            local want=theme=="frostguard" and style.surface or default
            for _,start in ipairs({"rgb","SetFill"}) do
                local what=theme.." "..kind.." "..start
                local s=make(kind,start=="rgb" and own or nil)
                local last
                local paint=s.fill.SetColorTexture
                s.fill.SetColorTexture=function(self,...) last={...};return paint(self,...) end
                if start=="SetFill" then ctx.ok(s.SetFill(1,0,0));near(ctx,last,{1,0,0},what) end
                ctx.ok(s.SetFill())
                for i=1,3 do ctx.eq(type(last[i]),"number",what) end
                near(ctx,last,want,what)
                -- The next theme change paints the same role.
                last=nil
                if style then
                    t.Select("wildgrove")
                    ctx.advance(1)
                    near(ctx,last or {},t.Style().surface,what.." in the next theme")
                    t.Select(theme)
                    ctx.advance(1);near(ctx,last,want,what.." back")
                end
                ctx.ok(s.SetFill(0,1,0));ctx.ok(s.SetFill());near(ctx,last,want,what.." again")
            end
        end
        host:Hide()
    end
end)
