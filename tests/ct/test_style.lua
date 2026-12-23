local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local function near(ctx,got,want,note)
    for i=1,3 do ctx.ok(math.abs(got[i]-want[i])<.002,(note or "color").." "..i..": "..tostring(got[i])) end
end
-- Record the last color of each texture and font string. A solid texture has no color getter.
local function painted(run)
    local seen,create=setmetatable({},{__mode="k"}),CreateFrame
    local function watch(region,method)
        local set=region[method]
        region[method]=function(self,r,g,b,a) seen[self]={r,g,b,a}; return set(self,r,g,b,a) end
        return region
    end
    CreateFrame=function(...)
        local f=create(...)
        local texture,font=f.CreateTexture,f.CreateFontString
        f.CreateTexture=function(self,...) return watch(texture(self,...),"SetColorTexture") end
        f.CreateFontString=function(self,...) return watch(font(self,...),"SetTextColor") end
        return f
    end
    local ok,why=pcall(run)
    CreateFrame=create
    assert(ok,why)
    return seen
end
local function window(style,render)
    return assert(library().NewWindow({title="Style",style=style,render=render or function() return 10 end}))
end

ct.test("#116 a group and a role restyle one window only",function(ctx)
    local styled,plain
    local seen=painted(function()
        styled=window({surface={.1,.2,.3},edge={.9,.1,.1},["surface.panel.rule"]={0,1,0}})
        plain=window()
    end)
    near(ctx,seen[styled.surface.fill],{.1,.2,.3},"surface")
    near(ctx,seen[styled.surface.accent],{0,1,0},"one role wins over its group")
    near(ctx,seen[plain.surface.fill],{.055,.059,.067},"default")
    near(ctx,seen[plain.surface.accent],{.55,.41,.21},"default rule")
end)

ct.test("#116 menus and confirmations follow the window that opens them",function(ctx)
    local lib=library()
    local menu,ask,plain,row,own
    local seen=painted(function()
        local win=window({surface={.1,.2,.3}},function(body,w)
            row=row or assert(lib.NewControl(body,{kind="dropdown",choices={{id="one",title="One"}},
                get=function() return "one" end,set=function() end}))
            row.frame:SetPoint("TOPLEFT")
            return row.Refresh(w)
        end)
        win.Open()
        menu=assert(lib.NewActionMenu(win.frame))
        ask=assert(lib.NewConfirmation(win.frame))
        own=assert(lib.NewActionMenu(UIParent,{style={surface={.4,.4,.4}}}))
        plain=assert(lib.NewActionMenu(UIParent))
    end)
    for name,frame in pairs({menu=menu.frame,ask=ask.frame,dropdown=row.menu.frame}) do
        local hit
        for region,c in pairs(seen) do
            if region:GetParent()==frame and math.abs(c[1]-.1)<.002 and math.abs(c[3]-.3)<.002 then hit=true end
        end
        ctx.ok(hit,name)
    end
    ctx.ok(own and plain)
end)

ct.test("#116 host colors win over a style",function(ctx)
    local win
    local seen=painted(function()
        win=assert(library().NewWindow({title="Own",rgb={0,0,0},style={surface={.5,.5,.5}},render=function() return 1 end}))
    end)
    near(ctx,seen[win.surface.fill],{0,0,0})
end)

local function lum(c) return .2126*c[1]^2.2+.7152*c[2]^2.2+.0722*c[3]^2.2 end
local function ratio(a,b)
    local x,y=lum(a),lum(b)
    return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
-- Draw one button and return its label color and every color of its face.
local function drawn(style,kind,disabled,opacity)
    local lib,faces,b=library(),{}
    local seen=painted(function()
        local host=CreateFrame("Frame",nil,UIParent)
        host:SetSize(300,100);host:SetPoint("CENTER")
        if style then assert(lib.SetStyle(host,style)) end
        assert(lib.SetButtonStyle(host,kind))
        local off=false
        local make=CreateColor
        CreateColor=function(r,g,blue,...) faces[#faces+1]={r,g,blue}; return make(r,g,blue,...) end
        local ok,why=pcall(function()
            local row=assert(lib.NewControl(host,{kind="button",title="Go",run=function() end,disabled=function() return off end}))
            row.frame:SetPoint("TOPLEFT");row.Refresh(200)
            off=disabled
            row.Refresh(200)
            if opacity then row.SetOpacity(opacity,1,1,opacity) end
            b=row.buttons[1]
        end)
        CreateColor=make
        assert(ok,why)
    end)
    -- The last paint sets both ends of the gradient.
    faces={faces[#faces-1],faces[#faces]}
    if #faces==0 then faces[1]=seen[b.fill] end
    return seen[b.title],faces,b,seen
end

ct.test("#116 one command color keeps every button readable",function(ctx)
    for _,color in ipairs({{.1,.3,.9},{1,1,1},{0,0,0},{.9,.9,.2},{.5,.5,.5},{.7,.1,.1}}) do
        for _,kind in ipairs({"steel","gold","outline"}) do
            local ink,faces=drawn({command=color},kind)
            ctx.ok(#faces>0)
            for _,face in ipairs(faces) do ctx.ok(ratio(ink,face)>=3,kind.." "..ratio(ink,face)) end
        end
    end
    local ink=drawn({["command.standard.text"]={1,1,1,0}},"steel")
    ctx.ok((ink[4] or 1)>.7,"a clear label is replaced")
    local bright=drawn({},"gold",false,0)
    ctx.ok(lum(bright)>.5,"a clear gold button keeps its light label")
end)

ct.test("#116 a disabled button keeps its look unless a role names it",function(ctx)
    local plain=drawn(nil,"steel",true)
    near(ctx,drawn({command={.8,.1,.1}},"steel",true),plain,"default ink")
    near(ctx,drawn({["command.disabled.text"]={.9,.8,.7}},"steel",true),{.9,.8,.7},"named ink")
end)

ct.test("#116 keyboard focus always stays visible",function(ctx)
    local dark={.055,.059,.067}
    for _,style in ipairs({{focus={.03,.06,.09}},{focus={1,1,1,0},["focus.ring.outline"]={0,0,0,0}},
        {surface={.95,.95,.9},focus={1,1,1}},{["focus.ring.outline"]={.635,.886,1}}}) do
        local _,_,b,seen=drawn(style,"steel")
        local row
        local again=painted(function()
            local host=CreateFrame("Frame",nil,UIParent)
            host:SetSize(300,100);host:SetPoint("CENTER")
            assert(library().SetStyle(host,style))
            row=assert(library().NewControl(host,{kind="button",title="Go",run=function() end}))
            row.frame:SetPoint("TOPLEFT");row.Refresh(200)
            assert(row.Focus())
        end)
        local ring=row.buttons[1].focusRing
        local outline,line=again[ring[1]],again[ring[#ring]]
        ctx.ok((outline[4] or 1)==1 and (line[4] or 1)==1,"opaque")
        ctx.ok(ratio(outline,line)>=3,"two lines")
        ctx.ok(ratio(line,style.surface or dark)>=3,"clear of the surface")
    end
end)

ct.test("#116 fonts and textures apply, and a missing font falls back",function(ctx)
    local lib=library()
    local function made(style)
        local names,files,create={},{},CreateFrame
        CreateFrame=function(...)
            local f=create(...)
            local font=f.CreateFontString
            f.CreateFontString=function(self,n,layer,name) names[name or ""]=true; return font(self,n,layer,name) end
            if f.SetHighlightTexture then
                local set=f.SetHighlightTexture
                f.SetHighlightTexture=function(self,file,...) files[tostring(file)]=true; return set(self,file,...) end
            end
            return f
        end
        local ok,why=pcall(function()
            local host=CreateFrame("Frame",nil,UIParent)
            assert(lib.SetStyle(host,style))
            assert(lib.NewChoices(host,300,{{id="a",title="A",description="First"},{id="b",title="B",description="Second"}},function() return "a" end,function() end))
        end)
        CreateFrame=create
        assert(ok,why)
        return names,files
    end
    local plain,stock=made({})
    ctx.ok(not plain.NumberFontNormal and not stock.MyHover and next(stock))
    local names,files=made({fonts={heading="NumberFontNormal",body="NumberFontNormal",small="NumberFontNormal"},media={highlight="MyHover"}})
    ctx.ok(names.NumberFontNormal,"uses the font");ctx.ok(files.MyHover,"uses the texture")
    ctx.ok(not made({fonts={heading="NoSuchFont",body="NoSuchFont",small="NoSuchFont"}}).NoSuchFont,"keeps the default")
end)

ct.test("#116 a style from a newer copy never breaks this one",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent)
    lib.styles[host]={surface={1,0,0},future=true,fonts={future={}}}
    ctx.ok(lib.NewActionMenu(host));ctx.ok(lib.NewConfirmation(host));ctx.ok(lib.NewWindow({title="A",render=function() return 1 end}))
    ctx.ok(lib.SetStyle(host,{surface={1,0,0},future=true,["future.role"]="blue"}))
    ctx.eq(select(2,lib.SetStyle(host,{command=setmetatable({},{__index={1,0,0}})})),"style")
end)

ct.test("#116 a style never reaches past a forbidden frame",function(ctx)
    local lib=library()
    assert(lib.SetStyle(CreateFrame("Frame",nil,UIParent),{surface={1,0,0}}))
    local parent=CreateFrame("Frame",nil,UIParent)
    parent.IsForbidden=function() return true end
    parent.GetParent=function() error("forbidden") end
    ctx.ok(lib.NewPanel(parent))
    ctx.ok(lib.NewPanel(parent,false),"false still means the default color")
end)

ct.test("#116 a copy window takes a style",function(ctx)
    local lib=library()
    ctx.eq(select(2,lib.NewCopyWindow(nil,{native=true,style="red"})),"style")
    local seen=painted(function()
        local copy=assert(lib.NewCopyWindow(nil,{native=true,style={surface={.1,.2,.3}}}))
        assert(copy.Show("export","Title","Text","Help"))
    end)
    local hit
    for _,c in pairs(seen) do hit=hit or math.abs(c[1]-.1)<.002 and math.abs(c[2]-.2)<.002 and math.abs(c[3]-.3)<.002 end
    ctx.ok(hit)
end)

ct.test("#116 a companion checks its style before it builds",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(400,400);host:SetPoint("CENTER")
    local before=select("#",host:GetChildren())
    ctx.eq(select(2,lib.NewCompanionWindow(host,{title="Side",width=320,height=160,style="red"})),"style")
    ctx.eq(select("#",host:GetChildren()),before)
    ctx.ok(lib.NewCompanionWindow(host,{title="Side",width=320,height=160,style={surface={0,0,0}}}))
end)

ct.test("#116 a style is checked, copied, and unknown names are ignored",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent)
    local bad={"red",{surface="red"},{surface={2,0,0}},{surface={1,1}},{fonts="x"},{fonts={body=1}}}
    for i,style in ipairs(bad) do
        local ok,why=lib.SetStyle(host,style)
        ctx.eq(ok,nil,i);ctx.eq(why,"style",i)
        ctx.eq(select(2,lib.NewWindow({title="W",render=function() end,style=style})),"style",i)
        ctx.eq(select(2,lib.NewActionMenu(host,{style=style})),"style",i)
    end
    ctx.eq(select(2,lib.SetStyle(UIParent,{})),"parent")
    ctx.ok(lib.SetStyle(host,{["future.role"]={1,0,0},futureGroup={0,1,0}}))
    local style={surface={.1,.1,.1}}
    ctx.ok(lib.SetStyle(host,style));style.surface[1]=.9
    local frame,surface
    local seen=painted(function() frame,surface=lib.NewPanel(host) end)
    near(ctx,seen[surface.fill],{.1,.1,.1},"later edits do not leak")
    ctx.ok(lib.SetStyle(host,nil))
    seen=painted(function() frame,surface=lib.NewPanel(host) end)
    near(ctx,seen[surface.fill],{.055,.059,.067},"cleared")
end)

ct.test("#116 an input box follows its window",function(ctx)
    local lib=library()
    local function box(style)
        local row
        local seen=painted(function()
            local host=CreateFrame("Frame",nil,UIParent)
            host:SetSize(400,100);host:SetPoint("CENTER")
            if style then assert(lib.SetStyle(host,style)) end
            row=assert(lib.NewFieldRow(host,{title="Name",get=function() return "A" end,set=function() end}))
        end)
        return row.inputs.value,seen
    end
    local styled,seen=box({control={.9,.9,.8},edge={.2,.1,0},text={.1,.1,.1}})
    local fill,edge
    for region,c in pairs(seen) do
        if region:GetParent()==styled then
            fill=fill or math.abs(c[1]-.9)<.002;edge=edge or math.abs(c[1]-.2)<.002
        end
    end
    ctx.ok(fill and edge)
    near(ctx,{styled:GetTextColor()},{.1,.1,.1},"typed text")
    near(ctx,{box():GetTextColor()},{1,1,1},"default text")
end)

ct.test("#89 an addon offers its own themes beside the built-in ones",function(ctx)
    local lib=library()
    local saved
    local mine={id="mine",title="My look",style={surface={.2,.1,.1},text={1,1,1}}}
    local themes=assert(lib.NewThemes({themes={mine},get=function() return saved end,set=function(id) saved=id;return true end}))
    ctx.eq(themes.choices[1].id,"classic");ctx.eq(#themes.choices,7);ctx.eq(themes.choices[7].title,"My look")
    ctx.eq(next(themes.Style()),nil,"no choice keeps the default look")
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(500,300);host:SetPoint("CENTER")
    local row=assert(lib.NewFieldRow(host,themes.Field()))
    row.frame:SetPoint("TOPLEFT");row.Refresh(500)
    row.control:Click()
    for _,b in ipairs(row.menu.buttons) do
        if b:IsVisible() and b.title:GetText()=="My look" then ctx.click(b) end
    end
    ctx.eq(saved,"mine")
    local win
    local seen=painted(function() win=window(themes.Style()) end)
    near(ctx,seen[win.surface.fill],{.2,.1,.1})
    mine.style.surface[1]=1
    near(ctx,themes.Style().surface,{.2,.1,.1},"a later edit does not leak")
    saved="gone"
    ctx.eq(themes.Selected(),"classic");ctx.eq(saved,"gone","an unknown choice stays saved")
    ctx.eq(select(2,themes.Select("gone")),"theme")
    local other=assert(lib.NewThemes({builtin=false,get=function() end,set=function() end}))
    ctx.eq(#other.choices,1,"themes stay with their addon")
end)

ct.test("#89 themes are checked, and a built-in one works by name",function(ctx)
    local lib=library()
    local function make(theme) return select(2,lib.NewThemes({themes={theme},get=function() end,set=function() end})) end
    for i,theme in ipairs({"red",{id="a",title="A"},{id="a",title="A",style={surface="red"}},{id="",title="A",style={}},
        {id="classic",title="A",style={}},{id="frostguard",title="A",style={}}}) do ctx.eq(make(theme),"theme",i) end
    ctx.eq(select(2,lib.NewThemes({})),"themes")
    local win
    local seen=painted(function() win=window("frostguard") end)
    near(ctx,seen[win.surface.fill],{46/255,52/255,64/255})
    ctx.eq(select(2,lib.NewWindow({title="A",render=function() end,style="unknown"})),"style")
end)

ct.test("#89 a player can choose Classic after a saved theme is gone",function(ctx)
    local lib=library()
    local saved="retired"
    local themes=assert(lib.NewThemes({get=function() return saved end,set=function(id) saved=id;return true end}))
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(500,300);host:SetPoint("CENTER")
    local row=assert(lib.NewFieldRow(host,themes.Field()))
    row.frame:SetPoint("TOPLEFT");row.Refresh(500)
    ctx.eq(saved,"retired")
    row.control:Click()
    for _,b in ipairs(row.menu.buttons) do
        if b:IsVisible() and b.title:GetText()=="LTT Classic" then ctx.click(b) end
    end
    ctx.eq(saved,"classic")
    ctx.eq(select(2,lib.NewThemes({builtin=false,themes={{id="frostguard",title="Mine",style={}}},
        get=function() end,set=function() end})),"theme","built-in names stay reserved")
    ctx.eq(select(2,lib.NewThemes({strings={frostguard=""},get=function() end,set=function() end})),"strings")
    ctx.eq(select(2,lib.NewThemes({strings=false,get=function() end,set=function() end})),"strings")
end)

ct.test("#116 arrows, input boxes and icon focus stay visible",function(ctx)
    local lib=library()
    local function on(style,kind,o)
        local row
        local seen=painted(function()
            local host=CreateFrame("Frame",nil,UIParent)
            host:SetSize(400,100);host:SetPoint("CENTER")
            assert(lib.SetStyle(host,style));assert(lib.SetButtonStyle(host,kind))
            row=assert(lib.NewControl(host,o));row.frame:SetPoint("TOPLEFT");row.Refresh(200)
            if o.kind=="icon" then assert(row.Focus()) end
        end)
        return row,seen
    end
    local drop={kind="dropdown",choices={{id="a",title="A"}},get=function() return "a" end,set=function() end}
    for _,kind in ipairs({"outline","gold","steel"}) do
        local row,seen=on("hearthforge",kind,drop)
        local arrow=seen[(row.arrow:GetRegions())]
        -- The label reads on this face, so an arrow on the same side of it does too.
        ctx.eq(lum(arrow)>.18,lum(seen[row.buttons[1].title])>.18,kind.." arrow reads like its label")
    end
    local surface={.635,.886,1}
    local _,seen=on({surface=surface},"steel",{kind="icon",icon=134400,title="Icon",run=function() end})
    local visible
    for _,c in pairs(seen) do visible=visible or ratio(c,surface)>=3 and (c[4] or 1)==1 end
    ctx.ok(visible)
end)

ct.test("a switch moves its knob, saves, and shows a disabled state",function(ctx)
    local lib=library()
    local on,blocked,fail=false,false,false
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(500,100);host:SetPoint("CENTER")
    local row=assert(lib.NewFieldRow(host,{title="Sell junk",kind="check",look="switch",get=function() return on end,
        disabled=function() return blocked end,set=function(v) if fail then return false,"No" end;on=v end}))
    row.frame:SetPoint("TOPLEFT");row.Refresh(500)
    local function knob() return select(4,select(3,row.control:GetRegions()):GetPoint(1)) end
    ctx.eq(knob(),-10)
    ctx.click(row.control)
    ctx.eq(on,true);ctx.eq(knob(),10)
    fail=true
    ctx.click(row.control)
    ctx.eq(on,true);ctx.eq(knob(),10,"a rejected change moves the knob back")
    fail=false
    ctx.click(row.labelButton)
    ctx.eq(on,false);ctx.eq(knob(),-10,"the label works too")
    blocked=true;row.Refresh(500)
    ctx.eq(row.control:IsEnabled(),false);ctx.ok(row.control:GetAlpha()<.6)
    ctx.eq(select(2,lib.NewFieldRow(host,{title="A",kind="check",look="dial",get=print,set=print})),"look")
end)

ct.test("a check box keeps Blizzard's art without a style and follows a theme with one",function(ctx)
    local lib=library()
    local templates
    local function make(style,look)
        local create=CreateFrame
        templates={}
        CreateFrame=function(kind,name,parent,template,...)
            if kind=="CheckButton" then templates[#templates+1]=template or "own" end
            return create(kind,name,parent,template,...)
        end
        local row
        local ok,why=pcall(function()
            local host=create("Frame",nil,UIParent)
            if style then assert(lib.SetStyle(host,style)) end
            row=assert(lib.NewFieldRow(host,{title="A",kind="check",look=look,get=function() return true end,set=function() end}))
            row.Refresh(500)
        end)
        CreateFrame=create
        assert(ok,why)
        return templates[1],row
    end
    ctx.eq(make(),"UICheckButtonTemplate")
    ctx.eq(make(nil,"box"),"UICheckButtonTemplate")
    ctx.eq(make({heading={1,1,1}}),"UICheckButtonTemplate","other colors leave it alone")
    for _,theme in ipairs({"hearthforge","frostguard","wildgrove","arcane-spire","tidecaller"}) do
        local row=select(2,make(theme))
        ctx.eq(row.control:GetNormalTexture():GetAlpha(),0,"Blizzard's art hides")
        ctx.eq(select("#",row.control:GetRegions())>4,true)
        local seen=painted(function() row=select(2,make(theme,"switch")) end)
        local _,track,knob=row.control:GetRegions()
        ctx.ok(ratio(seen[track],seen[knob])>=3,theme.." knob")
    end
end)

-- Follow the picker scripts of each client. Era hides and then confirms. Forever confirms and
-- then hides. Era has no OnOkay.
ct.test("OK saves a color and Cancel restores it in both picker orders",function(ctx)
    local lib=library()
    local kept=ColorPickerFrame
    local function run(forever)
        local p,now=CreateFrame("Frame",nil,UIParent),{}
        p:Hide()
        ColorPickerFrame=p
        if forever then p.OnOkay=function() end end
        function p:GetColorRGB() return now[1],now[2],now[3] end
        function p:SetColorRGB(...) now={...};if self.swatchFunc then self.swatchFunc() end end
        function p:SetupColorPickerAndShow(info)
            self.swatchFunc,self.cancelFunc=info.swatchFunc,info.cancelFunc
            self:SetColorRGB(info.r,info.g,info.b)
            self:Show()
        end
        local function ok()
            if not forever then p:Hide() end
            p.swatchFunc()
            if forever then p:Hide() end
        end
        local function cancel()
            if not forever then p:Hide() end
            if p.cancelFunc then p.cancelFunc() end
            if forever then p:Hide() end
        end
        local value,writes={.2,.4,.6},0
        local host=CreateFrame("Frame",nil,UIParent)
        host:SetSize(500,100);host:SetPoint("CENTER")
        local row=assert(lib.NewFieldRow(host,{title="Color",kind="color",pick=true,
            get=function() return value end,set=function(c) value=c;writes=writes+1 end}))
        row.frame:SetPoint("TOPLEFT");row.Refresh(500)
        local function pick(r,finish)
            ctx.click(row.control)
            p:SetColorRGB(r,.2,.3)
            ctx.advance(1)
            finish();ctx.advance(1)
            ctx.eq(p:IsShown(),false)
        end
        pick(.1,ok);ctx.eq(writes,1);ctx.eq(value[1],.1)
        pick(.9,cancel);ctx.eq(writes,1);ctx.eq(value[1],.1)
        pick(.9,function() p:Hide() end);ctx.eq(writes,1,"closing without OK keeps the color")
        host:Hide()
    end
    local ok,why=pcall(function() run(false);run(true) end)
    ColorPickerFrame=kept
    assert(ok,why)
end)

ct.test("a color field can include opacity",function(ctx)
    local lib=library()
    local value,writes={.2,.4,.6,.5},0
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(500,100);host:SetPoint("CENTER")
    local function row(opacity)
        local v=assert(lib.NewFieldRow(host,{title="Color",kind="color",pick=true,opacity=opacity,
            get=function() return value end,set=function(c) value=c;writes=writes+1 end}))
        v.frame:SetPoint("TOPLEFT");v.Refresh(500)
        return v
    end
    local info
    local kept=ColorPickerFrame
    ColorPickerFrame=CreateFrame("Frame",nil,UIParent)
    local open,pick=false,{.2,.4,.6,.5}
    ColorPickerFrame.SetupColorPickerAndShow=function(self,i) info=i;self.swatchFunc,self.opacityFunc,self.cancelFunc=i.swatchFunc,i.opacityFunc,i.cancelFunc;open=true end
    ColorPickerFrame.GetColorRGB=function() return pick[1],pick[2],pick[3] end
    ColorPickerFrame.GetColorAlpha=function() return pick[4] end
    ColorPickerFrame.IsShown=function() return open end
    local ok,why=pcall(function()
        local v=row(true)
        ctx.eq(v.percent:GetText(),"50%")
        v.control:Click()
        ctx.ok(info.hasOpacity);ctx.eq(info.opacity,.5)
        pick={.2,.4,.6,.25};info.opacityFunc()
        ctx.eq(v.percent:GetText(),"25%","live preview");ctx.eq(writes,0)
        open=false;info.swatchFunc()
        ctx.eq(writes,1);ctx.eq(value[4],.25,"opacity alone is a change")
        value={.2,.4,.6,.125};v.Refresh(500);writes=0
        v.control:Click();pick={.2,.4,.6,.13};open=false;info.swatchFunc()
        ctx.eq(writes,0,"OK without a change keeps the exact opacity")
        local shut=assert(lib.NewFieldRow(host,{title="No",kind="color",pick=true,opacity=true,
            get=function() return {1,1,1,.5} end,set=function() return false,"No" end}))
        shut.frame:SetPoint("TOPLEFT");shut.Refresh(500);shut.control:Click()
        pick={1,1,1,.25};open=false;info.swatchFunc()
        ctx.eq(shut.percent:GetText(),"50%","a rejected color goes back")
        local got
        local own=assert(lib.NewFieldRow(host,{title="Own",kind="color",opacity=true,get=function() return {1,1,1,.5} end,
            set=function(c) got=c end,pick=function(_,accept) accept({1,1,1,2});ctx.eq(got,nil);accept({1,1,1}) end}))
        own.frame:SetPoint("TOPLEFT");own.Refresh(500);own.control:Click()
        ctx.eq(got[4],1,"a missing opacity means solid")
        value={.2,.4,.6,.5};writes=0
        local plain=row()
        ctx.eq(plain.percent,nil)
        plain.control:Click()
        ctx.eq(info.hasOpacity,false);ctx.eq(info.opacityFunc,nil)
        pick={1,0,0,.1};open=false;info.swatchFunc()
        ctx.eq(value[4],nil,"a plain color keeps three parts")
    end)
    ColorPickerFrame=kept
    assert(ok,why)
end)
