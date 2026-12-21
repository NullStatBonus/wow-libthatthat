-- Strict frame double. Enough font metrics to catch wrapping and stale layout.
local frame = {}
local function create(kind, name, parent, template)
    assert(not name)
    return setmetatable({kind=kind, template=template, parent=parent, scripts={}, shown=true}, {__index=frame})
end
function frame:CreateTexture(_,layer)
    local t=create("Texture",nil,self)
    if layer=="BACKGROUND" then self.background=t end
    return t
end
function frame:CreateFontString() return create("FontString", nil, self) end
function frame:SetFontString(text) self.fontString=text end
function frame:GetParent() return self.parent end
function frame:SetWidth(v) self.width=v end
function frame:SetHeight(v) self.height=v end
function frame:SetSize(w,h) self.width,self.height=w,h end
function frame:SetPoint(...) self.point={...} end
function frame:GetPoint() return unpack(self.point) end
function frame:SetFrameStrata(v) self.strata=v end
function frame:SetClampedToScreen(v) self.clamped=v end
function frame:EnableMouse(v) self.mouse=v end
function frame:ClearAllPoints() self.point=nil end
function frame:SetAllPoints() end
function frame:SetColorTexture(...) self.color={...} end
function frame:SetDrawLayer(layer) self.layer=layer end
function frame:SetHighlightTexture() end
function frame:SetTexture(v) self.texture=v end
function frame:SetTextColor() end
function frame:SetAlpha(a) self.alpha=a end
function frame:SetJustifyH() end
function frame:SetWordWrap(v) self.wrap=v end
function frame:SetText(v)
    self.text=v
    if self.fontString then self.fontString:SetText(v) end
end
function frame:GetStringWidth() return #self.text*7 end
function frame:GetWidth() return self.width end
function frame:GetStringHeight()
    assert(self.width > 0 and self.wrap)
    return math.ceil(#self.text*7/self.width)*14
end
function frame:HookScript(key,fn)
    assert(not self.scripts[key])
    self:SetScript(key,fn)
end
function frame:GetLeft() return self.left end
function frame:GetRight() return self.right end
function frame:GetHeight() return self.height end
function frame:GetTop() return self.top end
function frame:GetEffectiveScale() return self.scale end
function frame:SetScript(key,fn) self.scripts[key]=fn end
function frame:SetEnabled(v) self.enabled=v end
function frame:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function frame:IsEnabled() return self.enabled~=false end
function frame:SetShown(state) self.shown=state end
function frame:Hide() self:SetShown(false) end
function frame:Show() self:SetShown(true) end
function frame:Click() self.scripts.OnClick(self) end

return function(lib, ns, name)
    local original = CreateFrame
    CreateFrame = create
    local root = create("Frame")
    local panel,targets = lib.NewPanel(root,{0,0,0})
    assert(panel and targets.fill.color[1]==0)
    assert(lib.ApplySurface(targets,0,.5,.9) and not targets.fill.shown)
    local entries = {{id="one",title="First",description=string.rep("Long text ",12)},
        {id="two",title="Second",description="Short"}}
    local picked,calls = "one",0
    local deck = assert(lib.NewChoiceCards(panel,entries,
        function(id) return picked==id end,
        function(id) picked=id calls=calls+1 end))
    local wide = deck.Refresh(600)
    local first,second = unpack(deck.buttons)
    assert(first.height==second.height and wide==first.height)
    first:Click()
    second:Click()
    assert(calls==1 and picked=="two")
    local narrow = deck.Refresh(210)
    assert(narrow==first.height*2+8 and narrow>wide and second.mark.shown)
    assert(calls==1)
    local render = assert(lib.NewFeaturePage(entries))
    local target
    assert(render(panel,310,{Select=function(id) target=id end})>0 and not target)
    local review = create("Button", nil, root)
    local labels = {skip="Skip", back="Back", next="Next", finish="Done"}
    local steps = {
        {id="today", target=root, title="Today", text="Compare routes"},
        {id="review", target=review, side="LEFT", title="Review", text="Click Review", action=true},
        {id="profit", target=root, title="Profit", text=string.rep("Estimate ", 40)},
    }
    local page, closed, last
    assert(not lib.NewTutorial(root, 299, steps, labels))
    assert(not lib.NewTutorial(root, 300, {steps[1],steps[1]}, labels))
    local tour = assert(lib.NewTutorial(root, 300, steps, labels,
        function(id) page=id end, function(done,id) closed,last=done,id end))
    local tip, buttons = tour.frame, tour.buttons
    assert(not tip.shown and not tour.Next() and not tour.Advance("review"))
    tour.Start()
    local height = tip.height
    assert(page=="today" and tip.shown and tip.clamped and not buttons.back.shown)
    buttons.next:Click()
    assert(page=="review" and tip.point[2]==review and tip.point[1]=="RIGHT")
    assert(not buttons.next.shown and not tour.Next() and not tour.Advance("wrong"))
    assert(tour.Advance("review") and not tour.Advance("review"))
    assert(tip.height>height and buttons.next.text=="Done" and buttons.next.shown)
    buttons.back:Click()
    assert(page=="review" and not review.scripts.OnClick)
    buttons.skip:Click()
    assert(closed==false and last=="review" and not tip.shown and not tour.Skip())
    assert(tour.Start() and tour.Next() and tour.Advance("review"))
    buttons.next:Click()
    assert(closed and last=="profit" and not tip.shown and not tip.point)
    local sample = {}
    assert(loadfile("samples/SellThatTutorial.lua"))("SellThat", sample)
    for route, report in ipairs({"sell", "vendor", "buy"}) do
        local card = {net=create("FontString", nil, root), open=review, itemID=2589}
        local view = {today={cards={[route]=card}}, head={profit=create("Button", nil, root)}}
        function view:SetPage(key) self.page=key end
        function view:TodayReview(key, item)
            assert(key==report and item==card.itemID)
            self:SetPage(key)
        end
        local guide = assert(sample.NewReportTutorial(root, view, route))
        assert(guide.Start() and guide.frame.point[2]==card.net)
        assert(guide.Next() and guide.frame.point[2]==review)
        assert(guide.buttons.next.shown)
        guide.buttons.next:Click()
        assert(view.page==report and guide.frame.point[2]==view.head.profit)
        assert(guide.Back() and view.page=="today")
        view:SetPage(report)
        assert(guide.Advance("review") and guide.frame.point[2]==view.head.profit)
        assert(guide.Back() and view.page=="today")
        card.itemID=nil
        assert(not guide.Start() and not guide.frame.shown)
    end
    local value, writes, blocked = "toast", 0, true
    local host = {
        alerts="Notifications", scope="Current profile", about="About", version=name.." 1",
        options={
            {id="toast", title="Compact toast", description="Keep the world visible while you play."},
            {id="chat", title="Chat", description=string.rep("Long localized description ", 8)},
        },
        read=function() return value end,
        choose=function(v)
            if blocked then return false end
            writes, value = writes+1, v
        end,
        labels={libraries="Library versions", embedded="Embedded", active="Active",
            missing="Missing", older="Older", newer="Newer", matching="Matching"},
    }
    assert(not lib.NewSettings(root, 399, {}))
    local pages = {}
    for _,id in ipairs({"about","profiles","home","features","advanced"}) do
        pages[#pages+1]={id=id,title=id,scope="Scope"}
    end
    local ordered=assert(lib.NewSettings(root,500,pages))
    assert(ordered.tree.buttons.home.mark.shown and pages[1].id=="about")
    assert(not lib.NewChoices(root, 340, {host.options[1],host.options[1]}, host.read, host.choose))
    assert(not lib.NewToastStack(root, 280, 0))
    assert(not lib.LibraryVersions({{major="a",minor=-1}}))
    assert(not lib.VersionReport({{major="Ace",minor=3,revision=false}}))
    assert(not lib.VersionReport({{major="Ace",minor=3,sha256="wrong"}}))
    assert(ns.LibThatThatPins[1].minor==17 and #ns.LibThatThatPins[1].sha256==64)
    local ace = "Ace"..name.."-3.0"
    ns.LibThatThatPins[2] = {major=ace, minor=7}
    local pages, choices, stack, about = ns.presentation(root, create("Frame"), 640, host)
    local chat, toast = choices.buttons.chat, choices.buttons.toast
    assert(writes==0 and toast.mark.shown and not chat.mark.shown and chat.height>toast.height)
    chat:Click()
    assert(writes==0 and toast.mark.shown)
    blocked=false
    chat:Click()
    assert(writes==1 and chat.mark.shown and not toast.mark.shown)
    value="toast"
    choices.Refresh()
    assert(toast.mark.shown and writes==1)
    pages.tree.buttons.about:Click()
    assert(pages.content.about.parent.shown and not pages.content.alerts.parent.shown)
    assert(not pages.Select("bad") and pages.tree.buttons.about.mark.shown)
    assert(about.title.text:find("Embedded 17  Active 17") and not about.detail.shown)
    assert(ns.versionReport():find("status=missing"))
    LibStub:NewLibrary(ace, 6)
    about.toggle:Click()
    assert(about.detail.shown and about.detail.text:find("Older"))
    LibStub:NewLibrary(ace, 7)
    assert(ns.versionReport():find("active=7 status=matching"))
    LibStub:NewLibrary(ace, 8)
    about.Refresh()
    assert(about.detail.text:find("Newer") and ns.versionReport():find("embedded=7 active=8 status=newer"))
    local first={text=string.rep("Reagent ",40),icon=12360,accent={1,0.5,0}}
    assert(stack.Render({first,{text="Second"}},0,0.9,0.5))
    local a,b = unpack(stack.rows)
    assert(a.height>44 and a.icon.width==28 and a.icon.alpha==0.5 and not a.fill.shown)
    assert(not a.accent.shown and a.message.alpha==0.9)
    assert(b.point[2]==a and b.point[5]==-8 and stack.height==a.height+8+b.height)
    assert(not stack.Render({first,{text=""}},1,1,1) and b.message.text=="Second")
    assert(not stack.Render({first,first,first,first,first},1,1,1))
    assert(stack.Render({first},0.8,1,1) and a.accent.shown and a.fill.alpha==0.8)
    assert(stack.rows[1]==a and not b.shown and b.message.text=="")
    assert(stack.Render({{text="No icon"}},1,1,1))
    assert(not a.icon.shown and not a.accent.shown and a.message.width==264)
    assert(stack.Render({},1,1,1) and not a.shown and stack.height==0)
    local count = 0
    local action = {id="preview", title="Preview", run=function() count=count+1 end}
    assert(not lib.NewActions(root, 440, {action,action}))
    local actions = assert(lib.NewActions(root, 440, {action}))
    assert(actions.buttons.preview.width<=112)
    actions.buttons.preview:Click()
    assert(count == 1)
    local screen = UIParent
    UIParent = create("Frame")
    UIParent.scale, UIParent.right, UIParent.top = 1, 1200, 800
    local host = create("Frame")
    host.height = 360
    host.scale, host.left, host.right, host.top = 2, 0, 260, 500
    local options = {title="Panel", width=320, height=300, background=0}
    local function invalid(key, bad)
        local old = options[key]
        options[key] = bad
    invalid("closeStyle", "other")
        assert(not lib.NewCompanionWindow(host, options) and not next(host.scripts))
        options[key] = old
    end
    invalid("width", 319)
    invalid("background", 1.5)
    invalid("detailHeight", 240)
    invalid("settings", {})
    invalid("tabs", {})
    invalid("actions", {action,action})
    invalid("onPage", true)
    invalid("scrollStep", 32)
    local panel = assert(lib.NewCompanionWindow(host, options))
    assert(not panel.close.template and panel.close.text=="×")
    local native=assert(lib.NewCompanionWindow(host,{title="Native",width=320,height=300,closeStyle="blizzard"}))
    assert(native.close.template=="UIPanelCloseButton")
    native.Close()
    local oldTip,oldClose = GameTooltip,CLOSE
    GameTooltip = {
        SetOwner=function(self,owner) self.owner=owner end,
        IsOwned=function(self,owner) return self.owner==owner end,
        SetText=function(self,text) self.text=text end,
        assert(panel.close.background.color[1]==.46)
        Show=function(self) self.shown=true end,
        Hide=function(self) self.shown=false end,
        assert(panel.close.background.color[1]==.14)
    }
    for _,text in ipairs({"Close","Schließen","閉じる"}) do
        CLOSE=text
        assert(panel.close.background.color[1]==.14)
        panel.close.scripts.OnEnter(panel.close)
        assert(GameTooltip.shown and GameTooltip.text==text)
        GameTooltip.owner=host
        panel.close.scripts.OnLeave(panel.close)
        assert(GameTooltip.shown)
        panel.close.scripts.OnEnter(panel.close)
        panel.close.scripts.OnHide(panel.close)
        assert(not GameTooltip.shown)
    end
    GameTooltip,CLOSE=oldTip,oldClose
    assert(panel.side=="RIGHT" and panel.frame.point[5]==-100)
    assert(panel.content.width==296 and panel.content.height==244)
    host.height=220
    panel.Refresh()
    assert(panel.frame.height==220 and panel.content.height==164)
    host.height=360
    panel.Refresh()
    assert(panel.frame.height==300 and panel.content.height==244)
    assert(panel.SetBackground(1) and not panel.SetBackground(-1))
    host.scale=2.5
    panel.Refresh()
    assert(not panel.frame.shown and not panel.side)
    host.scale, host.left, host.right, host.top = 2, 340, 570, 100
    host.scripts.OnSizeChanged()
    assert(panel.side=="LEFT" and panel.frame.point[5]==200)
    host.top=nil
    panel.Refresh()
    assert(not panel.frame.shown and not panel.side)
    UIParent = screen
    CreateFrame = original
end
