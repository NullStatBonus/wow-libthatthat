-- Disposable player-task review. No addon globals, saved variables or game endpoints.
local _,ns=...
local UX={pages={},tabs={}}
ns.UX=UX
local window,current,selector
function UX.Page(name,build)
    current=current or name
    UX.pages[name]={build=build}
    table.insert(UX.tabs,{id=name,title=name})
end
function UX.Refresh()
    if window and window.frame:IsShown() then window.Refresh() end
end
function UX.Actions(...)
    local args,buttons={...},{}
    for i=1,#args,2 do buttons[#buttons+1]={title=args[i],run=args[i+1]} end
    return {actions=buttons}
end
function UX.Status(read)
    return {create=function(parent)
        local status=UX.lib.NewStatus(parent)
        function status.Refresh(w) return status.Render(w,read()) end
        return status
    end}
end
local function leave()
    local page=UX.pages[current]
    if page.close then page.close() end
    if page.form then page.form.frame:Hide() end
end
function UX.Select(id)
    if current~=id then
        leave()
        current=id
        window.scroll:SetVerticalScroll(0)
        UX.Refresh()
    end
end
local function render(parent,width)
    if not selector then
        selector=UX.lib.NewControl(parent,{kind="tabs",choices=UX.tabs,minWidth=94,
            get=function()return current end,set=UX.Select})
        selector.frame:SetPoint("TOPLEFT")
        UX.selector=selector
    end
    local y=selector.Refresh(width)+12
    local page=UX.pages[current]
    if not page.form then
        local rows,close=page.build(window)
        page.close=close
        page.form=UX.lib.NewForm(parent,rows,UX.Refresh)
    end
    local f=page.form
    f.frame:SetPoint("TOPLEFT",0,-y)
    f.frame:Show()
    return y+f.Refresh(width)
end
SLASH_LTTUX1="/lttux"
SlashCmdList.LTTUX=function()
    local lib=ns.LTTProvider(12,"NewWindow","NewForm","NewStatus","NewControl","NewConfirmation","NewToastStack","NewToastQueue",
        "NewSoundPicker","NewMove","NewDrawer","NewCompanionWindow","NewPanel","NewActions")
    if not lib then DEFAULT_CHAT_FRAME:AddMessage("[LTT] Review controls unavailable.") return end
    UX.lib=lib
    if not window then
        window=assert(lib.NewWindow({title="LibThatThat · Player tasks",width=748,height=556,
            status=function()return "Sample only · No purchases, inventory changes or saved settings." end,
            render=render,closed=leave}))
        UX.window=window
    end
    window.Open()
end
