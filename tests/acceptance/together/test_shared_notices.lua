-- The player uses the Notices tab of each addon and looks at the notices on the screen.
local ct=...
for _,name in ipairs({"AttuneEndgame","CheckThat","ClosestVendor","DontDoThat","KeepThat","MissedThat","SellThat"}) do ct.test(name.." shows its notices like the others",function(ctx)
    local P=ctx.ns.player
    local addon=P.addon(name)
    if not addon then return end
    UIParent:SetSize(1920,1080)
    local window,host=P.settings(ctx,addon)
    if addon.notices==false then return ctx.eq(LTTRecord.notices[name],nil,"it sends notices, so addons.json must say so") end
    local desk=assert(LibStub("LibThatThat-1.0").NoticeSettings("TogetherCheck",{saved={}}))
    local function quiet() ctx.advance(15);ctx.eq(#P.notices(),0,"every notice leaves the screen") end
    local function seen(place,why)
        local list=P.notices()
        assert(#list>0,why..": no notice")
        P.checkNotices(list)
        for _,n in ipairs(list) do ctx.eq(n.place,place,why) end
        return list
    end
    quiet()
    P.press(ctx,window,"Notices")
    -- Its own sample.
    LTTRecord.played=0
    P.press(ctx,window,"Show sample");seen("shared","Show sample")
    ctx.ok(LTTRecord.played<=1,"one sound at most, not "..LTTRecord.played)
    quiet()
    -- The sample that another addon asks for, such as MissedThat.
    assert(desk.SampleAddon(name));ctx.advance(.5)
    local other=seen("shared","a sample from another addon")
    ctx.eq(ctx.ns.art(other[1].icon),ctx.ns.art(host.icon),"the icon of the addon")
    quiet()
    -- Its own group and back. A temporary source has no group.
    if not LTTRecord.notices[name].options.temporary then
        P.tick(ctx,window,"Show in its own group",true)
        assert(desk.SampleAddon(name));ctx.advance(.5);seen("own:"..name,"its own group");quiet()
        P.tick(ctx,window,"Show in its own group",false)
        assert(desk.SampleAddon(name));ctx.advance(.5);seen("shared","back in the stack");quiet()
    end
    -- Muted, also after a reload.
    P.tick(ctx,window,"Mute",true)
    ctx.eq(select(2,desk.SampleAddon(name)),"muted")
    ctx.reload()
    window=P.settings(ctx,addon)
    P.press(ctx,window,"Notices")
    desk=assert(LibStub("LibThatThat-1.0").NoticeSettings("TogetherCheck",{saved={}}))
    ctx.eq(select(2,desk.SampleAddon(name)),"muted","still muted after a reload")
    P.tick(ctx,window,"Mute",false)
    assert(desk.SampleAddon(name));ctx.advance(.5);seen("shared","not muted")
end) end
