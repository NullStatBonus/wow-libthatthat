local ct=...
-- The game can run OnSizeChanged inside a size read (CheckThat size.anchoredThenRead).
-- Repeat that here, so the check does not depend on the simulator version.
local function pending(frame)
    local width=frame.GetWidth
    frame.GetWidth=function(self,...)
        self.GetWidth=width
        self:GetScript("OnSizeChanged")(self,width(self,...),self:GetHeight())
        return width(self,...)
    end
end
local function settings(render,report)
    return assert(LibStub("LibThatThat-1.0").NewSettingsWindow({native=true,app="Resize",title="Resize",
        pages={{id="home",title="Home",render=render}},
        recovery={message=function(_,title) return "Could not load "..title end,retry="Retry",report=report}}))
end

ct.test("#122 a settings page draws once when a size read reports a resize",function(ctx)
    local draws=0
    local view=settings(function() draws=draws+1;return 10 end)
    pending(view.frame)
    ctx.ok(view.Open("home"))
    ctx.eq(draws,1)
    view.frame:GetScript("OnSizeChanged")(view.frame)
    ctx.eq(draws,2,"a later resize still draws")
end)

ct.test("#122 a failed settings page keeps its message and Retry",function(ctx)
    local draws,reports,broken=0,0,true
    local view=settings(function() draws=draws+1;if broken then error("broken") end;return 10 end,
        function() reports=reports+1 end)
    pending(view.frame)
    view.Open("home")
    ctx.same({draws,reports},{1,1})
    ctx.ok(view.status and view.status.frame:IsVisible(),"the failure message stays")
    broken=false
    ctx.ok(view.Retry())
    ctx.eq(draws,2)
end)

ct.test("#122 a window draws once when a size read reports a resize",function(ctx)
    local draws=0
    local view=assert(LibStub("LibThatThat-1.0").NewWindow({title="Resize",
        render=function() draws=draws+1;return 10 end}))
    view.Open()
    draws=0
    pending(view.frame)
    view.Refresh()
    ctx.eq(draws,1)
    view.frame:GetScript("OnSizeChanged")(view.frame)
    ctx.eq(draws,2,"a later resize still draws")
end)

ct.test("#122 a window uses the size that the nested resize leaves",function(ctx)
    local width
    local view=assert(LibStub("LibThatThat-1.0").NewWindow({title="Resize",width=600,height=300,
        render=function(_,w) width=w;return 10 end}))
    view.Open()
    local get=view.frame.GetHeight
    view.frame.GetHeight=function(self)
        self.GetHeight=get
        self:SetWidth(420)
        self:GetScript("OnSizeChanged")(self)
        return get(self)
    end
    view.Refresh()
    ctx.eq(width,370)
end)

ct.test("#122 a failed size read does not stop later draws",function(ctx)
    local draws=0
    local function render() draws=draws+1;return 10 end
    local window=assert(LibStub("LibThatThat-1.0").NewWindow({title="Resize",render=render}))
    window.Open()
    local page=settings(render)
    ctx.ok(page.Open("home"))
    for name,view in pairs({window=window,settings=page}) do
        local get=view.frame.GetWidth
        view.frame.GetWidth=function() error("size") end
        pcall(view.frame:GetScript("OnSizeChanged"),view.frame)
        view.frame.GetWidth=get
        -- A settings page keeps its failure message until Retry.
        if view.Retry then view.Retry() end
        draws=0
        view.frame:GetScript("OnSizeChanged")(view.frame)
        ctx.eq(draws,1,name)
    end
end)
