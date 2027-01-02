-- #129: a heading does not look or act like an entry, and a warning row says so without color too.
local ct=...
local WARNING={1,.596,.243}
local function near(ctx,got,want,what)
    for i=1,3 do ctx.ok(math.abs(got[i]-want[i])<.005,what.." "..i..": "..tostring(got[i])) end
end
local function tracker(o)
    local v=assert(LibStub("LibThatThat-1.0").NewTracker(UIParent,o))
    v.frame:SetPoint("CENTER")
    return v
end
local function glow(b) return b:GetHighlightTexture():GetAlpha() end

ct.test("tracker rows/a heading has no hover, click, mark or focus",function(ctx)
    for _,height in ipairs({20,false}) do
        local log={}
        local rows={{id="head",title="Bags",tip="All bags",interactive=false,separator=true,trailing="2",
                expand={title="Hide bags",expanded=true}},
            {id="a",title="Wool"},{id="b",title="Silk",interactive=true}}
        local selected="head"
        local v=tracker({rowHeight=height or nil,search=false,items=function() return rows end,selected=function() return selected end,
            select=function(id) log[#log+1]=id end,expand=function(id) log[#log+1]="+"..id end,run=function(id) log[#log+1]="!"..id end})
        assert(v.Refresh(300,240))
        local head,entry,plain=v.rows[1],v.rows[2],v.rows[3]
        ctx.ok(not head.mark:IsShown(),"the heading is marked");ctx.eq(v.current,nil)
        ctx.eq(glow(head),0);ctx.eq(glow(entry),1);ctx.eq(glow(plain),1)
        ctx.eq(head:GetAlpha(),1);near(ctx,{head.title:GetTextColor()},{entry.title:GetTextColor()},"the title")
        head:Click();ctx.click(head);ctx.eq(#log,0);ctx.eq(v.selected,"head")
        ctx.eq(select(2,v.Focus(1)),"focus");ctx.eq(select(2,v.Focus(1,"primary")),"focus")
        ctx.ok(v.Focus(1,"expand"));v.frame:GetScript("OnKeyDown")(v.frame,"ENTER")
        ctx.click(head.expand);ctx.eq(table.concat(log," "),"+head +head")
        head:GetScript("OnEnter")(head);ctx.eq(GameTooltipTextLeft1:GetText(),"All bags")
        head:GetScript("OnLeave")(head)
        ctx.click(entry);ctx.eq(log[3],"a");ctx.ok(entry.mark:IsShown())
        ctx.ok(v.Focus(2))
        -- The same button shows an entry later.
        rows={{id="x",title="Linen"},{id="head",title="Bags",interactive=false}}
        selected="x";assert(v.Refresh(300,240))
        ctx.eq(glow(v.rows[1]),1);ctx.eq(glow(v.rows[2]),0)
        ctx.ok(v.rows[1].mark:IsShown());ctx.click(v.rows[1]);ctx.eq(log[4],"x");ctx.ok(v.Focus(1))
        v.frame:Hide()
    end
end)

ct.test("tracker rows/a disabled row keeps its look",function(ctx)
    local v=tracker({rowHeight=20,search=false,items=function() return {{id="a",title="A",disabledReason="No"},{id="b",title="B"}} end})
    assert(v.Refresh(300,200))
    ctx.ok(math.abs(v.rows[1]:GetAlpha()-.48)<.01);ctx.eq(v.rows[1].sign,nil);ctx.eq(v.rows[2].sign,nil)
end)

ct.test("tracker rows/a warning has a color and a sign",function(ctx)
    for _,height in ipairs({20,false}) do
        local rows={{id="a",title="No route",detail="Too far",trailing="0",warning=true},{id="b",title="Route",detail="Near",trailing="3"}}
        local v=tracker({rowHeight=height or nil,search=false,items=function() return rows end})
        assert(v.Refresh(300,240))
        local a,b=v.rows[1],v.rows[2]
        local title,value={b.title:GetTextColor()},{b.info:GetTextColor()}
        near(ctx,{a.title:GetTextColor()},WARNING,"title");near(ctx,{a.info:GetTextColor()},WARNING,"value")
        ctx.ok(a.sign.frame:IsVisible());ctx.eq(a.sign.frame:GetWidth(),12);ctx.eq(a.sign.name,"warning")
        ctx.ok(a.sign.frame:GetRight()<=a.title:GetLeft(),"the sign covers the title")
        ctx.ok(a.sign.frame:GetLeft()>=a:GetLeft());ctx.eq(a.title:GetWidth(),b.title:GetWidth()-16)
        if not height then near(ctx,{a.detail:GetTextColor()},{b.detail:GetTextColor()},"detail") end
        rows[1],rows[2]=rows[2],rows[1];assert(v.Refresh(300,240))
        ctx.ok(not a.sign.frame:IsShown());near(ctx,{a.title:GetTextColor()},title,"title again");near(ctx,{a.info:GetTextColor()},value,"value again")
        ctx.ok(b.sign.frame:IsShown());v.frame:Hide()
    end
end)

ct.test("tracker rows/a warning follows the theme and reads in readable mode",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local id="hearthforge"
    for _,readable in ipairs({false,true}) do
        local themes=assert(lib.NewThemes({readable=readable,get=function() return id end,set=function(v) id=v end}))
        local _,panel=nil,assert(lib.NewPanel(UIParent,nil,themes.Style()))
        panel:SetSize(300,200);panel:SetPoint("CENTER")
        local v=assert(lib.NewTracker(panel,{rowHeight=20,search=false,items=function() return {{id="a",title="A",trailing="1",warning=true},{id="b",title="B"}} end}))
        v.frame:SetPoint("TOPLEFT");assert(v.Refresh(300,200))
        for _,theme in ipairs({"frostguard","wildgrove","arcane-spire","tidecaller","hearthforge"}) do
            themes.Select(theme);ctx.advance(1)
            local style=themes.Style()
            local want=style.warning
            if readable then want={lib.ReadableColor(want,style.surface)} end
            local got={v.rows[1].title:GetTextColor()}
            if not readable then near(ctx,got,want,theme) else
                for _,ground in ipairs({style.surface,style.row}) do near(ctx,{lib.ReadableColor(got,ground)},got,theme.." reads") end
            end
            near(ctx,{v.rows[1].info:GetTextColor()},got,theme.." value")
            if not readable then near(ctx,{v.rows[2].title:GetTextColor()},style.text,theme.." plain row") end
        end
        panel:Hide()
    end
end)

ct.test("tracker rows/a narrow warning row keeps room for its title",function(ctx)
    for _,height in ipairs({20,false}) do
        for _,warning in ipairs({true,false}) do
            local v=tracker({rowHeight=height or nil,search=false,expand=print,secondary=print,items=function()
                return {{id="a",title="Far away",trailing="12",indent=40,warning=warning,
                    expand={title="+",expanded=false},secondary={title="More",icon="more"}},{id="b",title="B",trailing="3"}} end})
            local least
            local index=getmetatable(v.frame:CreateFontString(nil,"OVERLAY","GameFontNormal")).__index
            local set=index.SetWidth
            index.SetWidth=function(self,w) least=math.min(least or w,w);return set(self,w) end
            local ok,why=pcall(v.Refresh,height and 130 or 160,200)
            index.SetWidth=set
            ctx.ok(ok,tostring(why));ctx.ok(least,"no width was set")
            ctx.ok(least>=0,"a text width is "..tostring(least))
            local b=v.rows[1]
            if warning then
                ctx.ok(b.title:GetWidth()>=14,"the title has "..b.title:GetWidth())
                ctx.ok(not b.info:IsShown() or b.title:GetWidth()+b.info:GetWidth()+(height and 32 or 36)<=b:GetWidth()+.1,"the value covers the title")
            end
            -- A row without a warning keeps its value, and a wide row does too.
            ctx.ok(v.rows[2].info:IsShown())
            assert(v.Refresh(400,200))
            ctx.ok(b.info:IsShown());ctx.ok(math.abs(b.info:GetWidth()-372*.3)<.1,"the value has "..b.info:GetWidth())
            v.frame:Hide()
        end
    end
end)

ct.test("tracker rows/a heading cannot be dragged and a deep warning row keeps its width",function(ctx)
    for _,height in ipairs({20,false}) do
        local log={}
        local heading=true
        local v=tracker({rowHeight=height or nil,search=false,onDragStart=function(id) log[#log+1]=id;return true end,
            onDragStop=function(id) log[#log+1]="-"..id end,items=function()
            return {{id="a",title="A",interactive=not heading},{id="b",title="B",indent=900,warning=true},
                {id="c",title="C",indent=900,warning=true,trailing="1",detail="D"}} end})
        assert(v.Refresh(height and 130 or 160,240))
        local function drag(b) b:GetScript("OnDragStart")(b,"LeftButton");b:GetScript("OnDragStop")(b) end
        drag(v.rows[1]);ctx.eq(#log,0,"a heading was dragged")
        drag(v.rows[2]);ctx.eq(table.concat(log," "),"b -b")
        for i=2,3 do ctx.ok(v.rows[i].title:GetWidth()>=14,"row "..i.." has "..v.rows[i].title:GetWidth()) end
        heading=false;assert(v.Refresh(300,240));drag(v.rows[1]);ctx.eq(table.concat(log," "),"b -b a -a")
        v.frame:Hide()
    end
end)
