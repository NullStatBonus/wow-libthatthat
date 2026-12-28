-- Every window uses the shared glyphs, and its title controls stand in the same places.
local _,ns=...
local GEARS={["interface\\icons\\trade_engineering"]=true,["interface\\buttons\\ui-optionsbutton"]=true}
local TYPED={["×"]=true,["<"]=true,[">"]=true,["«"]=true,["»"]=true,["‹"]=true,["›"]=true,["..."]=true,["…"]=true,["X"]=true,["x"]=true}
-- The first text of a frame names it for the reader of the report.
local function title(f)
    for _,r in ipairs({f:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then return r:GetText() end
    end
    for _,c in ipairs({f:GetChildren()}) do
        local t=c:IsVisible() and title(c)
        if t then return t end
    end
end
local function near(a,b) return math.abs(a-b)<=.5 end
-- bad(where,why) gets each difference in one visible window.
function ns.windows(root,bad)
    local name=title(root) or root:GetName() or "a window without a title"
    local function button(b)
        local glyph=type(b.glyph)=="table" and b.glyph.name
        for _,r in ipairs({b:GetRegions()}) do
            if r:IsVisible() then
                if r:GetObjectType()=="FontString" and TYPED[r:GetText() or ""] then bad(name,"types "..r:GetText().." on a button and has no glyph") end
                if r:GetObjectType()=="Texture" and b:GetWidth()<=36 and GEARS[ns.art(r:GetTexture())] then bad(name,"draws its own gear") end
            end
        end
        -- The × that clears a search is a close glyph too. Only the one in a title bar has a fixed place.
        local bar=b:GetParent()
        local closes=glyph=="close" and b.SetGlyph and bar:GetHeight()>100 and bar:GetTop()-b:GetTop()<40
        if closes or glyph=="settings" or glyph=="more" or glyph=="lock" or glyph=="unlock" then
            local p=b:GetParent()
            local x,y=p:GetRight()-b:GetRight(),p:GetTop()-b:GetTop()
            -- From the right edge: close, settings, lock, more. A control that is not there leaves no gap.
            local before,want=0,{close=0,settings=1,lock=2,unlock=2,more=3}
            for _,c in ipairs({p:GetChildren()}) do
                local other=c~=b and c:IsVisible() and type(c.glyph)=="table" and c.glyph.name
                if want[other] and want[other]<want[glyph] then before=before+1 end
            end
            if not near(x,4+before*28) or not near(y,4) then
                local at=math.floor(x+.5)..", "..math.floor(y+.5)
                bad(name,("has %s at %s and not at %s from the top right"):format(glyph,at,4+before*28 ..", 4"))
            end
            if not near(b:GetWidth(),24) or not near(b:GetHeight(),24) then bad(name,"has "..glyph.." in another size") end
        end
    end
    local function walk(f)
        if f:IsForbidden() then return end
        if f:IsObjectType("Button") then button(f) end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then walk(c) end end
    end
    walk(root)
end
-- The visible windows on the screen.
function ns.roots()
    local list={}
    for _,f in ipairs({UIParent:GetChildren()}) do
        if not f:IsForbidden() and f:IsVisible() and (f:GetWidth() or 0)>100 and (f:GetHeight() or 0)>40 then list[f]=true end
    end
    return list
end
