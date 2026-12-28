-- An addon that follows docs/SETTINGS-STANDARD.md, with one planted fault at a time.
local _,ns=...
local LAYOUT={headings="rule",actions="flow",maxWidth=600}

function ns.fixture(ctx,fault)
    local lib=LibStub("LibThatThat-1.0")
    local function is(name) return fault==name end
    local values,db={sound=1,channel="Master"},{profile={look={}},global={}}
    if is("start size") then db.profile.look.scale=1.5 end
    if is("start color") then db.profile.look.color={1,0,0} end
    if is("start theme") then db.profile.theme="black" end
    local themes=assert(lib.NewThemes({id="Fixture",addon="Fixture",saved=db.global,look=function() return db.profile.look end,
        get=function() return db.profile.theme end,set=function(v) db.profile.theme=v end,
        themes={{id="black",title="Black",style={["surface.panel.fill"]={0,0,0}}}}}))
    local notices=assert(lib.RegisterNotices("Fixture",{title="Fixture",saved=db.global}))
    if is("start notice") then assert(assert(lib.NoticeSettings("Fixture",{title="Fixture",saved=db.global})).SetLook({opacity=.5})) end
    local function field(o)
        local key=o.title
        o.get=o.get or function() return values[key] end
        o.set=o.set or function(v) values[key]=v end
        return o
    end
    local function check(title,help) return field({kind="check",title=title,help=help,get=function() return values[title] or false end}) end
    local function range(title,low,high,step,unit)
        return field({kind="range",title=title,min=low,max=high,step=step,unit=unit,exact=true,get=function() return values[title] or high end})
    end
    local function buttons(...)
        local list={}
        for i,t in ipairs({...}) do list[i]={title=t,run=function() end} end
        return {actions=list}
    end
    local function own(draw) return {create=function(parent) local f=CreateFrame("Frame",nil,parent);return draw(f) end} end
    local function words(text,x,high) return own(function(f)
        local t=f:CreateFontString(nil,"ARTWORK","GameFontHighlight");t:SetPoint("TOPLEFT",x,0);t:SetText(text)
        if high then t:SetSize(300,60) end
        return {frame=f,Refresh=function(w) f:SetSize(w,high or 20);return high or 20 end}
    end) end
    local function without(list,name) local out={};for _,x in ipairs(list) do if not (x.id==name) then out[#out+1]=x end end return out end
    local function page(o) o.items=o.items or {check("Something","Does something.")};return assert(lib.NewFormPage(o)) end

    local home={{heading="Feature"},{description="Choose what the addon does."},check("Turn it on","Turns the feature on."),
        range("Wait",1,30,1,"s"),{heading="Notices"},check("Show notices on screen","Shows a notice."),
        {heading="Minimap"},check("Show the minimap button","Opens the settings.")}
    local hide=function() return false end
    if is("blank text") then home[2].description=" " end
    if is("sounds word") then home[3].title="Play sounds" end
    if is("late start") then home[3]=own(function(f)
        local t=f:CreateFontString(nil,"ARTWORK","GameFontHighlight");t:SetPoint("TOPLEFT",0,-16);t:SetText("Low")
        return {frame=f,Refresh=function(w) f:SetSize(w,30);return 30 end} end) end
    if is("form gap") then home[3]={create=function(parent,reflow)
        local f=CreateFrame("Frame",nil,parent)
        local one,two=assert(lib.NewForm(f,{check("One","One.")},reflow,LAYOUT)),assert(lib.NewForm(f,{check("Two","Two.")},reflow,LAYOUT))
        return {frame=f,Refresh=function(w)
            local h=one.Refresh(w)
            one.frame:SetPoint("TOPLEFT");two.frame:SetPoint("TOPLEFT",0,-h-20)
            h=h+20+two.Refresh(w);f:SetSize(w,h);return h
        end} end} end
    if is("no minimap box") then table.remove(home,8);table.remove(home,7) end
    if is("box elsewhere") then table.insert(home,6,{heading="Other"}) end
    if is("box without a name") then home[6]={create=function(parent) return assert(lib.NewControl(parent,check("Show notices on screen"))) end} end
    if is("hidden notices box") then home[6].visible=hide end
    if is("yes and no") then home[3]=field({kind="choice",title="Turn it on",choices={{id="on",title="On"},{id="off",title="Off"}},get=function() return "on" end}) end
    if is("toast word") then home[3].title="Show toasts" end
    if is("minimap name") then home[3].title="Minimap button" end
    if is("empty row") then home[3]=own(function(f) return {frame=f,Refresh=function(w) f:SetSize(w,20);return 20 end} end) end
    if is("high row") then home[3]=words("One line",0,120) end
    if is("wide row") then home[3]=own(function(f)
        local t=f:CreateFontString(nil,"ARTWORK","GameFontHighlight");t:SetPoint("TOPLEFT");t:SetSize(680,20);t:SetText("Too wide")
        return {frame=f,Refresh=function(w) f:SetSize(w,20);return 20 end} end) end
    if is("own slider") then home[3]={create=function(parent) return assert(lib.NewControl(parent,field({kind="range",title="Speed",min=0,max=10,step=1,get=function() return 1 end}))) end} end
    if is("look on Home") then home[3]={create=function(parent,reflow) return assert(lib.NewLookSettings(parent,reflow,{fields={"scale"},get=function() return 1 end,set=function() end})) end} end
    if is("line in help") then home[3].help="Choose what the addon does for you." end
    if is("deep indent") then home[3]=own(function(f)
        local g=CreateFrame("Frame",nil,f);g:SetPoint("TOPLEFT");g:SetSize(300,20)
        local t=g:CreateFontString(nil,"ARTWORK","GameFontHighlight");t:SetPoint("TOPLEFT",16,0);t:SetText("Deep")
        return {frame=f,Refresh=function(w) f:SetSize(w,20);return 20 end} end) end
    if is("switch") then home[3].look="switch" end
    if is("no number box") then home[4].exact=nil end
    if is("hidden slider") then home[4].exact=nil;home[4].visible=function() return false end end
    if is("unit in title") then home[4].title="Wait (s)" end
    if is("long help") then home[3].help="Turns it on. It can also turn off." end
    if is("long text") then home[2].description="One is here. Two is here. Three is here." end
    if is("own line") then home[1].rule=true end
    if is("title again") then home[1].heading="Home" end
    if is("line again") then home[2].description="Choose what the addon does for you." end
    if is("sound picker on Home") then home[4]={create=function(parent,reflow) return assert(lib.NewSoundPicker(parent,{sounds={{id=1,title="Bell"}},get=function() return 1 end,set=function() end,play=function() end,reflow=reflow})) end} end
    if is("no notices section") then table.remove(home,6);table.remove(home,5) end
    if is("sound on Home") then home[4]=check("Play a sound","Plays it.") end
    if is("indent") then home[3]=words("Set in by the addon",16) end
    if is("short row") then home[3]=words("Two\nlines\nof\ntext",0,12) end
    if is("wrong style help") then
        home[3]={create=function(parent) return assert(lib.NewChoiceCards(parent,{{id="toast",title="Toast",description="A little one."},
            {id="warning",title="Warning",description="A large message in the center."}},function(id) return id=="toast" end,function() end)) end}
    end
    if is("inner gap") or is("inner indent") or is("inner narrow") or is("small gap") then
        home[3]={create=function(parent,reflow)
            local f=CreateFrame("Frame",nil,parent)
            local inner=assert(lib.NewForm(f,{check("One","One."),check("Two","Two.")},reflow,LAYOUT))
            inner.frame:SetPoint("TOPLEFT",is("inner indent") and 12 or 0,0)
            return {frame=f,Refresh=function(w)
                local h=inner.Refresh(is("inner indent") and w-12 or w)
                if is("inner narrow") then h=inner.Refresh(w-60) end
                if is("inner gap") then
                    local b=inner.rows[2].frame
                    b:ClearAllPoints();b:SetPoint("TOPLEFT",inner.rows[1].frame,"BOTTOMLEFT",0,-16);h=h+8
                end
                if is("small gap") then
                    local b=inner.rows[2].frame
                    b:ClearAllPoints();b:SetPoint("TOPLEFT",inner.rows[1].frame,"BOTTOMLEFT",0,-11);h=h+3
                end
                f:SetSize(w,h);return h
            end}
        end}
    end
    local tracker={buttons("Show sample"),{create=function(parent,reflow) return assert(lib.NewLookSettings(parent,reflow,{
        fields={"scale","color","opacity","textOpacity","iconOpacity","locked"},
        get=function(k) if k=="locked" then return false elseif k=="color" then return nil end return is("start surface") and k=="scale" and .8 or 1 end,
        strings=is("row renamed") and {Size="Zoom"} or is("button renamed") and {Move="Relocate"} or nil,
        set=function() end,move=function() end,resetPosition=function() end,defaults=function() end})) end}}
    if is("hidden look block") then tracker[2].visible=hide end
    if is("no sample") then tracker[1]=buttons("Demo") end
    if is("row twice") then tracker={buttons("Show sample"),range("Size",50,200,5,"%"),range("Size",50,200,5,"%")} end
    if is("other direction") then tracker={buttons("Show sample"),field({kind="choice",title="Stack direction",choices={{id="a",title="Above"},{id="b",title="Below"}},get=function() return "a" end})} end
    if is("no look block") then tracker={check("Show the tracker","Shows it.")} end
    if is("buttons above") then tracker={buttons("Show sample"),buttons("Move"),range("Size",50,200,5,"%")} end
    if is("buttons in rows") then tracker={buttons("Show sample"),range("Size",50,200,5,"%"),buttons("Reset position"),buttons("Move")} end
    if is("example last") then tracker={buttons("Show sample"),range("Size",50,200,5,"%"),field({kind="choice",title="Example",choices={{id="a",title="A"},{id="b",title="B"}},get=function() return "a" end})} end
    if is("own look rows") then tracker={buttons("Show sample"),range("Size",50,200,5,"%"),range("Text opacity",0,100,5,"%"),range("Background opacity",0,100,5,"%")} end
    if is("wrong step") then tracker={buttons("Show sample"),range("Size",50,200,10,"%")} end
    if is("wrong limit") then tracker={buttons("Show sample"),range("Size",25,200,5,"%")} end
    if is("row kind") then tracker={buttons("Show sample"),check("Size","Changes it.")} end
    if is("no unit") then tracker={buttons("Show sample"),range("Size",50,200,5)} end
    if is("old row name") then tracker={buttons("Show sample"),range("Scale",50,200,5,"%")} end
    if is("old button name") then tracker[1]=buttons("Preview") end
    if is("sample below") then tracker={range("Size",50,200,5,"%"),buttons("Show sample")} end
    if is("button order") then tracker={buttons("Show sample"),range("Size",50,200,5,"%"),buttons("Reset position","Move","Default look")} end
    if is("example") then tracker={field({kind="choice",title="Example",choices={{id="a",title="A"},{id="b",title="B"}},get=function() return "a" end}),check("Between","Between."),buttons("Show sample")} end
    local sound
    if is("sound words") then sound=page({id="sound",title="Sound",items={words("Sound cue",0),words("Volume channel",0),buttons("Test")}})
    else sound=page({id="sound",title="Sound",items={{create=function(parent,reflow) return assert(lib.NewSoundPicker(parent,{
        sounds={{id=1,title="Bell"}},get=function() return 1 end,set=function() end,channels={{id="Master",title="Master"}},
        getChannel=function() return "Master" end,setChannel=function() end,play=function() end,reflow=reflow})) end}}}) end
    local tabs={assert(themes.SettingsTab({})),assert(notices.SettingsTab({})),page({id="tracker",title="Tracker",items=tracker}),sound}
    if is("look on Notices") then tabs[2]=assert(notices.SettingsTab({after={{create=function(parent,reflow) return assert(lib.NewLookSettings(parent,reflow,{fields={"scale"},get=function() return 1 end,set=function() end})) end}}})) end
    if is("no Sound tab") then table.remove(tabs,4) end
    if is("no forms") then tabs[3]={id="tracker",title="Tracker",render=function(body)
        local t=body:CreateFontString(nil,"ARTWORK","GameFontHighlight");t:SetPoint("TOPLEFT");t:SetText("Drawn by hand");return 30 end} end
    if is("form layout") then tabs[3]={id="tracker",title="Tracker",render=function(body)
        local form=assert(lib.NewForm(body,tracker,nil,{maxWidth=600}));form.frame:SetPoint("TOPLEFT");return form.Refresh(600) end} end
    if is("no Theme tab") then table.remove(tabs,1) end
    if is("own Theme tab") then tabs[1]=page({id="theme",title="Theme"}) end
    if is("no Notices tab") then table.remove(tabs,2) end
    if is("empty tab") then tabs[3]=page({id="tracker",title="Tracker",items={{heading="Tracker",visible=hide}}}) end
    if is("no sound picker") then tabs[4]=page({id="sound",title="Sound",items={words("Sound cue",0),words("Volume channel",0),buttons("Play")}}) end
    if is("two forms") or is("wide form") or is("low form") or is("shifted form") then tabs[3]={id="tracker",title="Tracker",render=function(body,width)
        local form=assert(lib.NewForm(body,tracker,nil,LAYOUT))
        form.frame:SetPoint("TOPLEFT",is("shifted form") and 10 or 0,is("low form") and -12 or 0)
        local h=form.Refresh(is("wide form") and 690 or 600)
        if is("two forms") then
            local other=assert(lib.NewForm(body,{check("Two","Two.")},nil,LAYOUT))
            other.frame:SetPoint("TOPLEFT",0,-h-8);h=h+8+other.Refresh(600)
        end
        return h+20
    end} end
    if is("Sound not last") then tabs[3],tabs[4]=tabs[4],tabs[3] end
    if is("tab cannot load") then tabs[3]={id="tracker",title="Tracker",render=function() error("planted",0) end} end
    if is("theme breaks a tab") then local real=tabs[3].render;tabs[3]={id="tracker",title="Tracker",render=function(...)
        if db.profile.theme and db.profile.theme~="classic" then error("planted",0) end return real(...) end} end

    local report={{heading="Recording"},{description="Turn recording on and repeat the problem."},check("Enable debug recording","Records events."),
        {heading="Debug report"},buttons(is("report words") and "Open report" or "Show debug report"),{heading="Clear"},buttons("Clear recording")}
    if is("hidden report button") then report[5].visible=hide end
    local about={{heading="Fixture · Version 1.0"},{description="Shows the standard."},{heading="Getting started"},{description="Open the settings."},
        {heading="Libraries"},{description="Compare the included versions with the ones loaded for this session."}}
    if is("about words") then about[6].description="These are the libraries." end
    local cli={{heading="Commands"},{description="Enter commands in chat. Replace text in angle brackets with your own value."},
        {create=function(parent) return assert(lib.NewCommandList(parent,{{"/fixture","Opens the settings."},{"/fixture help","Lists the commands."}})) end},
        {heading="Find the right command"},{description=is("topic words") and "Ask for help." or "Use topic help for more options and examples."}}
    local bar=own(function(f)
        local s=assert(lib.NewStatus(f));s.frame:SetPoint("TOPLEFT")
        return {frame=f,Refresh=function(w) local h=s.Render(w,"info","Status",is("status word") and "Working" or "Not installed");f:SetSize(w,h);return h end}
    end)
    local link={bar,check(is("enable name") and "Use Other" or "Enable Other","Reads its list.")}
    if is("not in Integrations") then link={check("Use it","Uses it.")} end
    if is("status as text") then link[1]=words("Status · Available",0) end
    if is("row before enable") then table.insert(link,2,check("Something else","Else.")) end
    if is("no status") then table.remove(link,1) end
    local aboutTabs={page({id="summary",title="About",items=about}),page({id="cli",title="CLI",items=cli})}
    if is("no topic help") then table.remove(cli,5);table.remove(cli,4) end
    if is("no CLI tab") then aboutTabs[2]=nil end
    local help="Choose what the addon does for you."
    if is("no period") then help="Choose what the addon does" elseif is("toast page line") then help="Shows a toast for you." end
    if is("no page line") then help=nil elseif is("two sentences") then help="Choose what it does. Then use it."
    elseif is("long page line") then help="Choose what the addon does for you, and also when, where, how often and how loudly it does that for you." end
    local profiles=assert(lib.NewProfilesPage({read=function() return {owner=db,active="Default",character="Me",names={"Default"},deletable={}} end,apply=function() return true end}))
    if is("blank profiles") then profiles={id="profiles",title="Profiles",help="Choose a profile.",render=function() return 10 end} end
    local made
    local summary={id="summary",title="About",render=function(body,width)
        local v=made or assert(lib.NewAbout(body,is("wide About") and width or math.min(width,600),{{major="LibThatThat-1.0",minor=1}},{heading=is("about heading") and "Fixture 1.0" or "Fixture · Version 1.0",purpose="Shows the standard.",
            gettingStarted="Getting started",guide="Open the settings.",libraries="Libraries",library="Library",status="Status",
            libraryHelp="Compare the included versions with the ones loaded for this session.",embedded="Embedded",active="Active",missing="Missing",older="Older",newer="Newer",matching="Matching"}))
        made=v
        v.Refresh(is("wide About") and width or math.min(width,600))
        return v.height
    end}
    if not is("about words") then aboutTabs[1]=summary end
    local pages={
        page({id="home",title="Home",group="Setup",help=help,items=home}),
        page({id=is("not in Integrations") and "other" or "integrations/other",title="Other",group=is("not in Integrations") and "Setup" or "Integrations",help="Uses the other addon.",items=link}),
        assert(lib.NewTabbedPage({id="appearance",title="Appearance",group=is("wrong group") and "Setup" or "Display",help="Choose how it looks.",tabs=tabs})),
        page({id=is("page id") and "extras" or "advanced",title="Advanced",group="Addon",help="Record a problem.",items=report}),
        profiles,
        assert(lib.NewTabbedPage({id="about",title="About",group="Addon",help="See the version and the commands.",tabs=aboutTabs})),
    }
    if is("no Advanced page") then table.remove(pages,4) end
    if is("no Appearance page") then table.remove(pages,3) end
    if is("missing page") then table.remove(pages,2) end
    if is("page cannot load") then pages[2].render=function() error("planted",0) end end
    if is("blank page") then pages[1]=page({id="home",title="Home",group="Setup",help=help,items={{heading="Feature",visible=hide}}}) end
    if is("extra page") then table.insert(pages,1,page({id="more",title="More",group="Setup",help="Shows more."})) end
    local w=assert(lib.NewSettingsWindow({native=true,app="Fixture",title="Fixture",icon=not is("no icon") and "Interface/Icons/INV_Misc_QuestionMark" or nil,
        width=is("window size") and 900 or nil,height=is("window size") and 600 or nil,style=not is("unthemed window") and themes.Style() or nil,
        addonTitle=is("sidebar heading") and "Tools" or nil,scope=function() return is("no profile") and "Shared" or "Profile: Default" end,
        formLayout=not is("layout") and LAYOUT or {headings="rule",actions="flow",maxWidth=500},pages=pages}))
    assert(w.Open("home"))
    if is("theme cannot change") then
        for _,t in ipairs(LTTRecord.themes) do if t.view==themes then t.view=setmetatable({Select=function() return nil,"theme" end},{__index=themes}) end end
    end
    local addon={name="Fixture",title="Fixture",topicHelp=not is("topic help not listed"),minimap=true,sound=not is("sound not listed"),notices=not is("notices not listed"),noReport=is("report not listed"),pages={{title="Home"},{title="Other",integration=true},
        {title="Appearance",tabs=is("no Theme tab") and {"Notices","Tracker","Sound"} or is("no Notices tab") and {"Theme","Tracker","Sound"} or is("Sound not last") and {"Theme","Notices","Sound","Tracker"} or is("no Sound tab") and {"Theme","Notices","Tracker"} or {"Theme","Notices","Tracker","Sound"}},
        {title="Advanced",tabs=is("Debug not last") and {"Debug","More"} or nil},{title="Profiles"},{title="About",tabs={"About","CLI"}}}}
    if is("no Advanced page") then table.remove(addon.pages,4) end
    if is("no Appearance page") then table.remove(addon.pages,3) end
    if is("group order") then addon.pages[2],addon.pages[3]=addon.pages[3],addon.pages[2] end
    if is("no shared notices") or is("no shared theme") then addon.name="Other" end
    if is("no window") then addon.title="Other" end
    if is("box for data") then addon.enable={Other="no check box: only supplies data"} end
    return addon
end

-- The commands of the same addon, for docs/COMMANDS-STANDARD.md.
function ns.commandFixture(ctx,fault)
    local lib=LibStub("LibThatThat-1.0")
    local function is(name) return fault==name end
    local settings
    local copy=assert(lib.NewCopyWindow(nil,{native=true,style={}}))
    local ask=assert(lib.NewConfirmation(UIParent,{style={}}))
    local LIST={{"/fixture","Opens the window."},{"/fixture settings <page>",is("command text") and "Open settings." or "Open a settings page."},
        {"/fixture status","Show the current settings."},{"/fixture get <key>","Read a setting."},{"/fixture set <key> <value>","Change a setting."},
        {"/fixture demo","Show a sample tour."},{"/fixture debug on","Start recording. Use /fixture debug off to stop."},
        {"/fixture log","Open the debug report."},{"/fixture log clear","Ask to clear the recording."},{"/fixture help","List every command."},
        {"/fixture help looks","List the looks."}}
    if is("command order") then LIST[4],LIST[5]=LIST[5],LIST[4] end
    if is("own command last") then table.insert(LIST,11,{"/fixture extra","Does more."}) end
    if is("no help command") then table.remove(LIST,10) end
    if is("no slash") then table.insert(LIST,2,{"extra","Does more."}) end
    local function out(t) DEFAULT_CHAT_FRAME:AddMessage((is("no chat title") and "" or "[Fixture] ")..t) end
    local about=assert(lib.NewTabbedPage({id="about",title="About",group="Addon",help="See the commands.",tabs={
        assert(lib.NewFormPage({id="summary",title="About",items={{heading="Fixture"}}})),
        assert(lib.NewFormPage({id="cli",title="CLI",items={{create=function(parent) return assert(lib.NewCommandList(parent,LIST)) end}}})),
    }}))
    local home=assert(lib.NewFormPage({id="home",title="Home",items={{heading="Fixture"}}}))
    settings=assert(lib.NewSettingsWindow({native=true,app="Fixture",title="Fixture",pages={home,about},style=not is("no theme") and {} or nil}))
    SLASH_FIXTURE1="/fixture"
    SlashCmdList.FIXTURE=function(text)
        if text:find("^settings") then settings.Open("about")
        elseif text=="help" then
            for i,e in ipairs(LIST) do if not (is("short help") and i==3) then out(e[1].."  "..e[2]) end end
            if is("long help list") then out("Thanks for reading.") end
        elseif text=="status" then if not is("silent status") then out("size = 100") end
        elseif text:find("^get") or text:find("^set") then out(is("setting reply") and "What?" or "Unknown setting. Type /fixture help.")
        elseif text=="debug on" then out(is("debug reply") and "Recording." or "Debug recording is on. Type /fixture log to see the report.")
        elseif text=="debug off" then out("Debug recording is off.")
        elseif text=="log" then
            if not is("no report") then copy.Show("diagnostics",is("report title") and "Fixture log" or "Fixture debug report","text",
                is("report line") and "Copy it." or "Press Ctrl+A to select everything, then Ctrl+C to copy.") end
        elseif text=="log clear" then
            if not is("no question") then ask.Open({title=is("question title") and "Clear?" or "Clear the recording?",label="Recording",
                summary=is("long question") and "One. Two. Three." or "This removes the recorded events. Your settings stay.",
                confirmTitle=is("question button") and "Clear" or "Clear recording",cancelTitle="Cancel",
                confirm=function() if not is("silent clear") then out("Recording cleared.") end end}) end
        else out(is("unknown reply") and "Try again." or "Unknown command. Type /fixture help.") end
    end
    return {name="StandardCheck",title="Fixture",settings="/fixture settings"}
end
