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
