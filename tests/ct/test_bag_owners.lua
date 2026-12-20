local ct=...
local function tint(parent)
    for _,r in ipairs({parent:GetRegions()}) do
        if r.GetBlendMode and r:IsShown() and r:GetBlendMode()=="ADD" then return r end
    end
end

ct.test("UX25 a cue previews an isolated mark, restores it on show and clears it on reuse",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(340,260)
    p:SetPoint("CENTER")
    local item={id="bar",icon=134459,title="Arcanite Bar × 20",badge="Keep · Blacksmithing",
        overlay={opacity=.65,color={.8,.4,1},blend="ADD"}}
    local seen
    local cue=assert(lib.NewItemCue(p,{select=function(id)seen=id end}))
    local demo=assert(lib.NewItemCue(p,{}))
    assert(cue.Bind(item,300))
    local original=assert(tint(cue.frame),"missing tint")
    ctx.eq(original:GetWidth(),34)
    ctx.eq(original:GetHeight(),34)
    ctx.eq(cue.badge:GetText(),item.badge)
    local count
    for _,n in ipairs({1,.15,0,.65}) do
        assert(demo.Bind({id="demo",icon=item.icon,title="Practice",badge="Sample",
            overlay={opacity=n,color=item.overlay.color,blend="ADD"}},300))
        local mark=tint(demo.frame)
        ctx.eq(not not mark,n>0)
        if mark then ctx.ok(math.abs(mark:GetAlpha()-n)<1/255) end
        ctx.ok(math.abs(original:GetAlpha()-.65)<1/255)
        count=count or select("#",demo.frame:GetRegions())
        ctx.eq(select("#",demo.frame:GetRegions()),count)
    end
    cue.frame:Hide()
    ctx.ok(not tint(cue.frame))
    cue.frame:Show()
    ctx.eq(tint(cue.frame),original)
    local bad={id="bad",icon=item.icon,title="Bad",badge="Bad",overlay={opacity=2,color={1,.5,0}}}
    local ok,why=cue.Bind(bad,300)
    ctx.eq(ok,nil);ctx.eq(why,"decoration")
    ctx.eq(tint(cue.frame),original)
    ctx.click(cue.frame)
    ctx.eq(seen,"bar")
    assert(cue.Bind({id="leaf",icon=133939,title="Peacebloom × 4",badge="Vendor price"},300))
    ctx.ok(not tint(cue.frame))
    ctx.ok(tint(demo.frame))
    p:Hide()
end)

ct.test("UX25 delayed price can refresh its owned preview only once and only for the current target",function(ctx)
    local registry=LibStub("LibThatThat-1.0").NewTooltipSections()
    local current,answer,count=12360,nil,0
    local tip={lines={}}
    function tip:AddLine(s)self.lines[#self.lines+1]=s end
    -- Alphabetical order and registration order both favor the price provider.
    registry.Register("Auction","price",20,function(_,_,reply)answer=reply end)
    registry.Register("Materials","keep",10,function(id)
        if id==12360 then return {heading="Keep",rows={{label="Bank unknown",shift=true}}} end
    end)
    local function paint(shift)
        tip.lines={}
        registry.Render(tip,current,shift,function(redraw)
            count=count+1
            tip.lines={}
            redraw()
        end)
    end
    paint(false)
    local old=answer
    current=2447
    paint(false)
    local leaf=answer
    current=12360
    paint(true)
    old({heading="First quote"})
    leaf({heading="Peacebloom"})
    ctx.eq(count,0)
    ctx.eq(table.concat(tip.lines," / "),"Keep / Bank unknown")
    answer({heading="Excluded"})
    answer({heading="Duplicate"})
    ctx.eq(table.concat(tip.lines," / "),"Keep / Bank unknown / Excluded")
    ctx.eq(count,1)
    paint(false)
    registry.Clear(tip)
    answer({heading="Too late"})
    ctx.eq(count,1)
end)

ct.test("UX25 missing overlay icon and disabled choices cannot activate a replacement",function(ctx)
    local count=0
    local function choose()count=count+1 end
    local v=assert(LibStub("LibThatThat-1.0").NewItemCue(UIParent,{select=choose,run=choose}))
    local item={id="bar",icon=134459,title="Bar",badge="Protected",disabledReason="Locked",
        actions={{id="sell",title="Sell"}},overlay={color={1,0,0},opacity=.5}}
    assert(v.Bind(item,240))
    ctx.eq(v.Bind({title="Invalid",id="bad",icon="",overlay=item.overlay,badge="Off"},240),nil)
    ctx.click(v.frame)
    v.frame:GetScript("OnClick")(v.frame,"RightButton")
    ctx.ok(not v.menu.frame:IsVisible())
    ctx.eq(count,0)
end)
