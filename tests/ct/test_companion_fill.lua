-- #137: a companion window can have the neutral fill, and its fill can change while it is open.
local ct=...
local function near(ctx,got,want,what)
    for i=1,3 do ctx.ok(math.abs(got[i]-want[i])<.005,what.." "..i..": "..tostring(got[i])) end
end
-- The first color of each texture of a new frame, and the last one of the fill.
local function painted(make)
    local seen,create={},CreateFrame
    CreateFrame=function(...)
        local f=create(...)
        local texture=f.CreateTexture
        f.CreateTexture=function(self,...)
            local t=texture(self,...)
            local set=t.SetColorTexture
            t.SetColorTexture=function(region,...) seen[region]={...}; return set(region,...) end
            return t
        end
        return f
    end
    local view=make()
    CreateFrame=create
    return view,function() return seen[view.surface.fill] end
end
local function host()
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(300,400);f:SetPoint("CENTER");f:Show()
    return f
end
local function side(lib,more)
    local o={title="Side",width=320,height=240}
    for k,v in pairs(more or {}) do o[k]=v end
    return painted(function() return assert(lib.NewCompanionWindow(host(),o)) end)
end

ct.test("companion fill/blue by default, neutral on request",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local _,blue=side(lib)
    near(ctx,blue(),{.06,.08,.11},"default")
    local _,plain=side(lib,{neutral=true})
    local _,panel=painted(function() local _,s=assert(lib.NewPanel(UIParent)); return {surface=s} end)
    near(ctx,plain(),panel(),"the fill of a panel")
    local _,own=side(lib,{neutral=true,rgb={.3,.2,.1}})
    near(ctx,own(),{.3,.2,.1},"own color")
    local _,themed=side(lib,{neutral=true,style={["surface.panel.fill"]={.1,.2,.3},["companion.panel.fill"]={.3,.3,.3}}})
    near(ctx,themed(),{.1,.2,.3},"the role of a panel")
end)

ct.test("companion fill/change the fill of an open window",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,case in ipairs({{{},{.06,.08,.11}},{{neutral=true},{.055,.059,.067}},{{style={surface={.2,.2,.3}}},{.2,.2,.3}}}) do
        local view,last=side(lib,case[1])
        view.Open()
        ctx.ok(view.frame:IsVisible())
        ctx.ok(view.surface.SetFill(.4,.1,.1));near(ctx,last(),{.4,.1,.1},"own color")
        ctx.ok(math.abs(view.surface.fill:GetAlpha()-.96)<.01,"the opacity changed")
        ctx.ok(view.SetBackground(.5));near(ctx,last(),{.4,.1,.1},"after an opacity change")
        ctx.eq(select(2,view.surface.SetFill("red")),"color")
        ctx.ok(view.surface.SetFill());near(ctx,last(),case[2],"theme color")
    end
end)
