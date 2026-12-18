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
local function render(body,w,view)
    if not editor then
        toast=lib.NewToastStack(body,w,1)
        editor=lib.NewAppearanceEditor(body,{
            get=function(k)return state[k] end,
            set=function(k,v) state[k]=v;view.Refresh() end,
            fields={scale={min=50,max=200,step=5}},move=false,resetPosition=false,
            preview=paint,pick=function(rgb,accept)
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
    return y+168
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
