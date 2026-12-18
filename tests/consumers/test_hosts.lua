local ct=...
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
        if pin==9 and name~="ClosestVendor" then
            assert(host.ns.LTTProvider(9,"NewControl","VersionReport"))
            local report=lib.VersionReport(host.ns.LibThatThatPins)
            assert(report:find("activeSource=unknown",1,true))
            for _,row in ipairs(lib.LibraryVersions(host.ns.LibThatThatPins)) do
                ctx.eq(row.status,"matching",row.major)
            end
        end
        if name=="SellThat" and minor==9 then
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
            if minor==9 then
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
        assert(heights[160]>0 and heights[160]<=75)
        assert(heights[200]>0 and heights[200]<=71)
    end
end)
