-- What a player does and sees. The checks in tests/acceptance/together use it.
local _,ns=...
local P={}
ns.player=P

-- The innermost visible frame that shows this text.
function P.find(frame,want)
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetText()==want then return frame end
    end
    for _,c in ipairs({frame:GetChildren()}) do
        local found=c:IsVisible() and P.find(c,want)
        if found then return found end
    end
end
local function box(frame)
    if frame:GetObjectType()=="CheckButton" then return frame end
    for _,c in ipairs({frame:GetChildren()}) do
        local found=box(c)
        if found then return found end
    end
end
-- Answers the questions that an addon asks at its first start.
function P.calm(ctx)
    for _=1,6 do
        local b=P.find(UIParent,"Not now") or P.find(UIParent,"Cancel")
        if not b then return end
        ctx.click(b);ctx.advance(.5)
    end
end
function P.addon(name)
    for _,a in ipairs(ns.addons) do if a.name==name then return a end end
end
-- Opens the settings of one addon and gives back its window and what it asked LTT for.
function P.settings(ctx,addon)
    ctx.advance(6);P.calm(ctx)
    ctx.slash(addon.settings);ctx.advance(1);P.calm(ctx)
    local found
    for _,x in ipairs(LTTRecord.windows) do
        if x.host.title==addon.title and x.view.frame and x.view.frame:IsVisible() then found=x end
    end
    assert(found,addon.name.." opens no settings window")
    return found.view.frame,found.host,found.view
end
function P.press(ctx,window,want)
    local button=P.find(window,want)
    assert(button,"no "..want)
    ctx.click(button);ctx.advance(1)
end
function P.tick(ctx,window,want,on)
    local b=assert(box(assert(P.find(window,want),"no "..want)),want.." is not a check box")
    if (b:GetChecked() and true or false)~=on then ctx.click(b);ctx.advance(1) end
    assert((b:GetChecked() and true or false)==on,want.." does not change")
end
-- The notices on the screen: {place=,row=,title=,icon=}.
function P.notices()
    local list,root={},LibStub("LibThatThat-1.0").notices.root
    for place,p in pairs(root and root.places or {}) do
        for _,row in ipairs(p.rows) do
            if row:IsVisible() then
                list[#list+1]={place=place,row=row,title=row.title:GetText(),icon=row.icon:IsVisible() and row.icon:GetTexture() or nil}
            end
        end
    end
    return list
end
-- Every notice looks the same and stays on the screen. No two notices cover each other.
function P.checkNotices(list)
    local W,H=UIParent:GetWidth(),UIParent:GetHeight()
    local spots={}
    for _,n in ipairs(list) do
        local r,s=n.row,n.row:GetEffectiveScale()/UIParent:GetEffectiveScale()
        assert(n.title and n.title~="","a notice has no title")
        assert(n.icon,n.title.." shows no icon")
        assert(math.abs(r:GetWidth()-280)<.5 and math.abs(r:GetHeight()-56)<.5,n.title.." has another size")
        local l,t,b=r:GetLeft()*s,r:GetTop()*s,r:GetBottom()*s
        local right=r:GetRight()*s
        assert(l>=-.5 and right<=W+.5 and b>=-.5 and t<=H+.5,n.title.." is not on the screen")
        for _,o in ipairs(spots) do
            assert(l>=o[2]-.5 or right<=o[1]+.5 or t<=o[4]+.5 or b>=o[3]-.5,n.title.." covers another notice")
        end
        spots[#spots+1]={l,right,t,b}
    end
end
