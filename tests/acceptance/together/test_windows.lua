-- The windows of each addon have the same glyphs in the same places.
local ct=...
for _,name in ipairs({"AttuneEndgame","CheckThat","ClosestVendor","DontDoThat","KeepThat","MissedThat","SellThat"}) do ct.test(name.." follows the window standard",function(ctx)
    local P=ctx.ns.player
    local addon=P.addon(name)
    if not addon then return end
    UIParent:SetSize(1920,1080)
    ctx.advance(6);P.calm(ctx)
    local before,new,list,seen=ctx.ns.roots(),0,{},{}
    for _,command in ipairs({addon.open,addon.settings,unpack(addon.windows or {})}) do
        ctx.slash(command);ctx.advance(1);P.calm(ctx)
        -- The next command can close this window again, so look now.
        for f in pairs(ctx.ns.roots()) do if not before[f] then
            new=new+1
            ctx.ns.windows(f,function(where,why)
                local text=where.." "..why
                if not seen[text] then seen[text]=true;list[#list+1]=text end
            end)
        end end
    end
    ctx.ok(new>0,"it opens a window")
    table.sort(list)
    if #list>0 then error(#list.." differences\n"..table.concat(list,"\n"),0) end
end) end
