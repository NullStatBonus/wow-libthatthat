-- What must hold when two copies of the library run together. The offline tests and the
-- in-game plan both run this list. Add a case for every upgrade bug, and plant that bug
-- in faults.json to prove that the case finds it.
--
-- case(id, from, run): from is the first minor that promises this. run gets two copies
-- and raises on failure. It can return a function to check again a moment later.
local _,ns=...
ns.cases={}
local function case(id,from,run) ns.cases[#ns.cases+1]={id=id,from=from,run=run} end

local opened={}
local function track(view) opened[#opened+1]=view; return view end
function ns.closeCases()
    for i=#opened,1,-1 do opened[i].Close(); opened[i]=nil end
end
local function render() return 100 end
local function window(lib,options)
    options=options or {}
    options.title,options.render=options.title or "Pair",options.render or render
    options.width,options.height=500,300
    return track(assert(lib.NewWindow(options)))
end
local function button(lib,parent)
    return assert(lib.NewControl(parent or UIParent,{kind="button",title="Run",run=render}))
end
local function question(lib,parent,done)
    return track(assert(lib.NewConfirmation(parent or UIParent))),{title="Sell",summary="Sell this item?",label="Warning",
        confirmTitle="Sell",reason="No refund.",confirm=done or render}
end
local function settings(lib,app,pages,more)
    local options={native=true,app=app,title=app,pages=pages or {{id="home",title="Home",render=render}}}
    for k,v in pairs(more or {}) do options[k]=v end
    return track(assert(lib.NewSettingsWindow(options)))
end
local function ringed(control)
    local ring=control.buttons[1].focusRing
    return ring and ring[1]:IsShown() or false
end
local apps=0
local function app() apps=apps+1; return "LTTPair"..apps end

-- Everything a frame draws, one line for each piece, without stacking levels.
local function look(frame,out)
    local function add(object,...)
        local line={object:GetObjectType(),tostring(object:IsShown())}
        local w,h=object:GetSize()
        for _,v in ipairs({w,h,object:GetAlpha(),...}) do
            line[#line+1]=type(v)=="number" and ("%.2f"):format(v) or tostring(v)
        end
        out[#out+1]=table.concat(line," ")
    end
    add(frame)
    for _,region in ipairs({frame:GetRegions()}) do
        if region:GetObjectType()=="FontString" then
            local _,size=region:GetFont()
            local r,g,b=region:GetTextColor()
            add(region,region:GetText() or "",size or 0,r or 0,g or 0,b or 0)
        else
            local r,g,b=region:GetVertexColor()
            add(region,r or 0,g or 0,b or 0)
        end
    end
    for _,child in ipairs({frame:GetChildren()}) do look(child,out) end
    return out
end

case("lifecycle",18,function(first,second)
    local a,b=window(first),window(second)
    for _=1,2 do
        a.Open();b.Open()
        assert(a.frame:IsVisible() and b.frame:IsVisible(),"a window did not open")
        a.Close();b.Close()
        assert(not a.frame:IsVisible() and not b.frame:IsVisible(),"a window did not close")
    end
end)

case("confirm",18,function(first,second)
    for _,lib in ipairs({first,second}) do
        local runs=0
        local dialog,ask=question(lib,UIParent,function() runs=runs+1 end)
        assert(dialog.Open(ask))
        dialog.confirm:Click()
        assert(runs==1,"confirm ran "..runs.." times")
    end
end)

-- The same calls must draw the same default window.
case("look",18,function(first,second)
    local function draw(lib)
        local v=window(lib,{actions={{title="Done",run=render}},render=function(body)
            local fields={{title="Name",get=function() return "A" end,set=render},
                {title="Price",kind="money",get=function() return 10203 end,set=render},
                {title="Alert",kind="check",get=function() return true end,set=render}}
            return assert(lib.NewForm(body,fields)).Refresh(400)
        end})
        v.Open()
        local lines=look(v.frame,{})
        v.Close()
        return lines
    end
    local before,after=draw(first),draw(second)
    assert(#before>30,"only "..#before.." pieces")
    for i=1,math.max(#before,#after) do
        assert(before[i]==after[i],tostring(before[i]).." became "..tostring(after[i]))
    end
end)

case("options",18,function(_,lib)
    local odd={title="Odd",lttUnknownOption=true}
    window(lib,odd)
    assert(lib.NewControl(UIParent,{kind="button",title="A",run=render,lttUnknownOption=true}))
end)

case("windows",19,function(first,second)
    local a,b=window(first),window(second)
    a.Open();b.Open()
    local gap=b.frame:GetFrameLevel()-a.frame:GetFrameLevel()
    assert(gap>=32,"the new window is only "..gap.." levels above")
end)

case("focus",19,function(first,second)
    local a,b=button(first),button(second)
    a.frame:SetPoint("CENTER");b.frame:SetPoint("CENTER",0,60)
    local held=a.Focus() and b.Focus()
    local stale,live=ringed(a),ringed(b)
    b.Blur()
    a.frame:Hide();b.frame:Hide()
    assert(held and live and not stale,"two controls look focused")
end)

case("question",19,function(first,second)
    local a,ask=question(first)
    local b,again=question(second)
    assert(a.Open(ask))
    local ok,why=b.Open(again)
    assert(not ok and why=="busy","two questions opened")
end)

case("style",19,function(first,second)
    local parent=CreateFrame("Frame",nil,UIParent)
    assert(first.SetButtonStyle(parent,"gold"))
    assert(button(second,parent).buttons[1].buttonStyle=="gold","the button style was lost")
end)

case("formLayout",19,function(first,second)
    local form
    settings(first,app(),{{id="home",title="Home",render=function(body,width)
        form=form or assert(second.NewForm(body,{{heading="Commands"}}))
        return form.Refresh(width)
    end}},{formLayout={headings="rule"}}).Open()
    assert(form.rows[1].rule,"the form layout was lost")
end)

case("launcher",19,function(first,second)
    local name=app()
    local options={app=name,title=name,action="Open"}
    local launch=assert(first.NewSettingsLauncher(settings(first,name),options))
    local taken,why=second.NewSettingsLauncher(settings(second,name),options)
    launch.Release()
    if taken then taken.Release() end
    assert(not taken and why=="conflict","one addon got two Game Settings entries")
end)

case("profiles",19,function(first,second)
    local data={active="Default",owner="Pair",character="Aster",names={"Default"},deletable={}}
    local page=assert(first.NewProfilesPage({read=function() return data end,apply=render}))
    local v=settings(second,app(),{{id="home",title="Home",render=render},page})
    assert(v.Open("profiles"))
    assert(v.profiles,"the Profiles page did not draw")
end)

-- Hide events from building a frame can arrive after it opens. They must not close it.
case("lateHide",19,function(first,second)
    local name,tool,page,dialog=app()
    window(first,{closed=function()
        tool=window(second);tool.Open()
        page=settings(second,name);page.Open()
        local ask
        dialog,ask=question(second)
        assert(dialog.Open(ask))
    end}).Open()
    opened[1].Close()
    return function()
        assert(tool.frame:IsVisible(),"the tool window closed by itself")
        assert(page.frame:IsVisible(),"the settings window closed by itself")
        assert(dialog.frame:IsVisible(),"the question closed by itself")
    end
end)

-- An older addon can load after a newer one. Its copy must change nothing.
case("stale",18,function(_,newest)
    local lib,minor=LibStub("LibThatThat-1.0")
    if not ns.load or newest.NewWindow~=lib.NewWindow then return end
    local before={}
    for k,v in pairs(lib) do before[k]=v end
    ns.load(minor-1)
    local same,now=LibStub("LibThatThat-1.0")
    assert(same==lib and now==minor,"an older copy took over")
    for k,v in pairs(lib) do assert(before[k]==v,k.." was replaced") end
    for k in pairs(before) do assert(lib[k]~=nil,k.." was removed") end
end)
