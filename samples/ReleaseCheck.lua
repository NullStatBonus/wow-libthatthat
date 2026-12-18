-- Standalone development fixture. No SavedVariables, transactions or real events.
local _,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local state={scale=100,background=80,text=100,icon=100,color={.08,.15,.2}}
local window,editor,toast,period,sales,dialog,drawer
local selection="today"
local status="Synthetic data. Changes last until reload."
local function paint()
    toast.SetWidth(window.body:GetWidth())
    assert(toast.Render({{text="Arcane Crystal × 2 · Keep for crafting",icon=134459,accent={.4,.9,.7}}},
        state.background/100,state.text/100,state.icon/100,{scale=state.scale/100,color=state.color}))
    return toast.height
end
-- Synthetic host bindings for the new APIs. Keep the prior checks reachable.
local controls
local function setup(body,view)
    local function show(message)
        status=message
        view.Refresh()
    end
    local amount,kind,page=124000,"vendor",1
    local list,expanded={},{}
    local money=lib.NewControl(body,{kind="money",get=function()return amount end,
        set=function(n)amount=n end})
    local buttons={}
    for i,coin in ipairs({"gold","silver","copper"}) do
        buttons[i]=lib.NewControl(body,{kind="button",title="Focus "..coin,run=function()money.Focus(coin)end})
    end
    local apply
    apply=lib.NewControl(body,{kind="button",title="Apply limit",run=function()
        apply.SetText("Saved")
        show("Limit · "..amount.." copper")
    end})
    local disabled,wide=false,false
    local resize=lib.NewControl(body,{kind="button",title="Resize",run=function()
        wide=not wide
        view.Refresh()
    end})
    local toggle=lib.NewControl(body,{kind="button",title="Toggle availability",run=function()
        disabled=not disabled
        apply.SetDisabled(disabled and "Locked" or nil)
    end})
    local select=lib.NewControl(body,{kind="dropdown",get=function()return kind end,
        choices={{id="vendor",title="Closest Vendor"},{id="check",title="CheckThat · page 1"},
            {id="more",title="CheckThat · page 2"},{id="empty",title="Empty list"}},
        set=function(id)kind=id;page=id=="more" and 2 or 1;view.Refresh()end})
    local function items()return list end
    local function primary(id)show("Selected "..id) end
    local vendor=lib.NewTracker(body,{items=items,rowHeight=16,search=false,select=primary,
        secondary=function(id)show(id.." · Ironforge or Stormwind")end})
    local checklist=lib.NewTracker(body,{items=items,rowHeight=20,search=false,select=primary,
        secondary=function(id)expanded[id]=not expanded[id];show("Updated "..id)end})
    ns.LibThatThatPins[1].features={{id="exact",title="Exact editing",method="NewFieldRow",minimum=9}}
    local info=CreateFrame("Frame",nil,body)
    local about=lib.NewAbout(info,280,ns.LibThatThatPins,{libraries="Libraries",embedded="Embedded",
        active="Active",missing="Missing",matching="Matching",older="Older",newer="Newer"})
    ns.review={money=money,buttons=buttons,apply=apply,toggle=toggle,select=select,vendor=vendor,checklist=checklist}
    return function(width,y)
        local function place(v,x) v.frame:SetPoint("TOPLEFT",body,"TOPLEFT",x,-y) end
        place(money,0)
        y=y+money.Refresh(width)+6
        local step=width/3
        for i,b in ipairs(buttons) do
            place(b,(i-1)*step)
            b.Resize(step-4,28)
        end
        y=y+34
        place(apply,0);apply.Resize(wide and width or width/2,28)
        y=y+34
        place(resize,0);resize.Resize(width/2-4,28)
        place(toggle,width/2);toggle.Resize(width/2,28)
        y=y+34
        place(select,0)
        y=y+select.Refresh(width)+8
        list={}
        local vendors=kind=="vendor"
        vendor.frame:SetShown(vendors)
        checklist.frame:SetShown(not vendors)
        if vendors then
            for i,title in ipairs({"Sell junk","Repair · 18%","Rune of Teleportation","Thorium arrows","Food · Low"}) do
                list[i]={id=title,title=title,secondary={title=">",tip="Other vendors",
                    disabledReason=i==2 and "Only one known vendor" or nil}}
            end
            place(vendor,0);vendor.Refresh(130,160)
            y=y+166
        else
            if kind~="empty" then
                for i=1,page==1 and 14 or 2 do
                    local id="Category "..((page-1)*14+i)
                    list[i]={id=id,title=id,detail=expanded[id] and "Verify on both clients" or nil,
                        secondary={title=expanded[id] and "-" or "+",tip="Toggle steps"}}
                end
            end
            place(checklist,0);checklist.Refresh(math.min(380,width),280)
            y=y+286
        end
        info:SetPoint("TOPLEFT",body,"TOPLEFT",0,-y)
        about.title:SetPoint("TOPLEFT")
        about.Refresh()
        info:SetSize(width,about.height)
        return y+about.height+8
    end
end
local function render(body,w,view)
    if not editor then
        toast=lib.NewToastStack(body,w,1)
        editor=lib.NewAppearanceEditor(body,{
            get=function(k)return state[k] end,
            set=function(k,v) state[k]=v;view.Refresh() end,
            fields={scale={min=50,max=200,step=5,exact=true}},move=false,resetPosition=false,
            reflow=function()view.Refresh()end,preview=paint,pick=function(rgb,accept)
                ColorPickerFrame:SetupColorPickerAndShow({r=rgb[1],g=rgb[2],b=rgb[3],
                    swatchFunc=function()accept({ColorPickerFrame:GetColorRGB()}) end,
                    cancelFunc=function()accept(rgb) end})
                return true
            end})
        ns.editor,ns.toast=editor,toast
        editor.frame:SetPoint("TOPLEFT")
        period=lib.NewControl(body,{kind="dropdown",choices={{id="today",title="Today"},
            {id="month",title="Last 30 days"}},get=function()return selection end,
            set=function(id)selection=id;view.Refresh()end})
        ns.period=period
        drawer=lib.NewDrawer(view.frame,{back="Back",render=function(parent,width,id)
            if not ns.detail then
                ns.detail=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
                ns.detail:SetPoint("TOPLEFT")
            end
            ns.detail:SetWidth(width)
            ns.detail:SetText("Sale "..id.." · 5g\nAuction fee · 25s\nNet · 4g 75s")
            return ns.detail:GetStringHeight()
        end})
        sales=lib.NewDataTable(body,{columns={{id="sale",title="Sale"},{id="price",title="Price"}},
            select=function(id)drawer.Open(id,"Sale details")end})
        dialog=lib.NewConfirmation(view.frame)
    end
    local y=editor.Refresh(w)+8
    period.frame:SetPoint("TOPLEFT",0,-y)
    y=y+period.Refresh(w)+6
    sales.frame:SetPoint("TOPLEFT",0,-y)
    local rows={}
    for i=1,selection=="today" and 3 or 30 do rows[i]={id=i,sale="Runecloth × "..i,price="5g"} end
    sales.Render(rows,w,168,{sale="Total",price=(5*#rows).."g"})
    controls=controls or setup(body,view)
    return controls(w,y+178)
end
local function review(long)
    local lines={}
    if long then
        for i=1,90 do lines[i]="Sale "..i.." · Runecloth × "..i.." · 5g" end
    end
    local function finish(message) status=message;window.Refresh() end
    dialog.Open({title=long and "Review sales" or "Frost Nova (Rank 2) costs 50s.",
        summary=long and table.concat(lines,"\n") or "The leveling guide says to buy only the first rank of this spell.",
        label=long and "Example" or "Buy anyway?",reason=long and "No real sales." or "No purchase will be made.",
        confirmTitle="Accept",confirm=function()finish("Accepted once. No action taken.")end,
        cancel=function()finish("Canceled.")end})
end
SLASH_LTTRELEASECHECK1="/lttcheck"
SlashCmdList.LTTRELEASECHECK=function()
    if not window then
        window=assert(lib.NewWindow({title="LibThatThat · active minor "..minor,width=530,height=640,
            status=function()return status end,render=render,actions={
                {title="Trainer prompt",run=function()review(false)end},
                {title="Long summary",run=function()review(true)end}}}))
        ns.check=window
    end
    window.Open()
end
