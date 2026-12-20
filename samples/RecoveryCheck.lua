-- Faults belong to the practice route. Never mutate LibStub or any real addon.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local paths={
    {id="settings",title="ST · Settings",method="NewControl",min=17,
        help="Keep the current settings. Minimum price draft below."},
    {id="copy",title="KT · Copy",method="NewCopyWindow",min=17,
        help="Redacted diagnostics remain available for manual copy.",
        report="KeepThat · 20 items protected · character redacted"},
    {id="ddt",title="DDT · Copy",method="NewCopyWindow",min=17,
        help="Use the redacted report. Private messages stay local.",
        report="Don’t Do That · 1 warning · character redacted"},
    {id="history",title="ST · History",method="NewMultiline",min=15,
        help="Last confirmed record",report="Sold 3 of 5 stacks · 42s confirmed · character redacted"},
    {id="list",title="CT · Tracker",method="NewTracker",min=15,
        help="Plan paused. Step 2 of 5 · Inspect trainer warning · pending."},
    {id="notice",title="DDT · Notice",method="NewToastStack",min=14,
        help="Frost Nova · This rank costs 18s. The root duration stays the same."},
    {id="preview",title="CV · Preview",method="NewToastStack",min=14,
        help="Preview unavailable. Current route · Lakeshire · Waypoint unchanged."},
}
local conditions={{id="ready",title="Ready"},{id="missing",title="Missing helper"},
    {id="failed",title="Render failed"},{id="older",title="Older provider"}}
local function entry(rows,id)
    for _,r in ipairs(rows) do if r.id==id then return r end end
end
local function place(frame,w,y)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT",0,-y)
    frame:SetWidth(w)
end

local function practice()
    local v={path="settings",fault="ready",draft="12g 40s"}
    local function release()
        if v.note then v.note.Blur() end
        if v.copy then v.copy.Close() end
        if v.text then v.text.frame:Hide() end
    end
    local function change(key,id)
        release()
        v[key]=id
        if key=="path" then v.fault="ready" end
        v.restored,v.blocked=false,false
        v.window.Refresh()
    end
    local function nextStep()
        if v.fault=="ready" then change("fault","failed")
        elseif v.restored then change("fault","ready")
        else v.restored=true;v.window.Refresh() end
    end
    local function selectText()
        if v.text and v.text.frame:IsVisible() then return v.text.SelectAll() end
        local page=entry(paths,v.path)
        if not page.report then return end
        local ok,shown=pcall(function()
            v.copy=v.copy or assert(lib.NewCopyWindow(nil,{native=true}))
            return v.copy.Show("diagnostics",page.title,page.report,"Copy with Ctrl+C or ⌘C.")
        end)
        if not ok or not shown then change("fault","failed") end
    end
    local function bind(body)
        local function dropdown(key,choices)
            return assert(lib.NewControl(body,{kind="dropdown",choices=choices,
                get=function()return v[key]end,set=function(id)change(key,id)end}))
        end
        v.surface=dropdown("path",paths)
        v.condition=dropdown("fault",conditions)
        v.step=assert(lib.NewControl(body,{kind="button",title="Simulate failure",run=nextStep}))
        v.select=assert(lib.NewControl(body,{kind="button",title="Select text",run=selectText,emphasis="secondary"}))
        v.primary=CreateFrame("Frame",nil,body)
        v.label=lib.NewStatus(v.primary)
        v.status=lib.NewStatus(body)
        v.toast=CreateFrame("Frame",nil,v.primary)
    end
    local function readOnly(body,w)
        v.text=v.text or assert(lib.NewMultiline(body,{mode="history",height=82,get=function()
            return entry(paths,v.path).report or v.draft
        end}))
        return v.text.Refresh(w)
    end

    local function show(body,page,w)
        local id=page.id
        local provider,minor=LibStub:GetLibrary("LibThatThat-1.0",true)
        local build=provider and provider[page.method]
        if v.fault=="missing" then build=nil end
        local version=v.fault=="older" and page.min-1 or minor
        if not provider then return nil,"missing" end
        if version<page.min then return nil,"older" end
        if type(build)~="function" then return nil,"missing" end
        local height
        if id=="settings" then
            v.note=v.note or assert(build(v.primary,{kind="search",get=function()return v.draft end,
                visible=function()return v.path=="settings" and v.fault=="ready"end,
                set=function(value)v.draft=value end}))
            place(v.label.frame,w,0)
            local y=v.label.Render(w,"info","Minimum price","Draft for this session only.")+6
            place(v.note.frame,w,y)
            v.note.frame:Show()
            height=y+v.note.Refresh(w)
        elseif id=="history" then
            height=readOnly(body,w)
        elseif page.report then
            v.copy=v.copy or assert(build(nil,{native=true}))
            place(v.label.frame,w,0)
            height=v.label.Render(w,"info","Redacted report",page.report)
        elseif id=="list" then
            v.list=v.list or assert(build(v.primary,{search=false,rowHeight=24,items=function()
                return {{id="trainer",title="Step 2 of 5 · Inspect trainer warning",trailing="Pending",
                    disabledReason="Read-only practice"}}
            end}))
            place(v.list.frame,w,0)
            v.list.frame:Show()
            assert(v.list.Refresh(w,100))
            height=100
        else
            place(v.toast,w,0)
            v.stack=v.stack or assert(build(v.toast,w,1))
            assert(v.stack.SetWidth(w))
            local text=id=="notice" and page.help or "Sample only · Low ammo · Waypoint unchanged"
            assert(v.stack.Render({{title=text}},1,1,1))
            height=v.stack.height
            v.toast:SetHeight(height)
        end
        if v.fault=="failed" then error("Private practice exception") end
        return height
    end

    local function render(body,w)
        if not v.surface then bind(body) end
        local y=0
        local function add(control)
            place(control.frame,w,y)
            y=y+control.Refresh(w)+8
        end
        add(v.surface)
        local page=entry(paths,v.path)
        v.label.frame:SetShown(v.path=="settings" or (page.report and v.path~="history") or false)
        if v.list then v.list.frame:SetShown(v.path=="list") end
        if v.note then v.note.frame:SetShown(v.path=="settings") end
        v.toast:SetShown(v.path=="notice" or v.path=="preview")
        local ok,height,reason
        -- Resizing a failed view must never retry its constructor.
        if not v.blocked then ok,height,reason=pcall(show,body,page,w) end
        local failed=not ok or not height
        v.blocked=failed
        if failed and v.fault=="ready" then v.fault=reason or "failed" end
        add(v.condition)
        if failed and v.note then v.note.Blur() end
        v.primary:SetShown(not failed)
        v.status.frame:SetShown(failed)
        local inline=not failed and v.path=="history" and height
        if failed and (v.path=="settings" or page.method=="NewCopyWindow") then
            local usable,h=pcall(readOnly,body,w)
            if usable then inline=h end
        end
        if v.text then v.text.frame:SetShown(not not inline) end
        if failed then
            local title=entry(conditions,v.fault).title.." · action blocked"
            local msg=page.help
            if not inline then
                if page.report then msg=msg.." · "..page.report end
                if v.path=="settings" then msg="Draft retained. Restore the helper to edit." end
            end
            if v.restored then msg=msg.." Repair requested. Retry to reopen." end
            place(v.status.frame,w,y)
            y=y+v.status.Render(w,"warning",title,msg)+8
        elseif not inline then
            place(v.primary,w,y)
            v.primary:SetHeight(height)
            y=y+height+8
        end
        if inline then place(v.text.frame,w,y);y=y+inline+8 end
        local _,minor=LibStub:GetLibrary("LibThatThat-1.0",true)
        local selectable=page.report and (inline or minor and minor>=17 and lib.NewCopyWindow and lib.NewMultiline)
        v.select.frame:SetShown(not not selectable)
        if selectable then add(v.select) end
        v.step.SetText(not failed and "Simulate failure" or v.restored and "Retry"
            or v.fault=="older" and "Upgrade provider" or "Restore helper")
        add(v.step)
        return y
    end
    v.window=assert(lib.NewWindow({title="Recovery · Practice",width=500,height=490,render=render,closed=release}))
    return v
end

SLASH_LTTRECOVERY1="/lttrecovery"
SlashCmdList.LTTRECOVERY=function()
    ns.recovery=ns.recovery or practice()
    ns.recovery.window.Open()
end
