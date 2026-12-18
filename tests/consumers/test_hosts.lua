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
        host.row.slider:SetValue(120)
        ctx.eq(host.value,120)
        ctx.eq(host.writes,1)
        assert(host.ns.Libraries.Report():find("LibThatThat-1.0 embedded="..pin.." active="..minor,1,true))
        if name=="KeepThat" and minor==8 then
            local ns=host.ns
            local args=ns.Options.Tree().args.appearance.args
            local fields={color=false}
            for key,id in pairs({scale="scale",text="textOpacity",icon="iconOpacity",background="backgroundOpacity"}) do
                local a=args[id]
                fields[key]={min=a.min,max=a.max,step=a.step,get=a.get,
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
            local control=assert(host.ns.Libraries.Call("NewControl",UIParent,{kind="dropdown",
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
            local drawer=assert(host.ns.Libraries.Call("NewDrawer",UIParent,
                {back="Back",render=function()return 1200 end}))
            assert(drawer.Open("a","Details"))
            ctx.eq(drawer.scroll:GetVerticalScroll(),0)
            drawer.Close()
        end
    end
    ctx.eq(minor,winner,"active winner")
    if ctx.ns.notices then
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
