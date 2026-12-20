-- Test double for the addon's old embedded provider. The harness supplies LibStub.
local _, ns = ...
local partial = LibStub:NewLibrary("LibThatThat-1.0", 14)
if partial then
    function partial.NewTracker(parent, options)
        local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        b:SetSize(240, 20)
        local view = {frame=b, rows={{title=b:GetFontString()}}}
        function view.Refresh()
            local row = options.items()[1]
            b:SetShown(row ~= nil)
            if row then
                b:SetText(row.title)
                b:SetScript("OnClick", function() options.select(row.id) end)
            end
            return true
        end
        return view
    end
end
function ns.LTTProvider(minimum, method)
    local lib, minor = LibStub:GetLibrary("LibThatThat-1.0", true)
    if not lib then return nil, "missing" end
    if minor < minimum then return nil, "older" end
    if type(lib[method]) ~= "function" then return nil, method end
    return lib, minor
end
