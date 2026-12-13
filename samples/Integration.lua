-- Load after the generated Versions.lua. The host owns parent frames, strings
-- and data access. Reuse the returned controls through profile changes.
local _, ns = ...
local stub = _G.LibStub
if type(stub) ~= "table" or type(stub.GetLibrary) ~= "function" then return end
local lib, minor = stub:GetLibrary("LibThatThat-1.0", true)
if type(minor) ~= "number" or minor < 3 or not lib or not lib.NewSettings then return end

function ns.presentation(settings, anchor, width, host)
    local pages = assert(lib.NewSettings(settings, width, {
        {id="alerts", title=host.alerts, scope=host.scope},
        {id="about", title=host.about, scope=host.version},
    }))
    local choices = assert(lib.NewChoices(pages.content.alerts, pages.width,
        host.options, host.read, host.choose))
    local stack = assert(lib.NewToastStack(anchor, 280, 4))
    local about = assert(lib.NewAbout(pages.content.about, pages.width,
        ns.LibThatThatPins, host.labels))
    pages.content.about:SetScript("OnShow", about.Refresh)
    pages.content.alerts:SetScript("OnShow", choices.Refresh)
    return pages, choices, stack, about
end

function ns.versionReport()
    return lib.VersionReport(ns.LibThatThatPins)
end

-- Call once when MerchantFrame exists. The addon supplies its own render
-- function, including a fresh page count and status on each tab change.
function ns.merchant(merchantFrame, settings, render)
    if not lib.NewCompanionWindow then return end
    local panel, tour
    local function draw(page)
        render(panel, panel.tab, page)
    end
    panel = assert(lib.NewCompanionWindow(merchantFrame, {
        title="Merchant review", width=460, height=400, background=.94,
        settings={title="Settings", run=settings},
        tabs={{id="review", title="Review"}, {id="keep", title="Marked to keep"}},
        onTab=function() draw(1) end, onPage=draw,
        scroll=true, scrollStep=32, detailHeight=72, status=true,
        actions={
            {id="refresh", title="Recheck", run=function() draw(panel.page) end},
            {id="guide", title="Walkthrough", run=function() tour.Start() end},
        },
    }))
    tour = assert(lib.NewTutorial(panel.frame, 310, {
        {id="keep", target=panel.tabs.keep, title="Marked to keep",
            text="This tab lists protected stacks.", side="BOTTOM"},
        {id="refresh", target=panel.actions.refresh, title="Recheck",
            text="Refresh this list after your bags change.", side="TOP"},
    }, {skip="Skip", back="Back", next="Next", finish="Finish"}))
    panel.frame:SetScript("OnHide", tour.Skip)
    panel.frame:SetScript("OnShow", function() draw(1) end)
    if panel.frame:IsVisible() then draw(1) end
    return panel, tour
end
