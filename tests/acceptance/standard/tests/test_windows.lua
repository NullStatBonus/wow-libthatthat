-- The window check must find each planted fault, and nothing in a window that follows the standard.
local ct=...
local function run(ctx,change)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1920,1080)
    local w=assert(lib.NewWindow({title="Fixture",render=function() return 20 end,controls={settings=function() end,more=function() end}}))
    w.Open();ctx.advance(.2)
    local function add(text,art)
        local b=CreateFrame("Button",nil,w.frame);b:SetSize(24,24);b:SetPoint("CENTER")
        if text then local t=b:CreateFontString(nil,"ARTWORK","GameFontNormal");t:SetPoint("CENTER");t:SetText(text) end
        if art then local t=b:CreateTexture(nil,"ARTWORK");t:SetAllPoints();t:SetTexture(art) end
    end
    if change then change(w.controls.buttons,add,w) end
    ctx.advance(.1)
    local list={}
    ctx.ns.windows(w.frame,function(where,why) list[#list+1]=where.." "..why end)
    return table.concat(list," ; ")
end
ct.test("windows/no difference in a window that follows it",function(ctx) ctx.eq(run(ctx),"") end)
for _,f in ipairs({
    {"own gear","draws its own gear",function(_,add) add(nil,"Interface\\Icons\\Trade_Engineering") end},
    {"other gear","draws its own gear",function(_,add) add(nil,"Interface/Buttons/UI-OptionsButton") end},
    {"typed arrow","types > on a button and has no glyph",function(_,add) add(">") end},
    {"typed close","types × on a button and has no glyph",function(_,add) add("×") end},
    {"moved gear","has settings at 40, 4 and not at 32, 4 from the top right",function(b) b.settings:ClearAllPoints();b.settings:SetPoint("TOPRIGHT",-40,-4) end},
    {"moved close","has close at 11, 11 and not at 4, 4 from the top right",function(_,_,w) w.close:ClearAllPoints();w.close:SetPoint("TOPRIGHT",-11,-11) end},
    {"gap after a hidden gear","has more at 60, 4 and not at 32, 4 from the top right",function(b) b.settings:Hide() end},
    {"other size","in another size",function(b) b.more:SetSize(20,24) end},
}) do ct.test("windows/finds "..f[1],function(ctx)
    local found=run(ctx,f[3])
    if not found:find(f[2],1,true) then error(f[1].." not found: "..found,0) end
end) end
