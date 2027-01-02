-- LTT Guide Lab: a temporary addon to judge the guide of LibThatThat in the game. It is not part of a release.
local folder,ns=...
local lib=LibStub("LibThatThat-1.0")
ns.lib=lib
local function has(t,name) return type(t)=="table" and type(t[name])=="function" end
ns.slot=has(C_Map,"SetUserWaypoint") and has(C_Map,"GetUserWaypoint") -- only WoW Forever has a waypoint of the game
local noteKinds={"area","numbers","icons","labels","danger","detour"}
local db,char
local guide,second,notices
local secondSettings={}

local function scenario() return ns.scenarios[db.current] end
ns.Scenario=scenario
function ns.Result(id)
    db.results[id]=db.results[id] or {}
    return db.results[id]
end
function ns.Redraw() if ns.panel then ns.panel.Refresh() end end
-- Tell the player what happened, in the panel and as a shared notice.
local function say(title,detail,kind)
    ns.message={kind=kind or "info",text=detail}
    notices.Send({type="lab",key="lab",title=title,detail=detail,urgency=kind=="warning" and "high" or "normal"})
    ns.Redraw()
end
ns.Say=say
-- The second guide uses the same choices, but only the first one records the path.
function ns.Apply()
    wipe(secondSettings)
    for k,v in pairs(db.settings) do if k~="back" then secondSettings[k]=v end end
    guide.Refresh()
    second.Refresh()
    ns.Redraw()
end
function ns.Set(key,value) db.settings[key]=value; ns.Apply() end
-- LTT keeps notes until the addon clears them. The lab shows them with its own trip and the arrival sign.
function ns.ShowNotes()
    local state=guide.Status().state
    guide.SetNotes(state~="off" and ns.Notes(db.notes) or nil)
    ns.Redraw()
    if state~="arrived" or ns.ending then return end
    -- Nothing tells when the arrival sign goes away. Look again until then.
    ns.ending=true
    C_Timer.After(.25,function() ns.ending=nil; ns.ShowNotes() end)
end
-- End every trip of the lab, its arrival sign and its notes.
local function halt()
    guide.Stop()
    second.Stop()
    ns.ShowNotes()
end

-- The waypoint of the game: a table, nil when there is none, or nil and true when the game does not tell.
local function pin()
    if not ns.slot then return end
    local ok,found,map,x,y,tracked=pcall(function()
        local p=C_Map.GetUserWaypoint()
        if issecretvalue and issecretvalue(p) then error("hidden") end
        if not p then return false end
        local on=has(C_SuperTrack,"IsSuperTrackingUserWaypoint") and C_SuperTrack.IsSuperTrackingUserWaypoint()
        if issecretvalue and issecretvalue(on) then on=nil end
        return true,ns.Number(p.uiMapID),ns.Number(p.position.x),ns.Number(p.position.y),on
    end)
    if ok and not found then return end
    if not (ok and map and x and y) then return nil,true end
    return {map=map,x=x,y=y,tracked=tracked}
end
-- As exact as the library itself. The game only rounds what it keeps.
local function samePin(a,b) return a and b and a.map==b.map and math.abs(a.x-b.x)<.00001 and math.abs(a.y-b.y)<.00001 end
-- What the player had before the lab guides. A trip that follows another one keeps what was there before both.
local function remember()
    if not ns.Guiding() then ns.before,ns.unread=pin() end
end
local function rest(trip)
    local points={}
    for i=trip.at,#trip.points do points[#points+1]=trip.points[i] end
    return points
end
-- char.trip is saved, so a reload can go on with the same stop.
-- polite: the player pressed nothing, so the trip of another addon goes on.
local function start(points,polite)
    remember()
    char.trip={points=points,at=1}
    ns.paused,ns.pinned,ns.problem,ns.returning=nil,nil,nil,nil
    local ok,why=guide.Start(points,{takeOver=not polite})
    if not ok then
        char.trip=nil
        if polite and why=="busy" then ns.paused=points
        else ns.problem="LTT did not accept this route ("..tostring(why)..")." end
    end
    ns.ShowNotes()
    return ok
end
function ns.Load(i)
    if ns.panel then ns.panel.Commit() end
    if i~=db.current then ns.swapped=nil end
    db.current=i
    local s=scenario()
    local points,why=ns.Build(s,ns.swapped)
    if not points then
        halt()
        char.trip,ns.paused=nil,nil
        ns.problem=why
        say("Scenario not started",why,"warning")
        return
    end
    if not start(points) then
        halt()
        return
    end
    if s.id=="dungeon" and ns.Where() then say("Enter any dungeon","The arrow and the lines must go away inside.")
    elseif s.far=="continent" then say("Another continent","No direction shown. Your own pin stays.")
    else ns.Redraw() end
end
function ns.Swap()
    ns.swapped=not ns.swapped
    ns.Load(db.current)
    if not ns.problem then say("Route replaced","Old route cleared. The new stops are active.") end
end
function ns.Step(by)
    local i=db.current+by
    if by>0 and ns.runAll and i>#ns.scenarios then
        ns.runAll,ns.returning=nil,nil
        halt()
        char.trip,ns.paused=nil,nil
        return say("Run all complete","All 15 scenarios checked. Press Copy results to export.","success")
    end
    ns.Load((i-1)%#ns.scenarios+1)
end
function ns.RunAll()
    ns.runAll=true
    ns.Load(1)
    if not ns.problem then say("Run all started","Use Previous and Next to test all 15 scenarios.") end
end
function ns.Guiding() return guide.Active() or second.Active() end
-- End the test, but remember the rest of the route, or that the player was on the way back.
local function pause()
    if ns.Guiding() then
        local trip=guide.Active() and char.trip or ns.handed
        ns.paused=guide.Active() and ns.returning and "back" or trip and rest(trip) or nil
    end
    halt()
end
-- The panel closes for good, and not only behind a large map. The recorded path goes on, but nothing shows it.
function ns.Shut()
    pause()
    ns.closed=true
    ns.Apply()
end
function ns.Opened()
    ns.closed=nil
    ns.Apply()
end
function ns.StopOrResume()
    if ns.Guiding() then
        pause()
        say("Guidance stopped","Arrow, route lines and notes cleared.","warning")
    elseif ns.paused=="back" then
        ns.paused=nil
        ns.GoBack()
    elseif ns.paused then
        if start(ns.paused) then say("Guidance resumed","Returned to the same stop.","success") end
    else ns.Load(db.current) end
end
function ns.Judge(verdict)
    local r=ns.Result(scenario().id)
    r.verdict=r.verdict~=verdict and verdict or nil
    ns.Redraw()
end
function ns.ClearResults()
    wipe(db.results)
    say("Results cleared","All verdicts and notes are gone.")
end

-- Who may guide, and whose pin counts.
function ns.Ask()
    local points=ns.Build(ns.scenarios[1])
    if not points then return say("No position","Go outdoors to test this.","warning") end
    remember()
    local ok,why,who=second.Start(points)
    if ok then say("Second addon guides","Nobody else did, so it could start at once.")
    elseif why=="busy" then say("Second addon asked",who.title.." keeps control until you press Take over.","warning")
    else say("Second addon failed",tostring(why),"warning") end
end
function ns.TakeOver()
    if second.Active() then
        local trip=ns.handed
        ns.handed=nil
        if trip then start(rest(trip)) else ns.Load(db.current) end
        return say("Control returned","LTT Guide Lab guides again.","success")
    end
    local points=ns.Build(ns.scenarios[1])
    if not points then return say("No position","Go outdoors to test this.","warning") end
    points[1].title="Second addon camp"
    remember()
    ns.handed=guide.Active() and char.trip or nil
    if second.Start(points,{takeOver=true}) then say("Guidance handed off","The second addon now guides. Press Take back to return.") end
end
function ns.PlayerPin()
    local points=ns.Build({points={{40,-120}}})
    local p=points and points[1]
    if not p or not C_Map.CanSetUserWaypointOnMap(p.map) then return say("No pin here","The game allows no pin on this map.","warning") end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(p.map,p.x,p.y))
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    ns.mine=pin()
    if not ns.pinned then say("Your pin is set","Start a scenario. Then press Restore the player's pin.") end
end
function ns.RestorePin()
    local want,unread=ns.before,ns.unread
    if not ns.Guiding() then return say("Nothing to restore","Set your own pin and start a scenario first.","warning") end
    halt()
    local now,unknown=pin()
    if unread or unknown then say("The game hides the pin","The lab cannot tell if your pin came back. Please look at the map.","warning")
    elseif not want then say("No pin to restore",now and "A pin is still on the map." or "You had no pin, and none is left.",now and "warning" or "success")
    elseif samePin(now,want) and want.tracked and now.tracked==false then
        say("Your pin is back","The game does not track it as before. Please note it.","warning")
    elseif samePin(now,want) then say("Your pin is back","LTT gave the waypoint back.","success")
    else say("Your pin is not back","This is a fault. Please note it.","warning") end
end
function ns.Reload()
    if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end
end

-- "Take me back". The library forgets the path as soon as recording stops.
-- Clear turns it off for a moment. That still counts as recording.
function ns.Recording() return db.settings.back==true or ns.clearing~=nil end
function ns.Record()
    local on=not ns.Recording()
    ns.clearing=nil
    ns.Set("back",on or nil)
    if on then say("Recording trail","Walk to drop points, then press Go back.")
    else say("Recording stopped","LTT forgot the path.") end
end
function ns.GoBack()
    local ok,why=guide.StartBack({takeOver=true})
    if not ok then return say("No way back yet",why=="empty" and "Walk a little farther first." or "Start recording first.","warning") end
    char.trip,ns.paused,ns.problem,ns.pinned=nil,nil,nil,nil
    ns.returning=true
    ns.ShowNotes()
    say("Take me back","Leading you back along your recorded trail.")
end
function ns.ClearTrail()
    if not ns.Recording() then return end
    local this={}
    ns.clearing=this
    ns.Set("back",nil)
    C_Timer.After(.3,function()
        if ns.clearing~=this then return end -- the player chose again
        ns.clearing=nil
        ns.Set("back",true)
    end)
    say("Trail cleared","Recording starts again from here.")
end

-- What the guide does now, in words.
local shows={tomtom="TomTom",waypointui="WaypointUI",ltt="LTT arrow"}
function ns.Live()
    local other=second.Active()
    local s=(other and second or guide).Status()
    local here=ns.Where()
    local live={trail=guide.Status().trail,moving=guide.Status().moving,arrow=s.arrow,state=s.state,position=here~=nil}
    live.who=other and "Second addon" or guide.Active() and "LTT Guide Lab" or s.state=="arrived" and "None (arrived)" or "None (stopped)"
    live.stop=s.state=="arrived" and "Arrived" or s.title or "None"
    live.distance=s.distance and ("%d yd"):format(s.distance+.5) or "—"
    if s.state=="off" or s.state=="arrived" then live.provider=live.who
    elseif s.state=="hidden" then live.provider="Hidden (no position)"
    elseif s.state=="away" then live.provider="None (other continent)"
    elseif s.provider=="native" then live.provider=s.arrow and "Game waypoint + LTT arrow" or "Game waypoint"
    else live.provider=shows[s.provider] or s.provider end
    local off=db.settings.arrow==false
    live.why=s.arrow and "Shown" or ns.pinned and "Hidden — you set your own pin" or s.state=="off" and "Hidden — guidance stopped"
        or s.state=="hidden" and "Hidden — no player position here" or off and "Hidden — Arrow is off in Drawing"
        or s.provider=="native" and "Hidden — game marker is showing"
        or (s.provider=="tomtom" or s.provider=="waypointui") and "Hidden — "..shows[s.provider].." shows the way" or "Hidden"
    live.heading="—"
    local point=not other and not ns.returning and s.state=="active" and char.trip and char.trip.points[char.trip.at]
    local to=point and here and ns.World(point)
    if to and to.inst==here.inst then
        local turn=math.deg(here.facing-math.atan2(to.w-here.w,to.n-here.n))
        turn=math.floor((turn+180)%360-180+.5)
        local far=math.abs(turn)
        live.heading=("%d° %s"):format(far,far<=5 and "ahead" or far>=135 and "behind" or (far<=35 and "ahead-" or "")..(turn>0 and "right" or "left"))
    end
    live.short=s.state=="arrived" and "Arrived" or s.state=="hidden" and "No position" or s.state=="away" and "Other continent"
        or s.state=="off" and "Stopped" or live.distance.." · "..live.heading
    return live
end
local version,build,_,interface=GetBuildInfo()
ns.client=interface>=16000 and "WoW Forever" or "Classic Era"
ns.build=version.." ("..build..")"
ns.verdicts={good="Good",work="Needs work"}
function ns.Counts()
    local good,work=0,0
    for _,s in ipairs(ns.scenarios) do
        local v=db.results[s.id] and db.results[s.id].verdict
        good,work=good+(v=="good" and 1 or 0),work+(v=="work" and 1 or 0)
    end
    return good,work
end

-- Results go to other people. Take out what tells who and where the player is.
local function private()
    local map=C_Map.GetBestMapForUnit("player")
    local info=map and C_Map.GetMapInfo(map)
    return {UnitName("player") or "",GetRealmName() or "",GetNormalizedRealmName and GetNormalizedRealmName() or "",
        GetRealZoneText() or "",GetZoneText() or "",GetSubZoneText() or "",GetMinimapZoneText() or "",
        info and info.name or "",GetGuildInfo("player") or ""}
end
local function clean(text)
    text=strtrim((text:gsub("[%c|]"," "))):sub(1,200)
    for _,name in ipairs(private()) do
        if not (issecretvalue and issecretvalue(name)) and type(name)=="string" and name~="" then
            local from=1
            while true do
                local a,b=text:lower():find(name:lower(),from,true)
                if not a then break end
                if text:sub(a-1,a-1):find("%w") and a>1 or text:sub(b+1,b+1):find("%w") then from=b+1
                else text=text:sub(1,a-1).."[removed]"..text:sub(b+1); from=a+9 end
            end
        end
    end
    return text
end
function ns.SetNote(text)
    text=clean(text or "")
    ns.Result(scenario().id).note=text~="" and text or nil
    ns.Redraw()
end
local function onOff(v) return v and "On" or "Off" end
function ns.Report()
    local set,live=db.settings,ns.Live()
    local function verdict(s)
        local r=db.results[s.id] or {}
        return ns.verdicts[r.verdict] or "Unrated",r.note and " — "..clean(r.note) or ""
    end
    local s=scenario()
    local now,note=verdict(s)
    local good,work=ns.Counts()
    local kinds={area="Quest area",numbers="Numbered stops",icons="Flight icons",labels="Labels",danger="Danger circle",detour="Detour lines"}
    local names={}
    for i,key in ipairs(noteKinds) do names[i]=kinds[key].."="..onOff(db.notes[key]) end
    local out={"LTT Guide Lab Results","Client: "..ns.client,"Build: "..ns.build,"LibThatThat: minor "..select(2,LibStub("LibThatThat-1.0")),
        ("Active scenario: %d/%d %s"):format(db.current,#ns.scenarios,s.name),"Active verdict: "..now..note,"",
        "Settings in use:",
        "- Who shows the way: "..(set.provider or "auto").." -> "..live.provider,
        "- When the game marker shows: "..(not ns.slot and "Unavailable (Classic Era)" or set.marker=="both" and "Show both" or "Hide the LTT arrow"),
        ("- Drawing: Arrow=%s, World lines=%s, Minimap lines=%s, Spark=%s, Map notes=%s"):format(onOff(set.arrow~=false),
            onOff(set.world~=false),onOff(set.minimap~=false),onOff(set.spark~=false),onOff(set.notes~=false)),
        "- Map note kinds: "..table.concat(names,", "),
        ("- Arrow look: Size=%d%%, Opacity=%d%%, Position=%s"):format((set.scale or 1)*100+.5,(set.opacity or 1)*100+.5,set.position and "Moved" or "Default"),
        ("- Map look: World map=%d%%, Minimap=%d%%, Addon starting size=%d%%"):format(ns.MapSize("worldScale"),ns.MapSize("minimapScale"),db.start*100+.5),
        ("- Take me back: Recording=%s, Points=%d"):format(onOff(ns.Recording()),live.trail),"",
        "Live status:","- Who guides: "..live.who,"- Next stop: "..live.stop,"- Distance: "..live.distance,
        "- Heading difference: "..live.heading,"- Position: "..(live.position and "Available" or "Unavailable"),
        "- Why arrow is hidden: "..live.why,"",
        ("Scenario verdicts (%d/%d reviewed):"):format(good+work,#ns.scenarios)}
    for i,v in ipairs(ns.scenarios) do
        local tag,text=verdict(v)
        out[#out+1]=("- [%s] %d. %s%s"):format(tag,i,v.name,text)
    end
    return table.concat(out,"\n")
end

local function changed(what,detail)
    if what=="point" and char.trip then char.trip.at=detail
    elseif what=="arrived" then
        char.trip,ns.returning=nil,nil
        say("Arrived",ns.slot and "Your own pin is back, if you had one." or "You reached the goal.","success")
    elseif what=="stopped" then
        if detail~="replaced" then ns.returning=nil end
        if detail=="player" then
            ns.paused=char.trip and rest(char.trip)
            ns.pinned=true
            say("Your pin wins","LTT gave up the waypoint and ended the trip.","warning")
        end
        char.trip=nil
    end
    ns.ShowNotes()
end
-- A guide keeps the starting size that its addon gave. So another size needs new guides.
local function make()
    -- While the panel is closed, only the recorded path could still draw. Then the lines are off without a saved choice.
    local unseen=setmetatable({world=false},{__index=db.settings,__newindex=db.settings})
    guide=assert(lib.NewGuide({id=folder,title="LTT Guide Lab",settings=function() return ns.closed and unseen or db.settings end,
        character=char.pin,changed=changed,mapScale=db.start}))
    second=assert(lib.NewGuide({id=folder.."Second",title="Second addon",settings=secondSettings,character=char.pin2,mapScale=db.start,
        changed=function(what)
            if what~="started" and what~="point" then ns.handed=nil end -- nothing left to take back
            ns.Redraw()
        end}))
    ns.guide,ns.second=guide,second
    ns.Apply()
end
function ns.MapSize(key) return math.floor((db.settings[key] or db.start)*100+.5) end
function ns.SetStart(size)
    if size==db.start then return end
    local going=guide.Active() and char.trip~=nil
    pause()
    guide.Lock(true)
    guide.Release()
    second.Release()
    if ns.paused=="back" then ns.paused=nil end -- the path went away with the old guide
    db.start=size
    make()
    if going and ns.paused then start(ns.paused) end
    say("Addon starting size",("New guides start at %d%%. Your own sizes still win."):format(size*100+.5))
end
local function login(reloading)
    LTTGuideLabDB=LTTGuideLabDB or {}
    LTTGuideLabCharDB=LTTGuideLabCharDB or {}
    db,char=LTTGuideLabDB,LTTGuideLabCharDB
    ns.db=db
    for _,key in ipairs({"results","settings","panel"}) do db[key]=db[key] or {} end
    db.notes=db.notes or {area=true,numbers=true,icons=true,labels=true}
    db.current=ns.scenarios[db.current] and db.current or 1
    char.pin,char.pin2=char.pin or {},char.pin2 or {}
    notices=assert(lib.RegisterNotices(folder,{title="LTT Guide Lab",saved=db}))
    db.start=(db.start==.75 or db.start==1.5) and db.start or 1
    ns.closed=not db.panel.open or nil
    make()
    local trip=char.trip
    char.trip=nil
    if reloading and trip then
        -- The game needs a moment to load its own waypoint.
        C_Timer.After(1,function()
            if ns.Guiding() then return end
            ns.last=ns.Where()
            if ns.closed then ns.paused=rest(trip) return end -- the player closed the lab in the meantime
            if start(rest(trip),true) then say("Reload complete","The trip goes on with the same stop.","success")
            elseif ns.paused then say("Another addon guides","Another addon started a trip first. Press Resume to go on with yours.") end
        end)
    end
    if db.panel.open then ns.Open() end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent",function(self,_,_,reloading)
    self:UnregisterAllEvents()
    login(reloading)
end)
SLASH_LTTGUIDELAB1="/guidelab"
SlashCmdList.LTTGUIDELAB=function(words) if ns.Changes(words) then return end
    if not db then return end
    if ns.panel and ns.panel.frame:IsShown() then ns.panel.Close() else ns.Open() end
end
