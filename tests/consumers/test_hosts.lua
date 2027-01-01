local ct=...
-- Use the pinned KeepThat provider callbacks with synthetic buttons. Substitute
-- only the host drawing boundary, never edit the staged integration sources.
local function bags(ctx,ns,lib)
    local original=ns.Overlay
    local slot=CreateFrame("Button",nil,UIParent)
    local later=CreateFrame("Button",nil,UIParent)
    slot.icon=slot:CreateTexture(nil,"BORDER")
    slot.icon:SetSize(36,36)
    slot.icon:SetTexture(134459)
    local textHost=CreateFrame("Frame",nil,slot)
    textHost:SetAllPoints(slot)
    slot._textOverlay=textHost
    local count=textHost:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    count:SetText("12")
    local marks={}
    local calls=0
    local function hide(button)
        ctx.eq(button,slot)
        for _,mark in pairs(marks) do mark.Clear() end
    end
    ns.Overlay={Hide=hide,Apply=function(button,id,location,host,owner)
        assert(button==slot or button==later)
        ctx.eq(host,owner=="ellesmereui" and textHost or nil)
        local parent=host or button
        local layer=host and "BACKGROUND" or "ARTWORK"
        local mark=marks[parent]
        if not mark then
            mark=assert(lib.NewIconOverlay(host or button.icon,{parent=parent,tintLayer=layer,tintSublevel=1}))
            marks[parent]=mark
        end
        if id==12360 then
            assert(mark.Update({color={1,.75,0},opacity=.15,blend="ADD"}))
        else mark.Clear() end
        local shown=0
        for _,region in ipairs({parent:GetRegions()}) do
            local draw,depth=region:GetDrawLayer()
            if draw==layer and depth==1 and region:IsShown() then shown=shown+1 end
        end
        ctx.eq(shown,id==12360 and 1 or 0,owner)
        ctx.eq(count:GetText(),"12")
        calls=calls+1
    end}
    local adapter=ns.Adapter
    local hook,read=adapter.HookBlizzardBags,adapter.ContainerItemID
    local paint,item
    adapter.HookBlizzardBags=function(fn)paint=fn;return {"fixture"}end
    adapter.ContainerItemID=function()return item end
    ns.Blizzard.Start({guard=function(fn)return fn end})
    for _,id in ipairs({12360,14047,12360,false}) do
        item=id or nil
        paint(slot,0,1)
    end
    adapter.HookBlizzardBags,adapter.ContainerItemID=hook,read
    ctx.eq(calls,4)
    if ct.client=="forever" then
        local bank=CreateFrame("Frame","Baganator_SingleViewBankViewFrame1",UIParent)
        local context={guard=function(fn)return fn end}
        local adopt,paintEUI,inventory,bankPaint=nil,nil,0,0
        local function details(self,id) self.BGR={itemID=id} end
        local mixin={SetItemDetails=details}
        slot.SetItemDetails,later.SetItemDetails=details,details
        slot.BGR={itemID=12360}
        later.icon=later:CreateTexture(nil,"BORDER")
        later.icon:SetTexture(134459)
        later.icon:SetSize(36,36)
        local saved={}
        local function provide(key,value)
            saved[#saved+1]={key,_G[key]}
            _G[key]=value
        end
        provide("BaganatorClassicLiveContainerItemButtonMixin",mixin)
        provide("Baganator",{API={Skins={
            RegisterListener=function(fn)adopt=fn end,
            GetAllFrames=function()return {{regionType="ItemButton",region=slot}} end}}})
        provide("Bagnon",{ContainerItem={Update=function()end}})
        provide("EUI_Bags",{
            RegisterItemOverlayIcon=function(_,fn)paintEUI=fn end,
            UnregisterItemOverlayIcon=function()paintEUI=nil end,
            RefreshInventory=function()inventory=inventory+1 end})
        provide("EUI_BankFrame",{RefreshBank=function()bankPaint=bankPaint+1 end})
        local hookMethod=adapter.HookMethod
        adapter.HookMethod=function(target,key,fn)
            if target==mixin then return false end -- frozen Baganator mixin
            local base=target[key]
            target[key]=function(...)base(...);fn(...)end
            return true
        end
        assert(ns.Baganator.Detect() and ns.Bagnon.Detect() and ns.EllesmereUI.Detect())
        ns.Baganator.Start(context)
        ctx.eq(calls,5)
        adopt({regionType="ItemButton",region=later})
        adopt({regionType="ItemButton",region=later})
        ctx.eq(calls,6)
        ns.Bagnon.Start(context)
        ns.EllesmereUI.Start(context)
        ns.EllesmereUI.Repaint()
        ctx.eq(inventory,1)
        ctx.eq(bankPaint,1)
        for _,id in ipairs({12360,14047,12360,false}) do
            item=id or nil
            slot:SetItemDetails(item)
            later:SetParent(bank)
            later:SetItemDetails(item)
            slot.info,slot.bag={itemID=item},0
            Bagnon.ContainerItem.Update(slot)
            paintEUI(slot,{info=slot.info,bag=0,slot=1})
            paintEUI(slot,{info=slot.info,bag=-1,slot=1})
        end
        paintEUI(slot,{bag=0,slot=0})
        ns.EllesmereUI.Stop()
        ctx.eq(paintEUI,nil)
        ctx.eq(calls,26)
        adapter.HookMethod=hookMethod
        for _,pair in ipairs(saved) do _G[pair[1]]=pair[2] end
    end
    for _,mark in pairs(marks) do mark.Release() end
    ns.Overlay=original
end

ct.test("real host instances survive mixed loading", {checkThat="missing"},function(ctx)
    local expected=ctx.ns.expected
    local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
    ctx.eq(#LTTLoadTrace,#expected)
    local winner=0
    for i,host in ipairs(LTTLoadTrace) do
        local name,pin=unpack(expected[i])
        winner=math.max(winner,pin)
        ctx.eq(host.name,name,"actual load order")
        ctx.eq(host.minor,winner)
        ctx.eq(host.ns.LibThatThatPins[1].minor,pin)
        ctx.eq(host.lib==lib,true)
        ctx.eq(host.settings.content.about:IsVisible(),true)
        assert(host.settings.Select("home"))
        ctx.eq(host.settings.content.about:IsVisible(),false)
        ctx.eq(host.settings.content.home:IsVisible(),true)
        host.accept({1,0,0})
        ctx.eq(host.color[1],1)
        host.picker.frame:Hide()
        host.accept({0,1,0})
        ctx.eq(host.color[1],1)
        host.menu.control:Click()
        host.menu.menu.buttons[2]:Click()
        ctx.eq(host.choice,"b")
        if host.scroll then
            ctx.eq(host.scroll.frame:GetVerticalScroll(),123)
            assert(host.drawer.Open("old","Before upgrade"))
            host.drawer.Close()
            ctx.eq(host.drawer.frame:IsVisible(),false)
        end
        host.row.slider:SetValue(120)
        ctx.eq(host.value,120)
        ctx.eq(host.writes,1)
        assert(host.report():find("LibThatThat-1.0 embedded="..pin.." active="..minor,1,true))
        if name=="KeepThat" and minor>=11 then bags(ctx,host.ns,lib) end
        if minor>=12 then
            ctx.eq(host.call("FormatChatLine",name,"Ready"),"|cff8ee6c2["..name.."]|r Ready")
            local log=assert(host.call("NewLogger",{addon=name,entries={}}))
            assert(log.Info("Load","Ready"))
            ctx.eq(log.Lines()[1]:sub(10),"["..name.."] [INFO] [Load] Ready")
        else
            ctx.eq(lib.FormatChatLine,nil)
            ctx.eq(lib.NewLogger,nil)
        end
        if minor>=14 then
            -- Re-resolve through the original host after a later embed wins.
            local report=assert(host.call("NewWindow",{title=name,render=function()return 60 end,
                actions={{title="Close",run=function()end},{title="Review",primary=true,run=function()end}}}))
            report.Open()
            ctx.eq(report.buttons[1].buttonStyle,"steel")
            ctx.eq(report.buttons[2].buttonStyle,"gold")
            assert(report.FocusAction(2))
            report.Close()
            ctx.eq(report.buttons[2].focusRing[1]:IsShown(),false)
        end
        if minor>=15 then
            local progress=assert(host.call("NewProgress",UIParent))
            assert(progress.Render(120,"Scan",1,2))
            ctx.eq(progress.fill:GetWidth(),60)
            progress.Clear()
        end
        ctx.eq(type(lib.NewProfilesPage)=="function",minor>=16)
        -- Only the current embed has LTTProvider. The older fixtures replace the library file alone.
        if pin==22 and name~="ClosestVendor" then
            assert(host.ns.LTTProvider(16,"NewProfilesPage","NewProgress","NewList","NewMultiline","SetButtonStyle","FormatChatLine","NewLogger","NewForm","VersionReport"))
            local report=lib.VersionReport(host.ns.LibThatThatPins)
            assert(report:find("activeSource=unknown",1,true))
            for _,row in ipairs(lib.LibraryVersions(host.ns.LibThatThatPins)) do
                ctx.eq(row.status,"matching",row.major)
            end
        end
        if name=="SellThat" and minor>=9 then
            local build=host.ns.Libraries.Widget
            local button=assert(build("NewControl","Resize SetText Focus SetDisabled",UIParent,
                {kind="button",title="Apply",run=function()end}))
            assert(button.Resize(110,22))
            assert(button.SetText("Save"))
            assert(button.Focus())
            button.SetDisabled("Locked")
            ctx.eq(button.Focus(),nil)
            local money=assert(build("NewControl","Focus",UIParent,
                {kind="money",get=function()return 12300 end,set=function()end}))
            for _,key in ipairs({"gold","silver","copper"}) do assert(money.Focus(key)) end
            money.Clear()
        end
        if name=="KeepThat" and minor>=8 then
            local ns=host.ns
            local args=ns.Options.Tree().args.appearance.args
            local fields={color=false}
            for key,id in pairs({scale="scale",text="textOpacity",icon="iconOpacity",background="backgroundOpacity"}) do
                local a=args[id]
                fields[key]={exact=minor>=9,min=a.min,max=a.max,step=a.step,get=a.get,
                    disabled=function()return a.disabled() and "Disabled" end,
                    set=function(v)a.set(nil,v) end}
            end
            local function unexpected()error("missing field binding")end
            local editor=assert(lib.NewAppearanceEditor(UIParent,{move=false,resetPosition=false,
                fields=fields,get=unexpected,set=unexpected}))
            local profile=ns.addon.db.profile
            profile.toast=false;editor.Refresh(320)
            ctx.eq(editor.rows.scale.slider:IsEnabled(),false)
            profile.toast=true;editor.Refresh()
            for _,value in ipairs({50,200,100}) do
                editor.rows.scale.slider:SetValue(value)
                ctx.eq(args.scale.get(),value)
            end
            if minor>=9 then
                local row=editor.rows.scale
                assert(row.Focus())
                local box=row.inputs.value
                box:SetText("170")
                box:GetScript("OnTextChanged")(box,true)
                box:GetScript("OnEnterPressed")(box)
                ctx.eq(args.scale.get(),170)
                row.slider:SetValue(100)
            end
            local preview=assert(lib.NewNotificationPreview(UIParent,{
                samples={{id="a",title="Loot",text="Arcane Crystal",icon=12360}},
                sounds={{id="silent",title="Silent",silent=true}},
                get=function(k)return k=="enabled" or "silent" end,
                set=unexpected,play=unexpected,preview=unexpected,
                appearance=function()return {color={args.color_background.get()},scale=args.scale.get()/100,
                    background=args.backgroundOpacity.get()/100,text=args.textOpacity.get()/100,
                    icon=args.iconOpacity.get()/100} end}))
            editor.rows.icon.slider:SetValue(0)
            preview.Refresh(320)
            ctx.eq(preview.stack.rows[1].icon:GetAlpha(),0)
        end
        local value="a"
        if minor>=7 then
            local control=assert(host.call("NewControl",UIParent,{kind="dropdown",
                choices={{id="a",title="First"},{id="b",title="Second"}},
                get=function()return value end,set=function(id)value=id end}))
            if name=="SellThat" then host.ns.Widgets.Indicator(control,true) end
            control.Refresh(220)
            control.buttons[1]:Click()
            control.menu.buttons[2]:Click()
            ctx.eq(value,"b")
            if name=="SellThat" then
                ctx.eq(control.buttons[1].title:GetText(),"Second")
                if control.arrow then ctx.eq(control.arrow:IsShown(),false) end
            end
            local drawer=assert(host.call("NewDrawer",UIParent,
                {back="Back",render=function()return 1200 end}))
            assert(drawer.Open("a","Details"))
            ctx.eq(drawer.scroll:GetVerticalScroll(),0)
            drawer.Close()
        end
    end
    ctx.eq(minor,ctx.ns.winner,"active winner")
    if ctx.ns.notices then
        local selected,choices
        local rows=LTTVendorStatus.Visible({{key="ammo",low=true,text="Thorium arrows"},
            {key="bags",low=false,text="Free slots"}},{})
        local tracker=lib.NewTracker(UIParent,{rowHeight=16,search=false,items=function()
            local list={}
            for i,row in ipairs(rows) do
                list[i]={id=row.key,title=row.text,secondary={title=">",tip="Other vendors"}}
            end
            return list
        end,select=function(id) selected=id end,secondary=function(id)choices=id end})
        assert(tracker.Refresh(130,64))
        for _,scale in ipairs({.5,2}) do
            tracker.frame:SetScale(scale)
            tracker.rows[1].secondary:Click()
            ctx.eq(choices,"ammo")
            ctx.eq(selected,nil)
        end
        local commands,cfg=LTTVendorCommands,{hudTextAlpha=100,hudScale=100,hudAlpha=80}
        local fields={color=false,icon=false}
        for k,key in pairs({scale="hudScale",text="hudTextAlpha",background="hudAlpha"}) do
            local limit=commands.LIMITS[key]
            local field=key
            fields[k]={min=limit[1],max=limit[2],get=function()return cfg[field] end,
                set=function(v)cfg[field]=v end}
        end
        local function unexpected()error("omitted HUD control")end
        local hud=assert(lib.NewAppearanceEditor(UIParent,{fields=fields,move=false,
            resetPosition=false,get=unexpected,set=unexpected}))
        hud.Refresh(280)
        hud.rows.text.slider:SetValue(20)
        ctx.eq(cfg.hudTextAlpha,20)
        commands.Run(cfg,"hud textopacity 10","MAGE")
        ctx.eq(cfg.hudTextAlpha,20)
        for _,n in ipairs({50,200}) do hud.rows.scale.slider:SetValue(n);ctx.eq(cfg.hudScale,n) end
        for _,cmd in ipairs({"/cvn preview notice","/ddt preview toast","/kt preview toast"}) do ctx.slash(cmd) end
        ctx.advance(.25)
        local heights={}
        for _,f in ipairs({UIParent:GetChildren()}) do
            if f:IsVisible() and f:GetNumPoints()>0 then
                local point,_,_,_,y=f:GetPoint()
                if point=="TOP" and y then heights[-y]=f:GetHeight() end
            end
        end
        -- DDT #122 tracks the two existing overlaps. Reject new growth.
        assert(heights[140]>0 and heights[140]<=47)
        assert(heights[160]>0 and heights[160]<=85)
        assert(heights[200]>0 and heights[200]<=71)
    end
end)
