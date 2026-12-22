-- /lttcolor opens one window with host colors and one with the defaults.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local function open(title,rgb,x)
    local v={}
    local options={rgb=rgb}
    local function body(parent,width)
        if v.menu then return v.menu.Refresh(width) end
        local function add(y,o)
            local c=assert(lib.NewControl(parent,o))
            c.frame:SetPoint("TOPLEFT",0,-y)
            return c
        end
        v.menu=add(0,{kind="dropdown",width=180,choices={{id="one",title="Menu choice one"},{id="two",title="Menu choice two"}},
            get=function()return v.choice or "one" end,set=function(id)v.choice=id;v.menu.Refresh()end})
        v.question=assert(lib.NewConfirmation(v.window.frame))
        v.drawer=assert(lib.NewDrawer(v.window.frame,{back="Back",rgb=rgb,render=function()return 1 end}))
        v.copy=assert(lib.NewCopyWindow(nil,{native=true,rgb=rgb}))
        v.confirm=add(40,{kind="button",title="Confirmation",run=function()
            v.question.Open({title="Practice question",summary="Nothing changes.",label="Note",
                reason="Compare this fill with the window.",confirmTitle="OK",confirm=function()end})
        end})
        v.slide=add(80,{kind="button",title="Drawer",run=function()v.drawer.Open("practice","Practice drawer")end})
        v.text=add(120,{kind="button",title="Copy window",run=function()
            v.copy.Show("export","Practice copy","Practice text","Ctrl+C to copy")
        end})
        return 160
    end
    options.title,options.width,options.height=title,360,280
    options.popupRgb,options.render=rgb,function(parent,width)
        body(parent,width)
        return 160
    end
    v.window=assert(lib.NewWindow(options))
    v.window.frame:ClearAllPoints()
    v.window.frame:SetPoint("CENTER",x,0)
    return v
end

SLASH_LTTCOLOR1="/lttcolor"
SlashCmdList.LTTCOLOR=function()
    ns.colors=ns.colors or {open("Black",{0,0,0},-200),open("Default",nil,200)}
    for _,v in ipairs(ns.colors) do v.window.Open() end
end
