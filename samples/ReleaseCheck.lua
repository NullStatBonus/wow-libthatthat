-- Disposable review addon. All state and actions are synthetic.
local _,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local window,tabs,area
local active,status="KeepThat","Synthetic data. Changes last until reload."
local pages,build={},{}
local function show(message)
    status=message
    window.Refresh()
end
local function place(frame,x,y)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT",x,-y)
end
local function label(parent,text,y,font)
    local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    place(t,0,y)
    t:SetJustifyH("LEFT")
    t:SetText(text)
    return t
end
local function control(parent,options,x,y,width)
    local v=assert(lib.NewControl(parent,options))
    place(v.frame,x,y)
    v.Refresh(width)
    return v
end
local function button(parent,title,x,y,width,run)
    return control(parent,{kind="button",title=title,run=run},x,y,width)
end

function build.KeepThat(p,w)
    local state={scale=100,background=80,text=100,icon=100,color={.08,.15,.2}}
    local toast=lib.NewToastStack(p,w,1)
    local locked=false
    local editor=assert(lib.NewAppearanceEditor(p,{
        get=function(k)return state[k] end,
        set=function(k,v)state[k]=v;window.Refresh() end,
        fields={scale={min=50,max=200,step=5,exact=true,disabled=function()
            if locked then return "Profile locked" end end}},move=false,resetPosition=false,
        reflow=function()window.Refresh()end,
        preview=function(_,width)
            toast.SetWidth(width)
            assert(toast.Render({{text="Arcane Crystal × 2 · Keep for crafting",icon=134459,accent={.4,.9,.7}}},
                state.background/100,state.text/100,state.icon/100,{scale=state.scale/100,color=state.color}))
            return toast.height
        end,
        pick=function(rgb,accept)
            ColorPickerFrame:SetupColorPickerAndShow({r=rgb[1],g=rgb[2],b=rgb[3],
                swatchFunc=function()accept({ColorPickerFrame:GetColorRGB()}) end,
                cancelFunc=function()accept(rgb) end})
            return true
        end}))
    ns.editor,ns.toast=editor,toast
    place(editor.frame,0,0)
    local help=label(p,"Enter saves · Escape restores · 50–200 in steps of 5",0)
    local lock=control(p,{kind="toggle",title="Simulate a locked profile",get=function()return locked end,
        set=function(v)locked=v;window.Refresh()end},0,0,240)
    return function()
        local y=editor.Refresh(w)+8
        place(help,0,y)
        place(lock.frame,0,y+24)
        return y+60
    end
end

local function tracker(p,w,check)
    local expanded,items={},{}
    local second,empty,source=false,false,nil
    local names=check and {"Settings","Notifications","Color picker","Keyboard navigation","Auction House",
        "Merchant window","Localization","Saved profiles","Materials browser","Tooltips","Trade skills",
        "Mail","Tracker","Diagnostics","Startup","Reload"} or
        {"Sell junk","Repair · 18%","Rune of Teleportation","Thorium arrows","Food · Low"}
    local width,height=check and 380 or 130,check and 280 or 170
    local scale=100
    local zoom=control(p,{kind="range",min=50,max=200,step=5,unit="%",get=function()return scale end,
        set=function(v)scale=v;window.Refresh()end},120,0,math.min(330,w-120))
    label(p,"Tracker scale",8)
    local top=46
    if check then
        button(p,"Switch page",0,top,146,function()second=not second;show(second and "Page 2" or "Page 1")end)
        button(p,"Toggle empty",154,top,146,function()empty=not empty;window.Refresh()end)
        top=top+42
    end
    local list=assert(lib.NewTracker(p,{items=function()return items end,rowHeight=check and 20 or 16,
        search=false,empty="No matching categories",select=function(id)show("Selected "..id)end,
        secondary=function(id)
            if check then expanded[id]=not expanded[id];show("Updated "..id)
            else source=id;show("Choices for "..id) end
        end}))
    local help=label(p,check and "380 px · 14 rows per page\nUse + to expand independently."
        or "130 px · 16 px minimum\nClick a row to select, or its arrow for choices.",top)
    local choices={}
    if not check then
        for i,city in ipairs({"Ironforge","Stormwind"}) do
            choices[i]=button(p,city,0,0,144,function()show(source.." · "..city)end)
        end
    end
    ns[check and "checklist" or "vendor"]=list
    return function()
        items={}
        if not empty then
            for i=second and 15 or 1,math.min(#names,second and 16 or 14) do
                local name=names[i]
                local reason
                if check and i==4 then reason="No steps available"
                elseif not check and i==2 then reason="Only one known vendor" end
                items[#items+1]={id=name,title=check and name.." · "..((i-1)%4).."/4" or name,
                    detail=expanded[name] and "Verify "..name:lower().." on both clients." or nil,
                    secondary={title=check and (expanded[name] and "-" or "+") or ">",
                        tip=check and "Toggle steps" or "Other vendors",disabledReason=reason}}
            end
        end
        local s=scale/100
        list.frame:SetScale(s)
        place(list.frame,0,top/s)
        local actual=math.min(width,w/s)
        list.Refresh(actual,height)
        local x,y=actual*s+20,top
        if x+180>w then x,y=0,top+height*s+10 end
        place(help,x,y)
        help:SetWidth(w-x)
        for i,b in ipairs(choices) do
            place(b.frame,x,y+help:GetStringHeight()+8+(i-1)*34)
            b.frame:SetShown(source~=nil)
        end
        return math.max(top+height*s,y+help:GetStringHeight()+80)
    end
end
function build.Vendor(p,w)return tracker(p,w,false)end
function build.CheckThat(p,w)return tracker(p,w,true)end

function build.SellThat(p,w)
    local amount,wide,disabled=124000,false,false
    local width=math.min(396,w)
    label(p,"Runecloth × 20",0)
    local price=label(p,"",144)
    local money=control(p,{kind="money",arrows=true,get=function()return amount end,
        set=function(v)amount=v;window.Refresh()end,reflow=function()window.Refresh()end},0,30,width)
    local focus={}
    for i,coin in ipairs({"gold","silver","copper"}) do
        focus[i]=button(p,"Focus "..coin,0,0,width/3-6,function()money.Focus(coin)end)
    end
    local heading=label(p,"Button controls",0,"GameFontNormalLarge")
    local test,toggle
    test=button(p,"Test button",0,0,130,function()
        test.SetText(test.GetText()=="Clicked" and "Test button" or "Clicked")
    end)
    local resize=button(p,"Resize button",0,0,136,function()wide=not wide;window.Refresh()end)
    toggle=button(p,"Disable button",0,0,144,function()
        disabled=not disabled
        test.SetDisabled(disabled and "Locked" or nil)
        toggle.SetText(disabled and "Enable button" or "Disable button")
    end)
    ns.review={money=money,buttons=focus,test=test,toggle=toggle,price=price}
    return function()
        local y=30+money.Refresh(width)+10
        for i,b in ipairs(focus) do place(b.frame,(i-1)*width/3,y) end
        place(price,0,y+42)
        price:SetText(("Price · %dg %ds %dc"):format(lib.MoneyParts(amount)))
        place(heading,0,y+94)
        local x=wide and 200 or 130
        y=y+126
        place(test.frame,0,y)
        test.Resize(x,28)
        if x+300>w then y=y+36;x=-8 end
        place(resize.frame,x+8,y)
        place(toggle.frame,x+152,y)
        return y+38
    end
end

function build.About(p,w)
    local mode="Installed"
    local choices={}
    for _,name in ipairs({"Installed","Newer","Matching","Older","Missing","Missing method"}) do
        choices[#choices+1]={id=name,title=name}
    end
    label(p,"Active provider",8)
    control(p,{kind="dropdown",choices=choices,get=function()return mode end,
        set=function(id)mode=id;window.Refresh()end},120,0,math.min(w-120,240))
    local pins={ns.LibThatThatPins[1]}
    local info=CreateFrame("Frame",nil,p)
    place(info,0,60)
    local about=lib.NewAbout(info,w,pins,{libraries="Libraries",embedded="Embedded",active="Active",
        missing="Missing",matching="Matching",older="Older",newer="Newer"})
    local report=label(p,"",0)
    report:SetWidth(w)
    about.toggle:HookScript("OnClick",function()window.Refresh()end)
    ns.about=about
    return function()
        local pin={}
        if mode=="Installed" then
            for k,v in pairs(ns.LibThatThatPins[1]) do pin[k]=v end
        else
            pin.major=mode=="Missing" and "MissingExample-1.0" or "LibThatThat-1.0"
            pin.minor=minor+(({Newer=-1,Older=1})[mode] or 0)
        end
        pin.features={{id="exact",title="Exact editing",minimum=9,
            method=mode=="Missing method" and "MissingExample" or "NewFieldRow"}}
        pins[1]=pin
        about.Refresh()
        info:SetSize(w,about.height)
        place(report,0,74+about.height)
        report:SetText((mode=="Installed" and "Installed" or "Simulated").." · "..lib.VersionReport(pins))
        report:SetShown(about.detail:IsShown())
        return 80+about.height+(report:IsShown() and report:GetStringHeight() or 0)
    end
end

function build.Sales(p,w)
    local selection="today"
    local drawer=lib.NewDrawer(window.frame,{back="Back",render=function(parent,width,id)
        ns.detail=ns.detail or label(parent,"",0)
        ns.detail:SetWidth(width)
        ns.detail:SetText("Sale "..id.." · 5g\nAuction fee · 25s\nNet · 4g 75s")
        return ns.detail:GetStringHeight()
    end})
    local sales=lib.NewDataTable(p,{columns={{id="sale",title="Sale"},{id="price",title="Price",numeric=true}},
        select=function(id)drawer.Open(id,"Sale details")end})
    ns.sales=sales
    label(p,"Period",8)
    ns.period=control(p,{kind="dropdown",choices={{id="today",title="Today"},
        {id="month",title="Last 30 days"}},get=function()return selection end,
        set=function(id)selection=id;area.frame:SetVerticalScroll(0);window.Refresh()end},90,0,200)
    local help=label(p,"Scroll over the rows. Click a sale to inspect it.",44)
    help:SetWidth(w)
    place(sales.frame,0,80)
    label(p,"Daily breakdown",270,"GameFontNormalLarge")
    local days={}
    for i=1,14 do days[i]=label(p,"",306+(i-1)*32) end
    return function()
        local rows={}
        for i=1,selection=="today" and 3 or 30 do
            rows[i]={id=i,sale="Runecloth × "..i,price="5g"}
        end
        for i,day in ipairs(days) do
            day:SetText("Day "..i.." · "..(i==1 and selection=="today" and 15 or
                selection~="today" and 5 or 0).."g")
        end
        sales.Render(rows,w,168,{sale="Total",price=(5*#rows).."g"})
        return 306+14*32
    end
end

function build.Prompts(p,w)
    local dialog=lib.NewConfirmation(window.frame)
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
    label(p,"Review a trainer purchase or a long summary. No purchase will be made.",0):SetWidth(w)
    ns.prompts={button(p,"Trainer prompt",0,52,146,function()review(false)end),
        button(p,"Long summary",154,52,146,function()review(true)end)}
    return function()return 96 end
end

local choices={{id="KeepThat",title="KeepThat"},{id="SellThat",title="SellThat"},
    {id="Vendor",title="Closest Vendor"},{id="CheckThat",title="CheckThat"},
    {id="About",title="About"},{id="Sales",title="Sales"},{id="Prompts",title="Prompts"}}
local headings={KeepThat="Loot notification appearance",SellThat="Item price",Vendor="Vendor tracker",
    CheckThat="Checklist categories",About="About · Libraries",Sales="Sale records",Prompts="Confirmations"}
local function render(body,width,view)
    if not tabs then
        area=lib.NewScrollArea(body)
        tabs=control(body,{kind="tabs",choices=choices,minWidth=104,get=function()return active end,
            set=function(id)
                pages[active].frame:Hide()
                active=id
                area.frame:SetVerticalScroll(0)
                show("Synthetic data. Changes last until reload.")
            end},0,0,width)
        ns.tabs,ns.area=tabs,area
    end
    local top=tabs.Refresh(width)+16
    place(area.frame,0,top)
    local w=width-28
    local page=pages[active]
    if not page then
        local frame=CreateFrame("Frame",nil,area.body)
        place(frame,0,0)
        label(frame,headings[active],0,"GameFontNormalLarge")
        local content=CreateFrame("Frame",nil,frame)
        place(content,0,36)
        content:SetWidth(w)
        page={frame=frame,content=content,layout=build[active](content,w)}
        pages[active]=page
    end
    page.frame:Show()
    local height=page.layout()+8
    page.content:SetHeight(height)
    page.frame:SetSize(w,height+36)
    area.Refresh(width,math.max(48,view.scroll:GetHeight()-top),height+36)
    return top+area.frame:GetHeight()
end
SLASH_LTTRELEASECHECK91="/lttcheck9"
SlashCmdList.LTTRELEASECHECK9=function()
    if not window then
        window=assert(lib.NewWindow({title="LibThatThat · active minor "..minor,width=810,height=610,
            status=function()return status end,render=render}))
        ns.check=window
    end
    window.Open()
end
