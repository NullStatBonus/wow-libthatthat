-- All plan data is local practice data. No chat, saved variables or game actions.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local plans={
    ["TRAIL-17"]="Trail supplies · 7 checks",
    ["RIVER-24"]="River crossing · 4 checks",
}
local function practice()
    local v={writes=0}
    local copy=assert(lib.NewCopyWindow(nil,{native=true,selectTitle="Select all"}))
    local function report()
        copy.Show("diagnostics","Practice report","Practice report\nImported plans · "..v.writes,
            "Copy with Ctrl+C or ⌘C. Escape returns to the draft.")
    end
    local function bind(body)
        v.guide=lib.NewStatus(body)
        v.paste=assert(lib.NewMultiline(body,{mode="paste",maxBytes=80,
            submitTitle="Import",cancelTitle="Cancel",limitReason="Over 80 bytes. Shorten the code.",
            invalidReason="Check the plan code.",
            validate=function(code)
                if code==v.last then return false,"Already imported · "..code end
                if plans[code] then return true,plans[code].." · ready to import" end
                return false,"Invalid code. Try TRAIL-17 or RIVER-24."
            end,
            commit=function(code)
                v.last,v.writes=code,v.writes+1
                v.window.Refresh()
            end}))
        v.recent=assert(lib.NewControl(body,{kind="dropdown",title="Choose a recent plan",
            choices={{id="TRAIL-17",title=plans["TRAIL-17"]},{id="RIVER-24",title=plans["RIVER-24"]}},
            get=function()return nil end,
            set=function(code)
                v.paste.SetDraft(code)
                v.paste.Focus()
            end}))
        v.report=assert(lib.NewControl(body,{kind="button",title="Open practice report",run=report}))
        v.guide.frame:SetPoint("TOPLEFT")
        v.recent.frame:SetPoint("TOPLEFT",v.guide.frame,"BOTTOMLEFT",0,-12)
        v.paste.frame:SetPoint("TOPLEFT",v.recent.frame,"BOTTOMLEFT",0,-12)
        v.report.frame:SetPoint("TOPLEFT",v.paste.frame,"BOTTOMLEFT",0,-12)
    end
    v.window=assert(lib.NewWindow({title="Import a plan",width=490,height=450,
        status=function()
            if v.last then return "Imported · "..v.last.."   ·   "..v.writes.." saved for this session" end
            return "Paste a code or choose a recent plan."
        end,
        render=function(body,width)
            if not v.paste then bind(body) end
            local h=v.guide.Render(width,"info","Practice only",
                "Type TRAIL-17. Open the practice report and press Escape. Your cursor should return to the code. Import it twice. Only the first attempt should work.")
            return h+v.recent.Refresh(width)+v.paste.Refresh(width)+v.report.Refresh(width)+36
        end}))
    return v
end
SLASH_LTTIMPORT1="/lttcheck17"
SlashCmdList.LTTIMPORT=function()
    ns.import=ns.import or practice()
    ns.import.window.Open()
end
