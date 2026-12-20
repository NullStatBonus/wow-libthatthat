-- Disposable review only. No character, inventory or profile data is touched.
local _,ns=...
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local g={pages={}}
ns.gallery=g
local labels={"Targeted refresh","Filter and sort","Mixed-height lists","Window recovery",
    "Item drop target","Sortable columns","Settings links","Search timing",
    "Selectable history","Compact progress","Paste and preview"}
local choices,cache={},{}
for i,title in ipairs(labels) do
    choices[i]={id=tostring(i),title=("%02d   %s"):format(i,title)}
end

function g.place(frame,x,y)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT",x,-y)
end
function g.label(parent,text,x,y,width)
    local label=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    g.place(label,x,y)
    label:SetWidth(width)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    return label
end
function g.button(parent,title,x,y,width,run)
    local v=assert(lib.NewControl(parent,{kind="button",title=title,run=run}))
    g.place(v.frame,x,y)
    v.Refresh(width)
    return v
end

local active=1
function g.refresh() g.window.Refresh() end
function g.select(index)
    if not g.pages[index] then return nil,"page" end
    if cache[active] then cache[active].frame:Hide() end
    if g.settings then g.settings.Close() end
    active=index
    g.window.scroll:SetVerticalScroll(0)
    g.refresh()
    return true
end
local function render(body,w)
    if not g.picker then
        g.picker=assert(lib.NewControl(body,{kind="dropdown",choices=choices,
            get=function() return tostring(active) end,
            set=function(id)g.select(tonumber(id))end}))
        g.place(g.picker.frame,0,0)
    end
    local top=g.picker.Refresh(w)+14
    local page=cache[active]
    if not page then
        local frame=CreateFrame("Frame",nil,body)
        page={frame=frame,layout=g.pages[active](frame)}
        cache[active]=page
    end
    g.place(page.frame,0,top)
    page.frame:Show()
    local h=page.layout(w)
    page.frame:SetSize(w,h)
    return top+h
end
SLASH_LTTGALLERY1="/lttcheck15"
SlashCmdList.LTTGALLERY=function()
    if not g.window then
        g.window=assert(lib.NewWindow({title="LibThatThat · Gallery · minor "..minor,
            width=656,height=570,render=render,
            closed=function() if g.settings then g.settings.Close() end end,
            status=function()return "Practice only. Changes last until reload." end}))
    end
    g.window.Open()
end

g.pages[4]=function(parent)
    local area=lib.NewPanel(parent)
    local tracker=lib.NewPanel(area)
    tracker:SetSize(148,54)
    g.label(tracker,"Westwatch\n2 of 4 gates lit",10,9,126)
    g.place(area,0,50)
    local guide=g.label(parent,"Drag the tracker. Shrink the screen or restore an off-screen position.",0,0,280)
    local small,scale=false,1
    local saved={point="BOTTOMRIGHT",x=-12,y=12}
    local function fit()
        local p=assert(lib.FitPosition(tracker,area,saved))
        tracker:ClearAllPoints()
        tracker:SetPoint(p.point,area,p.point,p.x,p.y)
    end
    tracker:EnableMouse(true)
    tracker:SetMovable(true)
    tracker:RegisterForDrag("LeftButton")
    tracker:SetScript("OnDragStart",function()tracker:StartMoving()end)
    tracker:SetScript("OnDragStop",function()
        tracker:StopMovingOrSizing()
        saved=lib.CapturePosition(tracker,area,"TOPLEFT") or saved
        fit()
    end)
    tracker:SetScript("OnHide",function()tracker:StopMovingOrSizing()end)
    local v={area=area,tracker=tracker}
    g.move=v
    v.shrink=g.button(parent,"Resize",0,298,84,function()small=not small;g.refresh()end)
    v.scale=g.button(parent,"Scale",90,298,78,function()
        scale=scale==1 and 1.25 or scale==1.25 and .75 or 1
        tracker:SetScale(scale);fit()
    end)
    v.restore=g.button(parent,"Restore",174,298,100,function()
        saved={point="TOPLEFT",x=1200,y=-800}; fit()
    end)
    return function(w)
        guide:SetWidth(w)
        area:SetSize(small and math.max(195,w*.65) or w,small and 150 or 230)
        fit()
        return 342
    end
end

g.pages[7]=function(parent)
    local info=g.label(parent,"Open Preferences. Search for treasure, jump to Rare find alerts, then choose Back to search.",0,0,280)
    g.linkHelp=info
    local search,row,enabled
    local pages={
        {id="home",title="Home",render=function(body,w,view,height)
            search=search or assert(view.NewSearch(body,{empty="No matching settings"}))
            g.search=search
            g.place(search.frame,0,0)
            assert(search.Refresh(w,height))
            return height
        end},
        {id="alerts",title="Alerts",targets={
            {id="find",title="Rare find alerts",aliases={"treasure","discovery"},resolve=function()return row end},
            {id="guild",title="Guild alerts",disabled=function()return "Join a guild first" end,
                resolve=function()return nil,"guild" end}},
            render=function(body,w)
                if not row then
                    g.label(body,"Search jumps to the setting below.",0,0,254)
                    row=assert(lib.NewControl(body,{kind="toggle",title="Rare find alerts",
                        get=function()return enabled end,set=function(v)enabled=v end}))
                    g.place(row.frame,0,610)
                    g.button(body,"Back to search",0,668,160,function()
                        if not g.settings.Back() then g.settings.Open("home") end
                    end)
                end
                row.Refresh(w)
                return 720
            end}}
    g.launch=g.button(parent,"Open Preferences",0,88,194,function()
        if not g.settings then
            g.settings=lib.NewSettingsWindow({app="LTTReviewLinks",title="Preferences",pages=pages})
        end
        if g.settings then g.settings.Open("home")
        else info:SetText("Enable Ace3 or use the review build with Ace3 to try Settings links.") end
    end)
    return function(w)info:SetWidth(w);return 140 end
end

g.pages[10]=function(parent)
    local guide=g.label(parent,"Advance the survey, switch to an unknown total or stop and start again.",0,0,280)
    local v={bar=assert(lib.NewProgress(parent))}
    g.survey=v
    local count,known=36,true
    local status=g.label(parent,"",0,102,274)
    g.place(v.bar.frame,0,54)
    local function caption()
        return ("Coastal survey · %d%s sites"):format(count,known and " of 90" or "")
    end
    local function update()
        if count<90 then v.bar.Update(caption(),count,known and 90 or nil)
        else v.bar.Clear();status:SetText("Survey complete. Advance to restart.") end
    end
    v.advance=g.button(parent,"+10",0,150,60,function()
        if count==nil or count>=90 then count=0;status:SetText("");g.refresh()
        else count=math.min(90,count+10);update() end
    end)
    v.unknown=g.button(parent,"Toggle total",66,150,122,function()
        known=not known
        if count and count<90 then update() end
    end)
    v.stop=g.button(parent,"Stop",194,150,78,function()
        count=nil; v.bar.Clear(); status:SetText("Stopped. Advance to restart.")
    end)
    return function(w)
        guide:SetWidth(w)
        if count and count<90 then v.bar.Render(w,caption(),count,known and 90 or nil) end
        return 194
    end
end
