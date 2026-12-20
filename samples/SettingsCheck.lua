-- Session-only choices. Both layouts edit the same practice settings.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local app="LTTReleaseCheck_Forms"
local function practice()
    local v={resets=0}
    local revision=0
    local function defaults()
        v.tint,v.estimate=true,false
        v.marks={bags=true,bank=false,merchant=true}
        revision=revision+1
    end
    defaults()
    local function locations(title,layout)
        return {kind="multi",title=title,layout=layout,choose="Choose locations",
            choices={{id="bags",title="Bags"},{id="bank",title="Bank"},{id="merchant",title="Merchant"}},
            disabled=function()if not v.tint then return "Turn on Icon tint to change locations." end end,
            get=function(id)return v.marks[id]end,
            set=function(id,on)v.marks[id]=on;revision=revision+1 end}
    end
    local items={{kind="check",title="Icon tint",help="Both layouts share your choices until reload.",
        get=function()return v.tint end,
        set=function(on)v.tint=on;revision=revision+1;v.window.Refresh()end},
        locations("Show marks in · Wrap"),locations("Show marks in · Expand","expand")}

    local registry=lib.NewSettingsRegistry()
    if registry then
        assert(registry.Register(app,{type="group",name="Practice",args={
            tools={type="group",inline=true,name="Trade tools",args={
                estimate={type="toggle",name="Show estimated value",
                    get=function()return v.estimate end,
                    set=function(_,on)v.estimate=on;revision=revision+1 end}}},
            reset={type="execute",name="Reset practice",confirm=true,
                confirmText="Restore Icon tint, Bags and Merchant? Bank and estimated value will turn off. Only this practice window changes.",
                func=function()defaults();v.resets=v.resets+1 end}}}))
        items[4]={bind={"tools"}}
        items[5]={bind={"tools","estimate"}}
        items[6]={bind={"reset"},confirmTitle="Reset",target=function()return revision end}
    end
    local page=assert(lib.NewFormPage({id="home",title="Home",app=app,registry=registry,
        scope=function()return app end,items=items}))
    v.window=assert(lib.NewSettingsWindow({app=app,title="LTT Forms",native=true,pages={page},
        scope=function()return registry and "Practice only · resets "..v.resets or "Practice only" end}))
    return v
end

SLASH_LTTFORMS1="/lttforms"
SlashCmdList.LTTFORMS=function()
    local v=ns.forms or practice()
    ns.forms=v
    v.launcher=v.launcher or lib.NewSettingsLauncher(v.window,{app=app,title="LTT Forms",action="Open practice settings"})
    v.window.Open("home")
end
