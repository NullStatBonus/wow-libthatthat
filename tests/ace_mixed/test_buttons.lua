-- Two copies lend their look to the same pooled Ace button. The button must come back unchanged.
local ct=...

ct.test("mixed Ace buttons share one lent face and return to Ace unchanged",function(ctx)
    local gui,old=LibStub("AceGUI-3.0"),LibStub("LibThatThat-1.0")
    local made={}
    local create=gui.Create
    gui.Create=function(self,kind,...)
        local widget=create(self,kind,...)
        if kind=="Button" then made[#made+1]=widget end
        return widget
    end
    local function state(b)
        local r,g,blue=b:GetFontString():GetTextColor()
        return {b:GetScript("OnEnable"),b:GetScript("OnDisable"),b:GetHighlightTexture():GetAlpha(),r,g,blue}
    end
    local function same(b,want,when)
        local now=state(b)
        for i=1,6 do ctx.eq(now[i],want[i],when.." "..i) end
    end
    local plain=gui:Create("Button")
    local button=plain.frame
    local before=state(button)
    gui:Release(plain)

    local function open(lib,app)
        LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable(app,{type="group",name=app,args={
            go={type="group",name="Go",args={act={type="execute",name="Refresh",func=function() end}}}}})
        local v=assert(lib.NewSettingsWindow({app=app,title=app,pages={
            {id="home",title="Home",render=function() return 40 end},{id="go",title="Go"}}}))
        local from=#made
        assert(v.Open("go"))
        ctx.eq(#made,from+1,"one Ace button")
        ctx.eq(made[#made].frame,button,"Ace reused the button")
        ctx.eq(button:GetHighlightTexture():GetAlpha(),0,"the button is dressed")
        return v
    end
    local a=open(old,"First")
    local face=assert(old.aceFaces[button])
    local pieces=#{button:GetRegions()}
    assert(a.Open("home"))
    same(button,before,"after the older copy")

    ctx.ns.loadNewer()
    local lib,minor=LibStub("LibThatThat-1.0")
    ctx.eq(minor,ctx.ns.minor+1)
    local b=open(lib,"Second")
    ctx.eq(lib.aceFaces[button],face,"both copies share the lent face")
    ctx.eq(#{button:GetRegions()},pieces,"no second set of textures")
    assert(b.Open("home"))
    same(button,before,"after the newer copy")
    -- The older window still works, and leaves nothing behind.
    assert(a.Open("go"))
    ctx.eq(made[#made].frame,button,"Ace reused the button")
    ctx.ok(button:IsVisible() and a.pane.lines[1]:IsVisible(),"the older window shows its row")
    assert(a.Open("home"))
    same(button,before,"after both copies")
end)
