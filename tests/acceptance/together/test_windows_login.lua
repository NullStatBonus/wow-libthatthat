-- What shows at login, such as a tracker, follows docs/WINDOWS-STANDARD.md too.
local ct=...
local function report(ctx,roots)
    local list={}
    for f in pairs(roots) do
        if f:IsVisible() then ctx.ns.windows(f,function(where,why) list[#list+1]=where.." "..why end) end
    end
    table.sort(list)
    if #list>0 then error(#list.." differences\n"..table.concat(list,"\n"),0) end
end
ct.test("the windows that show at login follow the window standard",function(ctx)
    UIParent:SetSize(1920,1080)
    ctx.advance(6);ctx.ns.player.calm(ctx)
    report(ctx,ctx.ns.roots())
end)
