local ct=...
local function sample(ctx)
    ctx.slash("/lttux")
    local ux=ctx.ns.UX
    ux.Select("Items")
    return ux
end
ct.test("protection is first in both registration orders and on comparison rebuild",function(ctx)
    local ux=sample(ctx)
    local current=ux.adviceCases[1]
    for _,reverse in ipairs({false,true}) do
        current=ux.adviceCases[1]
        local tips=ux.lib.NewTooltipSections()
        local available=true
        local function snapshot() return current,available end
        local kt,st=ux.Advice(tips,snapshot,reverse)
        local function tooltip()
            local t={}
            function t:AddLine(line) self.lines[#self.lines+1]=line end
            function t:show(shift)
                self.lines={"|Hitem:"..current.id.."|h["..current.name.."]|h × "..current.count}
                tips.Render(self,current.id,shift)
                return table.concat(self.lines,"/")
            end
            return t
        end
        local main,compare=tooltip(),tooltip()
        local native="|Hitem:12360|h[Arcanite Bar]|h × 8"
        local basic=native.."/KeepThat · Keep · Blacksmithing/SellThat/Excluded from sale."
        for _,t in ipairs({main,compare}) do
            ctx.eq(t:show(false),basic)
            ctx.eq(t:show(true),native.."/KeepThat · Keep · Blacksmithing/8 in bags. Bank unknown./SellThat/Excluded from sale.")
            ctx.eq(t:show(false),basic)
        end
        local later
        local remove=tips.Register("Fixture","reply",30,function(_,_,reply)later=reply end)
        main:show(true)
        local stale=later
        current=ux.adviceCases[2]
        local valid=main:show(true)
        stale({heading="stale stock"})
        ctx.eq(table.concat(main.lines,"/"),valid)
        local cloth="|Hitem:14047|h[Runecloth]|h × 5"
        ctx.eq(main:show(false),cloth.."/SellThat/Estimated profit +1s 20c for 5.")
        assert(valid:find("Estimated profit +1s 20c for 5.",1,true))
        assert(valid:find("Cost 80c total. Proceeds 2s total. Quote 2 min ago.",1,true))
        assert(not valid:find("KeepThat") and not valid:find("Bank"))
        remove()
        local unsure="/SellThat/Protection unknown. Check the item before selling."
        available=false
        ctx.eq(main:show(true),cloth..unsure)
        current=ux.adviceCases[1]
        ctx.eq(main:show(false),native..unsure)
        available=true
        current={id=14047,enabled=true,keep=false,name="Runecloth",count=5}
        ctx.eq(main:show(true),cloth.."/SellThat/Price unknown.")
        current.stale,current.quote=true,true
        ctx.eq(main:show(true),cloth.."/SellThat/Quote 2 h old. Refresh before selling.")
        current=ux.adviceCases[4]
        ctx.eq(main:show(false),native.."/KeepThat · Keep · Blacksmithing/SellThat/KeepThat integration off. Review Settings.")
        kt()
        ctx.eq(main:show(false),native.."/SellThat/KeepThat integration off. Review Settings.")
        current=ux.adviceCases[3]
        ctx.eq(main:show(true),native.."/SellThat/Protection unknown. Check the item before selling.")
        st()
        ctx.eq(main:show(false),native)
        current=ux.adviceCases[1]
        kt,st=ux.Advice(tips,snapshot,reverse)
        st()
        ctx.eq(main:show(false),native.."/KeepThat · Keep · Blacksmithing")
        kt()
    end
    ctx.eq(#ctx.sent(),0)
end)
ct.test("sample detaches when the bag slot changes or the page closes",function(ctx)
    local ux=sample(ctx)
    ctx.mock(ct.client=="forever" and "C_Item.GetItemInfo" or "GetItemInfo",
        {returns={"Arcanite Bar","item:12360",2,60,1,"Trade Goods","Metal",20,"",134459,0}})
    local b=ux.itemButton
    local function enter()
        b:GetScript("OnEnter")(b)
        assert(GameTooltip:IsOwned(b))
    end
    enter()
    local count=GameTooltip:NumLines()
    local function check(extra)
        ctx.eq(GameTooltip:NumLines(),count+extra)
        ctx.eq(b.label:GetText(),"Arcanite Bar × 8")
        ctx.eq(_G["GameTooltipTextLeft"..(count+extra)]:GetText(),"Excluded from sale.")
        assert(GameTooltip:IsOwned(b))
    end
    check(0);ctx.modifier("shift",true);check(1);ctx.modifier("shift",false);check(0)
    b:GetScript("OnLeave")(b)
    local tips=ux.lib.ItemTooltips
    local modern=tips.AttachWithShift
    tips.AttachWithShift=nil
    enter();ctx.modifier("shift",true);check(0)
    b:GetScript("OnLeave")(b)
    enter();check(1)
    tips.AttachWithShift=modern
    ux.pages.Items.form.rows[2].buttons[2]:Click()
    assert(not GameTooltip:IsShown())
    enter()
    ux.Select("Merchant")
    assert(not GameTooltip:IsShown())
end)
