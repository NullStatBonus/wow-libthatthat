-- Every settings page of every addon follows docs/SETTINGS-STANDARD.md. Standard.lua has the rules.
local ct=...
local function calm(ctx)
    -- A first question of an addon can cover the settings.
    for _=1,6 do
        local pressed
        local function walk(f)
            for _,c in ipairs({f:GetChildren()}) do if not pressed and c:IsVisible() then
                if c:GetObjectType()=="Button" then for _,r in ipairs({c:GetRegions()}) do
                    if r:GetObjectType()=="FontString" and (r:GetText()=="Not now" or r:GetText()=="Cancel") then c:Click() pressed=true return end
                end end
                walk(c)
            end end
        end
        walk(UIParent)
        if not pressed then return end
        ctx.advance(.5)
    end
end
for _,name in ipairs({"AttuneEndgame","CheckThat","ClosestVendor","DontDoThat","KeepThat","MissedThat","SellThat"}) do ct.test(name.." follows the settings standard",function(ctx)
    local ns=ctx.ns
    local addon
    for _,a in ipairs(ns.addons) do if a.name==name then addon=a end end
    if not addon then return end
    UIParent:SetSize(1920,1080)
    ctx.advance(6)
    calm(ctx)
    ctx.slash(addon.settings)
    ctx.advance(1)
    calm(ctx)
    local list,seen={},{}
    local ok,problem=pcall(ns.standard,ctx,addon,function(where,why)
        local t=where.." "..why
        if not seen[t] then seen[t]=true;list[#list+1]=t end
    end)
    if not ok then list[#list+1]="The check stopped: "..tostring(problem) end
    if #list>0 then error(#list.." differences\n"..table.concat(list,"\n"),0) end
end) end
