-- Independent black-box observations. No standard fixture, assertions or policy imports.
local effects = {}
local function record(s) effects[#effects+1]=s end
local env = setmetatable({
    CreateFrame=function() record("frame") end,
    print=function() record("chat") end,
    SendChatMessage=function() record("send") end,
    DEFAULT_CHAT_FRAME={AddMessage=function() record("chat") end},
}, {__index=_G})
env._G=env
setfenv(assert(loadfile("vendor/LibStub.lua")),env)()
getmetatable(env).__newindex=function(t,k,v) record("global:"..k);rawset(t,k,v) end
local file=arg[1] or "LibThatThat-1.0.lua"
local function load()
    setfenv(assert(loadfile(file)),env)()
    return env.LibStub:GetLibrary("LibThatThat-1.0")
end
local lib,minor=load()
local first=lib.NewCopyWindow
local again=load()
local function joined(t) return table.concat(t,",") end
local function observe(name,value)
    -- Only bounded tokens from this harness are exported, never player strings.
    io.write(name,"\t",tostring(value),"\n")
end
observe("minor",minor)
local link="|Hspell:122|h[Frost Nova]|h"
observe("localReply",lib.FormatChatLine("Host","|r ",{link=link})=="|cff8ee6c2[Host]|r ||r "..link
    and lib.FormatChatLine("Host","before",{link=link.." extra"})==nil)
local history={}
local logger=assert(lib.NewLogger({addon="Host",entries=history,timestamp=function()return "00:00:00" end}))
logger.Debug("Test","hidden")
logger.Info("Test","recorded")
observe("logging",#history==1 and history[1]=="00:00:00 [Host] [INFO] [Test] recorded")
local view,reason=lib.NewSettingsWindow({app="App",title="App",pages={{id="page",title="Page"}}})
observe("home",tostring(view)..","..tostring(reason))
view,reason=lib.NewSettingsWindow({app="App",title="App",pages={{id="home",title="Home"}}})
observe("optional",tostring(view)..","..tostring(reason))
local lookups,lookup=0,env.LibStub.GetLibrary
env.LibStub.GetLibrary=function(...)
    lookups=lookups+1
    return lookup(...)
end
local _,err,page=lib.NewSettingsWindow({native=true,app="App",title="App",pages={{id="home",title="Home"}}})
local snapshot=lib.NewCopyWindow(nil,{native=true})
local plain=lib.NewFormPage({id="home",title="Home",items={{heading="Welcome"}}})
local blocked,why=lib.NewFormPage({id="home",title="Home",app="App",
    registry={Resolve=record,Subscribe=record},items={{bind={"settings","Profiles","reset"}}}})
env.LibStub.GetLibrary=lookup
observe("form",joined({tostring(plain and type(plain.render)),tostring(blocked),tostring(why),lookups}))
observe("independent",joined({err or "",page or "",tostring(snapshot and not snapshot.IsOpen()),lookups}))
observe("duplicate",lib==again and first==again.NewCopyWindow)

local paint={}
local function mark(s) paint[#paint+1]=s end
local function region(id)
    return {Show=function() mark(id.."+") end,Hide=function() mark(id.."-") end,
        SetAlpha=function(_,n) mark(id..tostring(n*100)) end}
end
local layers={fill=region("F"),edge=region("B"),accent=region("A"),text=region("T")}
lib.ApplySurface(layers,0,.75,.25)
layers.icon=region("I")
lib.ApplySurface(layers,0,.75,.25)
lib.ApplySurface(layers,.125,.75,.25)
observe("layers",joined(paint))
paint={}
lib.ApplySurface(layers,0,.75,.25,.5)
lib.ApplySurface(layers,1,.75,.25,0)
observe("edge",joined(paint))
paint={}
layers.icon={}
local bad=lib.ApplySurface(layers,1,.75,.25)
layers.icon=region("I")
local nan=lib.ApplySurface(layers,1,0/0,.25)
observe("invalid",joined({tostring(bad),tostring(nan),#paint}))

local events,owner,locked={},1,false
local function event(s) events[#events+1]=s end
local move,id,mode
move=lib.NewMove({
    owner=function() return owner end, locked=function() return locked end,
    preview=function(session) id=session;event("begin") end,
    stop=function() event("stop") end,
    candidate=function()
        if mode=="owner" then owner=owner+1 elseif mode=="lock" then locked=true end
        return {x=17}
    end,
    commit=function(p)
        event("write"..p.x)
        move.Done(id)
        error("storage changed before error")
    end,
    apply=function() event("restore") end,
    finish=function(done) event(done and "done" or "cancel") end
})
local old=move.Begin()
move.Cancel(old)
for _,transition in ipairs({"owner","lock","write"}) do
    mode,locked=transition,false
    local fresh=move.Begin()
    move.Done(old)
    event(tostring(move.Done(fresh)))
    move.Done(fresh)
end
observe("transactions",joined(events))

local gui={releases=0}
local function noop() end
function gui:Create(kind)
    if kind=="Frame" then
        return {SetLayout=noop,SetStatusText=noop,SetTitle=noop,SetWidth=noop,SetHeight=noop,
            children={},AddChild=function(w,b) w.children[1]=b end,SetCallback=function(w,k,f) w[k]=f end}
    end
    local raw={SetScript=function(e,k,v) e[k]=v end,GetScript=function(e,k) return e[k] end}
    self.editor=raw
    return {editBox=raw,SetMaxLetters=noop,SetLabel=noop,DisableButton=noop,
        SetText=function(_,s) raw.text=s end,GetText=function() return raw.text end,
        SetFocus=function() raw.focus=true end,HighlightText=function() raw.highlight=raw.text end}
end
function gui:Release(w)
    self.releases=self.releases+1
    if w.OnClose then w:OnClose() end
end
local a,b=lib.NewCopyWindow(gui),lib.NewCopyWindow(gui)
a.Show("export","A","A1","hint")
local stale=gui.editor.OnEscapePressed
b.Show("diagnostics","B","B1","hint")
local other=gui.editor
a.Show("export","A","A2","hint")
local latest=gui.editor
stale()
latest.text="typed"
latest.OnTextChanged(latest,true)
observe("selection",joined({tostring(latest.focus),latest.highlight,latest.text,other.text}))
latest.OnEscapePressed(latest)
observe("cleanup",joined({gui.releases,#latest.text,tostring(latest.OnTextChanged),other.text}))
b.Close()
observe("effects",joined(effects))

local inventory = {{major="LibThatThat-1.0", minor=2}, {major="AceExample-3.0", minor=6}}
local before = lib.LibraryVersions(inventory)
env.LibStub:NewLibrary("AceExample-3.0", 5)
local after = lib.LibraryVersions(inventory)
observe("versions", joined({before[1].embedded, before[1].active, before[1].status,
    before[2].status, after[2].active, after[2].status}))
