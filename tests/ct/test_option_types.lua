-- Older copies ignored these names. A value of another type must act as if it was not given.
local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local words={back="Back",skip="Skip",next="Next",finish="Done"}

ct.test("option types/a look setting with another theme value stays as before",function(ctx)
    for _,theme in ipairs({"frostguard",1,true,{}}) do
        local v=assert(library().NewLookSettings(UIParent,nil,{get=function() end,set=print,theme=theme}))
        v.frame:SetPoint("TOPLEFT");v.Refresh(600)
        local found
        local function find(f)
            for _,r in ipairs({f:GetRegions()}) do
                if r:GetObjectType()=="FontString" then
                    ctx.ok(r:GetText()~="Follow the theme","the theme option is on")
                    found=found or r:GetText()=="Background color"
                end
            end
            for _,c in ipairs({f:GetChildren()}) do find(c) end
        end
        find(v.frame);ctx.ok(found,"no color row")
        v.frame:Hide()
    end
end)

ct.test("option types/an item mark ignores another redraw value",function(ctx)
    local button=CreateFrame("Button",nil,UIParent)
    button:SetSize(36,36);button:SetPoint("CENTER")
    local icon=button:CreateTexture(nil,"BORDER");icon:SetTexture(134459)
    for _,redraw in ipairs({false,true,"x",{}}) do
        local v=assert(library().NewIconOverlay(icon,{parent=button,redraw=redraw}))
        ctx.eq(v.Update({color={1,0,0},opacity=1}),true)
        button:Hide();button:Show();ctx.eq(v.drawn,false)
        v.Release()
    end
end)

ct.test("option types/a tour ignores another seventh argument and option value",function(ctx)
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(100,100);parent:SetPoint("CENTER")
    local ended=0
    for _,options in ipairs({1,"x",true,{endOnHide=1},{endOnHide="no"}}) do
        local v=assert(library().NewTutorial(parent,300,{{id="a",target=parent,title="A",text="A"}},words,nil,function() ended=ended+1 end,options))
        v.Start();parent:Hide();ctx.advance(.1);parent:Show()
        ctx.eq(ended,0,tostring(options));ctx.ok(v.frame:IsVisible())
        v.Skip();ended=0
    end
    parent:Hide()
end)

ct.test("option types/questions, rows, companions and themes ignore another value",function(ctx)
    local lib=library()
    local root=CreateFrame("Frame",nil,UIParent)
    local no=0
    local ask=assert(lib.NewConfirmation(root))
    assert(ask.Open({title="Sell",summary="Sell it?",reason="No refund.",label="Warning",confirmTitle="Sell",confirm=print,
        cancel=function() no=no+1 end,closed="x"}))
    root:Hide();ctx.eq(no,1)
    local picked
    local t=assert(lib.NewTracker(UIParent,{rowHeight=20,search=false,select=function(id) picked=id end,
        items=function() return {{id="a",title="A",interactive=0,warning="x"}} end}))
    t.frame:SetPoint("CENTER");assert(t.Refresh(300,200))
    ctx.eq(t.rows[1].sign,nil);t.rows[1]:Click();ctx.eq(picked,"a");t.frame:Hide()
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,400);host:SetPoint("LEFT")
    local function fill(neutral)
        local c=assert(lib.NewCompanionWindow(host,{title="C",width=320,height=240,neutral=neutral}))
        local r=c.surface.fill:GetVertexColor();c.Close();return r
    end
    ctx.eq(fill("x"),fill());ctx.eq(fill(1),fill())
    local themes=assert(lib.NewThemes({readable="x",get=function() return "frostguard" end,set=print}))
    ctx.eq(themes.Style().readable,nil)
    ctx.ok(lib.SetStyle(host,{text={1,1,1},readable="x"}));host:Hide()
end)
