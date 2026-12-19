-- Optional integration check: pass an existing AceGUI-3.0 directory. No game or network.
-- Run its actual widget constructors, layouts, script callbacks and pool against frame doubles.
local root = assert(arg[1], "supply an AceGUI-3.0 directory") .. "/"
local errors, focus = {}, nil
function geterrorhandler() return function(e) errors[#errors+1]=e end end
function table.wipe(t) for k in pairs(t) do t[k]=nil end return t end
wipe=table.wipe
local function noop() end
PlaySound=noop
OKAY, ACCEPT, CLOSE = "Okay","Accept","Close"
local frame={}
local function fire(f,event,...)
    if f.scripts[event] then f.scripts[event](f,...) end
end
function CreateFrame(kind,name,parent)
    local f=setmetatable({name=name,parent=parent,scripts={},shown=true,text=""}, {
        __index=function(_,k) return frame[k] or (k:match("^%u") and noop or nil) end})
    if name then _G[name]=f end
    if kind=="ScrollFrame" then _G[name.."ScrollBar"]=CreateFrame("Slider") end
    return f
end
function frame:GetScript(k) return self.scripts[k] end
function frame:SetScript(k,v) self.scripts[k]=v end
function frame:GetName() return self.name end
function frame:GetParent() return self.parent end
function frame:CreateFontString() return CreateFrame("FontString") end
function frame:CreateTexture() return CreateFrame("Texture") end
function frame:SetText(t)
    self.text=t or ""
    fire(self,"OnTextChanged",false)
    fire(self,"OnTextSet")
end
function frame:GetText() return self.text end
function frame:GetFontString() return self:CreateFontString() end
function frame:GetStringHeight() return 14 end
function frame:GetStringWidth() return #self.text*7 end
function frame:GetNumLetters() return #self.text end
function frame:HighlightText(a,b) self.selected=not a and not b end
function frame:SetFocus() focus=self;fire(self,"OnEditFocusGained") end
function frame:ClearFocus() if focus==self then focus=nil;fire(self,"OnEditFocusLost") end end
function frame:IsShown() return self.shown end
function frame:Show() if not self.shown then self.shown=true;fire(self,"OnShow") end end
function frame:Hide() if self.shown then self.shown=false;fire(self,"OnHide") end end
function frame:GetWidth() return self.w or 600 end
function frame:GetHeight() return self.h or 400 end
function frame:SetWidth(w) self.w=w;fire(self,"OnSizeChanged") end
function frame:SetHeight(h) self.h=h;fire(self,"OnSizeChanged") end
UIParent=CreateFrame("Frame")
dofile("vendor/LibStub.lua")
dofile(root.."AceGUI-3.0.lua")
for _,name in ipairs({"Container-Frame","Widget-EditBox","Widget-MultiLineEditBox"}) do
    dofile(root.."widgets/AceGUI"..name..".lua")
end
dofile("LibThatThat-1.0.lua")
local gui=LibStub("AceGUI-3.0")
local controller=assert(LibStub("LibThatThat-1.0").NewCopyWindow(gui))
for _,kind in ipairs({"diagnostics","quick","export","quick"}) do
    local text=kind=="quick" and "12360" or "first\nsecond"
    assert(controller.Show(kind,"Host",text,"Copy"))
    local edit=assert(focus)
    assert(edit.selected and edit:GetText()==text)
    edit:SetText("overwritten")
    assert(edit:GetText()==text)
    fire(edit,"OnEscapePressed")
    assert(edit:GetText()=="" and not focus)
    local widget=gui:Create(kind=="quick" and "EditBox" or "MultiLineEditBox")
    assert(widget==edit.obj)
    widget:SetText("next host")
    assert(widget:GetText()=="next host")
    gui:Release(widget)
end
assert(#errors==0,table.concat(errors,"\n"))
print("AceGUI copy smoke passed",root)
