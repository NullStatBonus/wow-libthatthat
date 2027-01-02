local ct=...
local function library() return LibStub("LibThatThat-1.0") end

ct.test("pooled tint depth is independent of badge, border, host and other owners",function(ctx)
    local lib=library()
    local button=CreateFrame("Button",nil,UIParent)
    local icon=button:CreateTexture(nil,"BORDER")
    icon:SetTexture(134459)
    icon:SetSize(36,36)
    local host=CreateFrame("Frame",nil,button)
    local count=host:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    count:SetText("12")
    local opts={color={1,.8,0},opacity=.15,blend="ADD",border=true}
    for _,case in ipairs({{button,"ARTWORK"},{host,"BACKGROUND"}}) do
        local parent,layer=unpack(case)
        local a=assert(lib.NewIconOverlay(icon,{parent=parent,tintLayer=layer,tintSublevel=1}))
        local b=assert(lib.NewIconOverlay(icon,{parent=parent,tintLayer="BORDER",tintSublevel=-2}))
        local size=select("#",parent:GetRegions())
        for _,opacity in ipairs({0,.15,.65,1}) do
            opts.opacity=opacity
            assert(a.Update(opts))
            assert(b.Update(opts))
            local found={}
            for _,r in ipairs({parent:GetRegions()}) do
                if r.GetBlendMode and r~=icon then
                    local name,level=r:GetDrawLayer()
                    local key=name..level
                    found[key]=(found[key] or 0)+1
                    if name==layer then
                        ctx.eq(r:IsShown(),opacity>0)
                        if opacity>0 then
                            ctx.eq(r:GetBlendMode(),"ADD")
                            assert(math.abs(r:GetAlpha()-opacity)<1/255)
                        end
                    end
                end
            end
            ctx.eq(found[layer.."1"],1)
            ctx.eq(found["BORDER-2"],1)
            ctx.eq(found["OVERLAY1"],10)
            ctx.eq(count:GetText(),"12")
        end
        a.Release()
        local nextOwner=assert(lib.NewIconOverlay(icon,{parent=parent}))
        assert(nextOwner.Update(opts))
        ctx.eq(select("#",parent:GetRegions()),size)
        for _,region in ipairs({parent:GetRegions()}) do
            if region~=icon then assert(region:GetDrawLayer()~=layer) end
        end
        ctx.eq(a.Update(opts),nil)
        nextOwner.Release()
        b.Release()
    end
    for _,invalid in ipairs({{tintLayer="wrong"},{tintSublevel=8},{tintSublevel=-9},{tintSublevel=.2}}) do
        ctx.eq(lib.NewIconOverlay(icon,invalid),nil)
    end
end)

for _,reverse in ipairs({false,true}) do
    ct.test("stationary native tooltip preserves two owners, reverse="..tostring(reverse),function(ctx)
        local tips=library().ItemTooltips
        local tip=GameTooltip
        ctx.mock(ct.client=="forever" and "C_Item.GetItemInfo" or "GetItemInfo",
            {returns={"Arcanite Bar","item:12360",2,60,1,"Trade Goods","Metal",20,"",134459,0}})
        local requests,calls=0,0
        local function refresh(frame,id)
            requests=requests+1
            frame:SetHyperlink("item:"..id)
            return true
        end
        local function stock(id)
            calls=calls+1
            return {heading="KeepThat",rows={{label="Stock",value="12",shift=true},
                {label="Recipe",value="Arcanite",shift=true}}}
        end
        local function price()return {heading="SellThat"}end
        local function add(owner,provider)
            tips.Register(owner,"demo",1,provider)
            return assert(tips.AttachWithShift(tip,refresh))
        end
        local a=reverse and add("SellThat",price) or add("KeepThat",stock)
        local b=reverse and add("KeepThat",stock) or add("SellThat",price)
        tip:SetOwner(UIParent,"ANCHOR_NONE")
        tip:SetHyperlink("item:12360")
        tip:Show()
        local start=tip:NumLines()
        local function check(shift,n)
            ctx.eq(calls,n)
            ctx.eq(tip:NumLines(),start+(shift and 2 or 0))
            ctx.eq(_G["GameTooltipTextLeft"..(start-1)]:GetText(),"KeepThat")
            ctx.eq(_G["GameTooltipTextLeft"..tip:NumLines()]:GetText(),"SellThat")
            ctx.eq(tip:GetOwner(),UIParent)
        end
        check(false,1)
        ctx.modifier("shift",true)
        check(true,2)
        ctx.fire("MODIFIER_STATE_CHANGED","LSHIFT",1)
        ctx.modifier("ctrl",true)
        check(true,2)
        a();a()
        ctx.modifier("shift",false)
        check(false,3)
        b()
        ctx.modifier("shift",true)
        check(false,3)
        tip:Hide()
    end)
end

ct.test("coordinated Shift changes ignore stale replies and unsupported targets",function(ctx)
    local tips=library().ItemTooltips
    local post
    TooltipDataProcessor={AddTooltipPostCall=function(_,fn)post=fn end}
    Enum.TooltipDataType={Item=1}
    local tip={hooks={},lines=0,refreshes=0,visible=true}
    function tip:IsShown()return self.visible end
    function tip:IsForbidden()return self.forbidden end
    function tip:HookScript(key,fn)assert(not self.hooks[key]);self.hooks[key]=fn end
    function tip:HasScript()return true end
    function tip:AddLine()self.lines=self.lines+1 end
    function tip:RefreshData()
        self.refreshes=self.refreshes+1
        self.hooks.OnTooltipCleared()
        post(self,{id=12360})
        post(self,{id=12360})
    end
    local late
    tips.Register("Owner","async",1,function(_,_,reply)late=reply end)
    local detach=assert(tips.AttachWithShift(tip))
    post(tip,{id=12360})
    local first=late
    local down=false
    IsShiftKeyDown=function()return down end
    local function press(key,state,effective)
        down=effective
        ctx.fire("MODIFIER_STATE_CHANGED",key,state)
    end
    press("RSHIFT",1,true)
    press("LSHIFT",1,true)
    press("RSHIFT",0,true)
    ctx.eq(tip.refreshes,1)
    press("LSHIFT",0,false)
    ctx.eq(tip.refreshes,2)
    first({heading="Old"})
    ctx.eq(tip.lines,0)
    local pending=late
    local refresh=tip.RefreshData
    tip.RefreshData=nil
    press("RSHIFT",1,true)
    pending({heading="Stale"})
    ctx.eq(tip.lines,0)
    tip.RefreshData=refresh
    tip.forbidden=true
    press("RSHIFT",0,false)
    tip.forbidden=false
    tip.visible=false
    press("LSHIFT",1,true)
    tip.visible=true
    tip.hooks.OnTooltipCleared()
    press("LSHIFT",0,false)
    ctx.eq(tip.refreshes,2)
    detach()
end)

ct.test("native comparison rebuild and chat links refresh once per Shift transition",function(ctx)
    local tips=library().ItemTooltips
    local post
    TooltipDataProcessor={AddTooltipPostCall=function(_,fn)post=fn end}
    Enum.TooltipDataType={Item=1}
    local function frame()
        local tip={hooks={},refreshes=0}
        function tip:HasScript()return true end
        function tip:HookScript(k,fn)self.hooks[k]=fn end
        function tip:IsShown()return true end
        function tip:RefreshData()
            self.refreshes=self.refreshes+1
            self.hooks.OnTooltipCleared()
            post(self,{id=12360})
            if self.comparison then self.comparison:RefreshData() end
        end
        return tip
    end
    local main,link,comparison=frame(),frame(),frame()
    GameTooltip=main
    main.comparison=comparison
    local detach={}
    for _,tip in ipairs({main,link,comparison}) do
        detach[tip]=assert(tips.AttachWithShift(tip))
        post(tip,{id=12360})
    end
    for i=1,6 do
        ctx.modifier("shift",i%2==1)
        for tip in pairs(detach) do ctx.eq(tip.refreshes,i) end
    end
    for _,remove in pairs(detach) do remove() end
end)

ct.test("deferred protected marks are applied only after a fresh host update",function(ctx)
    local button=CreateFrame("Button",nil,UIParent)
    button.IsProtected=function()return true end
    local lib=library()
    local mark=lib.NewIconOverlay(button,{tintLayer="ARTWORK"})
    local opts={color={1,1,0},opacity=1,description="Old"}
    assert(mark.Update(opts))
    ctx.combat(true)
    local _,why=mark.Update(opts)
    ctx.eq(why,"combat")
    ctx.eq(mark.description,"Old")
    opts.description="Current"
    ctx.eq(select(2,mark.Update(opts)),"combat")
    ctx.eq(mark.description,nil,"a reused button keeps the old mark")
    local _,blocked=lib.NewIconOverlay(button)
    ctx.eq(blocked,"combat")
    ctx.combat(false)
    ctx.eq(mark.description,nil)
    assert(mark.Update(opts))
    ctx.eq(mark.description,"Current")
    mark.Release()
end)
