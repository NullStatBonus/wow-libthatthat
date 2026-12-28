-- A change for all compatible addons in the Theme tab of one addon reaches every addon at once.
local ct=...
for _,name in ipairs({"AttuneEndgame","CheckThat","ClosestVendor","DontDoThat","KeepThat","MissedThat","SellThat"}) do ct.test(name.." changes the theme of every addon",function(ctx)
    local ns=ctx.ns
    local P=ns.player
    local addon=P.addon(name)
    if not addon then return end
    UIParent:SetSize(1920,1080)
    local window=P.settings(ctx,addon)
    local function views()
        local themes={}
        for _,t in ipairs(LTTRecord.themes) do if t.options.id and t.options.saved then themes[t.options.id]=t.view end end
        return themes
    end
    local function every(what,theme,opacity,own)
        local list,themes={},views()
        for _,a in ipairs(ns.addons) do
            local t=themes[a.name]
            local want=a.name==own and "classic" or theme
            if not t then list[#list+1]=a.name.." does not join before the player opens it"
            else
                local look=t.Style().look or {}
                if t.Selected()~=want then list[#list+1]=a.name.." shows "..tostring(t.Selected()) end
                if (look.opacity or 1)~=(a.name==own and 1 or opacity) then list[#list+1]=a.name.." has opacity "..tostring(look.opacity) end
            end
        end
        if #list>0 then error(what..": "..table.concat(list,", "),0) end
    end
    -- What the player sees, not what the addon saved.
    local function tint()
        for _,r in ipairs({window:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:GetText()==addon.title then
                local red,green,blue=r:GetTextColor()
                return ("%.2f %.2f %.2f"):format(red,green,blue)
            end
        end
        error(name.." has no title",0)
    end
    local classic=tint()
    P.press(ctx,window,"All compatible addons")
    every("before a change","classic",1)
    P.press(ctx,window,"Frostguard")
    every("after a theme","frostguard",1)
    ctx.ok(tint()~=classic,"the window has the color of the theme")
    assert(views()[name].SetLook({opacity=.5}));ctx.advance(1)
    every("after an opacity","frostguard",.5)
    -- The addon goes back to its own theme, and the others keep the shared one, also after a reload.
    P.tick(ctx,window,"Use its own theme",true)
    every("after its own theme","frostguard",.5,name)
    ctx.eq(tint(),classic)
    ctx.reload();ctx.advance(6)
    every("after a reload","frostguard",.5,name)
end) end
