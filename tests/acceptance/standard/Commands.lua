-- Compare the commands, replies, reports and questions of an addon with docs/COMMANDS-STANDARD.md.
local _,ns=...
local COMMON={{"settings <page>","Open a settings page."},{"status","Show the current state."},{"get <key>","Read one setting, or list them all."},
    {"set <key> <value>","Change a setting."},{"demo",false},{"preview <name>","Show one sample."},{"debug <on/off>","Start or stop recording."},
    {"log","Open the debug report."},{"log clear","Ask to clear the recording."},{"testsettings <on/off>","Use default settings for a test."},
    {"help","List the commands."}}
local PLACE={}
for i,c in ipairs(COMMON) do PLACE[c[1]]=i end
local VAGUE={ok=true,okay=true,yes=true,no=true,accept=true,confirm=true,continue=true}

local function plain(t)
    t=tostring(t or ""):gsub("||","\1"):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|n"," "):gsub("|H.-|h(.-)|h","%1"):gsub("\1","|")
    return (t:gsub("^%s+",""):gsub("%s+$",""))
end
local function mine(stack,addon)
    for line in tostring(stack):gmatch("[^\n]+") do
        if line:find("/"..addon.name.."/",1,true) and not line:find("/Libs/",1,true) then return true end
    end
end

-- ns.commands(ctx,addon,bad) runs the common commands. bad(where,why) gets each difference.
function ns.commands(ctx,addon,bad)
    addon=ns.forClient(addon)
    local record=LTTRecord
    local short=addon.command or addon.settings:match("^%S+")
    local function say(t) return (t:gsub("/x",function() return short end)) end
    local head="["..addon.title.."] "
    -- Run something and return the lines that this addon wrote.
    local function lines(what,run)
        local from,list=#record.chat,{}
        run()
        ctx.advance(1)
        for i=from+1,#record.chat do local c=record.chat[i] if mine(c.stack,addon) then
            local t=plain(c.text)
            if t:sub(1,#head)~=head then bad("Chat","a line of "..what.." does not start with "..head..": "..t:sub(1,60)) end
            list[#list+1]=t:gsub("^%[.-%]:?%s*","")
        end end
        return list
    end
    local function run(command) return lines(short.." "..command,function() ctx.slash(short.." "..command) end) end
    local function reply(command,want,open)
        local got=run(command)
        want=say(want)
        -- A shared notice look changes the notices of other addons too.
        if command:find("^set ") and got[2]=="All compatible addons use this value for their notices." then table.remove(got,2) end
        if #got~=1 or (open and got[1]:sub(1,#want) or got[1])~=want then
            bad(short.." "..command,"says \""..tostring(got[1]):sub(1,90).."\""..(#got>1 and " and "..(#got-1).." more lines" or "").." and not \""..want.."\"")
        end
    end
    local function newest(list,from)
        for i=#list,from+1,-1 do if mine(list[i].stack,addon) then return list[i] end end
    end

    ctx.slash(addon.settings)
    ctx.advance(1)
    local window
    for _,w in ipairs(record.windows) do if w.host.title==addon.title and w.view.frame:IsVisible() then window=w.view end end
    if not window then return bad("Settings","does not open") end

    -- The CLI tab.
    window.Select("about");ctx.advance(.3)
    local button=window.tabs and window.tabs.buttons and window.tabs.buttons[2]
    if button then button:Click();ctx.advance(.3) end
    local entries={}
    for _,l in ipairs(record.commands) do
        local f=l.view.frame
        while f and f~=window.frame do f=f:GetParent() end
        if f and l.view.frame:IsVisible() then for _,e in ipairs(l.entries) do entries[#entries+1]={plain(e[1]),plain(e[2])} end end
    end
    if #entries==0 then return bad("CLI","has no list of commands") end
    local has,last,common,topics,listed={},0,0,{},{}
    for i,e in ipairs(entries) do
        local command,text=e[1],e[2]
        listed[i]=command
        local rest=command:sub(1,#short+1)==short.." " and command:sub(#short+2) or command==short and ""
        if not rest then bad("CLI","\""..command.."\" does not start with "..short) rest="?" end
        if has[rest] then bad("CLI","has "..command.." twice") end
        has[rest]=true
        if select(2,text:gsub("[^\128-\191]",""))>60 or ns.sentences(text)>1 or not text:find("%.$") then bad("CLI",command.." needs one sentence of at most 60 characters: "..text:sub(1,70)) end
        local at,topic=PLACE[rest],rest:match("^help (%S+)$")
        if (rest=="")~=(i==1) then bad("CLI",i==1 and "does not start with "..short or command.." is not the first command") end
        if topic then topics[#topics+1]=topic
        else
            common=common+1
            if #topics>0 then bad("CLI",command.." comes after the topic help") end
            if at then
                if COMMON[at][2] and text~=COMMON[at][2] then bad("CLI",command.." says \""..text.."\" and not \""..COMMON[at][2].."\"") end
                if at<last then bad("CLI",command.." is not in the order of the standard") end
                last=at
            elseif last>0 then bad("CLI",command.." comes after the common commands") end
        end
    end
    if common>14 then bad("CLI","has "..common.." commands. More than 14 belong in topic help") end
    if (#topics>0)~=(addon.topicHelp==true) then bad("CLI",#topics>0 and "has topic help, but addons.json does not say so" or "has no topic help, but addons.json says so") end
    local want=table.concat(addon.commands or {},", ")
    if table.concat(listed,", ")~=want then bad("CLI","lists the commands "..table.concat(listed,", ").." but addons.json lists "..want) end
    local need={"settings <page>","help"}
    if has["get <key>"] or has["set <key> <value>"] then need[#need+1]="get <key>";need[#need+1]="set <key> <value>" end
    if not addon.noReport then for _,c in ipairs({"debug <on/off>","log","log clear"}) do need[#need+1]=c end end
    for _,c in ipairs(need) do if not has[c] then bad("CLI","does not have "..short.." "..c) end end

    -- Settings.
    window.Close()
    run("settings")
    if not window.frame:IsVisible() or window.id~="home" then bad(short.." settings","does not open Home") end
    run("settings about")
    if window.id~="about" then bad(short.." settings about","does not open that page") end
    reply("settings nosuchpage","Unknown page. Pages: ",true)
    window.Close()

    -- Help is the same list.
    local help=run("help")
    for i=1,math.max(#help,#entries) do
        local e=entries[i]
        local line=e and e[1].."  "..e[2]
        if help[i]~=line then bad(short.." help","has the line \""..tostring(help[i]):sub(1,80).."\" and not \""..tostring(line).."\"") break end
    end
    reply("nosuchcommand","Unknown command. Type /x help.")
    for _,topic in ipairs(topics) do
        local got=run("help "..topic)
        if #got==0 or got[1]:find("^Unknown") then bad(short.." help "..topic,"does not help") end
    end

    -- Read every setting, then set the first one to the value that it has.
    if has["get <key>"] then
        local all=run("get")
        local key,value
        for _,t in ipairs(all) do
            local k,v=t:match("^(%S+) = (.+)$")
            if not k then bad(short.." get","has a line that is not key = value: "..t:sub(1,60)) break end
            key,value=key or k,value or v
        end
        if not key then bad(short.." get","does not list the settings")
        else
            reply("get "..key,key.." = "..value)
            reply("set "..key.." "..value,key.." = "..value)
        end
        reply("get nosuchsetting","Unknown setting. Type /x get.")
        reply("set nosuchsetting 1","Unknown setting. Type /x get.")
    end
    if has.status and (#run("status")==0 or tostring(run("status")[1]):find("^Unknown")) then bad(short.." status","says nothing") end

    if not addon.noReport then
        reply("debug on","Debug recording is on. Type /x log to see the report.")
        run("status")
        -- The report, from chat and from the Debug page.
        local function report(where,open)
            local from=#record.copies
            open()
            ctx.advance(1)
            if addon.logWindow then
                for _,m in ipairs(record.made) do if mine(m.stack,addon) and m.view.frame and m.view.frame:IsVisible() then ns.press(m.view.frame,addon.logWindow) end end
                ctx.advance(1)
            end
            local copy=newest(record.copies,from)
            if not copy or not copy.ok or not copy.view.IsOpen() then return bad(where,copy and "cannot open the report: "..tostring(copy.why) or "opens no report window") end
            if copy.args[2]~=addon.title.." debug report" then bad(where,"has the report title \""..tostring(copy.args[2]).."\"") end
            if copy.args[4]~="Press Ctrl+A to select everything, then Ctrl+C to copy." then bad(where,"has the report line \""..tostring(copy.args[4]).."\"") end
            if plain(copy.args[3])=="" then bad(where,"has an empty report") end
            copy.view.Close()
        end
        -- The question. Cancel keeps the recording, the other button clears it.
        local function clear(where,open)
            local from=#record.questions
            open()
            ctx.advance(1)
            local ask=newest(record.questions,from)
            if not ask or not ask.ok then return bad(where,ask and "cannot ask: "..tostring(ask.why) or "asks no question") end
            local o=ask.args[1]
            if o.title~="Clear the recording?" then bad(where,"asks \""..tostring(o.title).."\"") end
            if o.confirmTitle~="Clear recording" then bad(where,"has the clear button \""..tostring(o.confirmTitle).."\"") end
            if plain(o.summary)=="" then bad(where,"does not say what goes away")
            elseif ns.sentences(plain(o.summary))>2 then bad(where,"explains it in "..ns.sentences(plain(o.summary)).." sentences") end
            return ask
        end
        local function cleared(got) local n=0 for _,t in ipairs(got) do if t=="Recording cleared." then n=n+1 end end return n,#got end
        report(short.." log",function() ctx.slash(short.." log") end)
        local ask=clear(short.." log clear",function() ctx.slash(short.." log clear") end)
        if ask then
            local got=lines("Cancel",function() if not ns.press(ask.view.frame,"Cancel") then bad(short.." log clear","has no Cancel button") end end)
            if #got>0 then bad(short.." log clear","answers after Cancel: "..got[1]:sub(1,60)) end
            if ask.view.frame:IsVisible() then ask.view.Close() end
            ask=clear(short.." log clear",function() ctx.slash(short.." log clear") end)
            if ask then
                got=lines("Clear recording",function() if not ns.press(ask.view.frame,"Clear recording") then bad(short.." log clear","cannot press Clear recording") end end)
                local n,all=cleared(got)
                if n~=1 or all~=1 then bad(short.." log clear","does not answer only \"Recording cleared.\"") end
                if ask.view.frame:IsVisible() then ask.view.Close() end
            end
        end
        local function debugPage()
            ctx.slash(short.." settings advanced");ctx.advance(.5)
            local tabs=window.tabs and window.tabs.buttons
            if window.id=="advanced" and tabs and #tabs>0 and tabs[#tabs]:IsVisible() then tabs[#tabs]:Click();ctx.advance(.3) end
        end
        debugPage()
        report("Debug page",function() if not ns.press(window.frame,"Show debug report") then bad("Debug page","cannot press Show debug report") end end)
        debugPage()
        ask=clear("Debug page",function() if not ns.press(window.frame,"Clear recording") then bad("Debug page","cannot press Clear recording") end end)
        if ask then ask.view.Close() end
        window.Close()
        reply("debug off","Debug recording is off.")
    end

    -- Last, because a tour can write in chat for a while.
    if has.demo and tostring(run("demo")[1]):find("^Unknown") then bad(short.." demo","is an unknown command") end

    -- Every question names its action.
    for _,q in ipairs(record.questions) do if mine(q.stack,addon) then
        local o=q.args[1]
        if VAGUE[plain(o.confirmTitle):lower()] then bad("Question \""..plain(o.title).."\"","has the vague button \""..plain(o.confirmTitle).."\"") end
        if o.cancelTitle and plain(o.cancelTitle)~="Cancel" then bad("Question \""..plain(o.title).."\"","has \""..plain(o.cancelTitle).."\" and not Cancel") end
    end end
    -- Everything that the addon made so far follows its theme.
    local lib=LibStub("LibThatThat-1.0")
    local roots
    for _,t in ipairs(record.themes) do if t.options.id==addon.name then
        local theme=lib.styleThemes[t.view.Style()]
        roots=roots or {}
        if theme then roots[theme.roots]=true end
    end end
    -- A copy window has no frame of its own. Its window is in the list when it opens.
    for _,m in ipairs(record.made) do if mine(m.stack,addon) and (m.view.frame or m.rgb) then
        local f=m.view.frame
        while f and not lib.styles[f] do f=lib.styleOwners[f] or f:GetParent() end
        local theme=f and lib.styleThemes[lib.styles[f]]
        local name=m.name:gsub("^New","")..(type(m.title)=="string" and " "..plain(m.title) or "")
        if m.rgb then bad("Theme",name.." has a color of its own")
        elseif not theme or not roots or not roots[theme.roots] then bad("Theme",name.." does not follow the theme") end
    end end
end

function ns.press(top,title)
    local done
    local function deep(f)
        for _,c in ipairs({f:GetChildren()}) do if not done and c:IsVisible() then
            if c:GetObjectType()=="Button" then for _,r in ipairs({c:GetRegions()}) do
                if not done and r:GetObjectType()=="FontString" and plain(r:GetText())==title and c:IsEnabled() then done=true;c:Click() return end
            end end
            deep(c)
        end end
    end
    deep(top)
    return done
end
