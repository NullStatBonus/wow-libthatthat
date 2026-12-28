-- Compare the commands, replies, reports and questions of an addon with docs/COMMANDS-STANDARD.md.
local _,ns=...
local COMMON={{"settings <page>","Open a settings page."},{"status","Show the current settings."},{"get <key>","Read a setting."},
    {"set <key> <value>","Change a setting."},{"demo",false},{"debug on","Start recording. Use /x debug off to stop."},
    {"log","Open the debug report."},{"log clear","Ask to clear the recording."},{"help","List every command."}}
local PLACE={}
for i,c in ipairs(COMMON) do PLACE[c[1]]=i end

local function plain(t) return (tostring(t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|n"," ")) end

-- ns.commands(ctx,addon,bad) runs the common commands. bad(where,why) gets each difference.
function ns.commands(ctx,addon,bad)
    local x=addon.settings:match("^%S+")
    local short=addon.command or x
    local function say(t) return (t:gsub("/x",function() return short end)) end
    local chat
    local add,show=DEFAULT_CHAT_FRAME.AddMessage,print
    DEFAULT_CHAT_FRAME.AddMessage=function(self,t,...) if chat then chat[#chat+1]=plain(t) end return add(self,t,...) end
    local function run(command)
        chat={}
        ctx.slash(short.." "..command)
        ctx.advance(1)
        local lines=chat
        chat=nil
        local head="["..addon.title.."]"
        for i,t in ipairs(lines) do
            if t:sub(1,#head)~=head then bad("Chat","a line of "..short.." "..command.." does not start with "..head..": "..t:sub(1,60)) end
            lines[i]=t:gsub("^%[.-%]:?%s*","")
        end
        return lines
    end
    local function reply(command,want)
        local lines=run(command)
        if #lines~=1 or lines[1]~=say(want) then bad(short.." "..command,"says \""..tostring(lines[1]):sub(1,90).."\""..(#lines>1 and " and "..(#lines-1).." more lines" or "").." and not \""..say(want).."\"") end
    end

    -- The CLI tab.
    ctx.slash(addon.settings)
    ctx.advance(1)
    local entries,window
    for _,w in ipairs(LTTRecord.windows) do if w.host.title==addon.title and w.view.frame:IsVisible() then
        window=w.view
        w.view.Select("about");ctx.advance(.3)
        w.view.tabs.buttons[2]:Click();ctx.advance(.3)
        entries={}
        for _,l in ipairs(LTTRecord.commands) do
            local f=l.view.frame
            while f and f~=w.view.frame do f=f:GetParent() end
            if f and l.view.frame:IsVisible() then for _,e in ipairs(l.entries) do entries[#entries+1]={plain(e[1]),plain(e[2])} end end
        end
    end end
    if not entries or #entries==0 then DEFAULT_CHAT_FRAME.AddMessage=add return bad("CLI","shows no commands") end
    window.Close()
    local has,last={},0
    for _,e in ipairs(entries) do
        local rest=e[1]:sub(#short+2)
        local at=PLACE[rest]
        if e[1]:sub(1,1)~="/" then bad("CLI","\""..e[1].."\" is not a command") end
        if at then
            has[rest]=true
            if COMMON[at][2] and e[2]~=say(COMMON[at][2]) then bad("CLI",e[1].." says \""..e[2].."\" and not \""..say(COMMON[at][2]).."\"") end
            if at<last then bad("CLI",e[1].." is not in the order of the standard") end
            last=at
        elseif last>0 and not rest:find("^help ") then bad("CLI",e[1].." comes after the common commands") end
    end
    local need={"settings <page>","help"}
    if not addon.noReport then for _,c in ipairs({"debug on","log","log clear"}) do need[#need+1]=c end end
    for _,c in ipairs(need) do if not has[c] then bad("CLI","has no "..short.." "..c) end end

    -- Help is the same list.
    local help=run("help")
    for _,e in ipairs(entries) do
        local there
        for _,t in ipairs(help) do if t:sub(1,#e[1])==e[1] and t:sub(-#e[2])==e[2] and #t<=#e[1]+#e[2]+4 then there=true end end
        if not there then bad(short.." help","has no line \""..e[1].."  "..e[2].."\"") end
    end
    if #help>#entries then bad(short.." help","has "..(#help-#entries).." lines that the CLI tab does not have") end
    reply("nosuchcommand","Unknown command. Type /x help.")
    if has["get <key>"] then reply("get nosuchsetting","Unknown setting. Type /x help.") end
    if has["set <key> <value>"] then reply("set nosuchsetting 1","Unknown setting. Type /x help.") end
    if has.status and #run("status")==0 then bad(short.." status","says nothing") end

    if not addon.noReport then
        reply("debug on","Debug recording is on. Type /x log to see the report.")
        local n=#LTTRecord.copies
        run("log")
        if addon.logWindow then
            for _,f in ipairs({UIParent:GetChildren()}) do if f:IsVisible() then ns.press(f,addon.logWindow) end end
            ctx.advance(1)
        end
        local copy=LTTRecord.copies[n+1]
        if not copy or not copy.ok then bad(short.." log",copy and "cannot open the report: "..tostring(copy.why) or "opens no report window")
        else
            if copy.args[2]~=addon.title.." debug report" then bad("Report","has the title \""..tostring(copy.args[2]).."\"") end
            if copy.args[4]~="Press Ctrl+A to select everything, then Ctrl+C to copy." then bad("Report","has the line \""..tostring(copy.args[4]).."\"") end
            copy.view.Close()
        end
        n=#LTTRecord.questions
        run("log clear")
        local ask=LTTRecord.questions[n+1]
        if not ask or not ask.ok then bad(short.." log clear",ask and "cannot ask: "..tostring(ask.why) or "asks nothing")
        else
            local o=ask.args[1]
            if o.title~="Clear the recording?" then bad("Clear question","has the title \""..tostring(o.title).."\"") end
            if o.confirmTitle~="Clear recording" then bad("Clear question","has the button \""..tostring(o.confirmTitle).."\"") end
            if o.cancelTitle and o.cancelTitle~="Cancel" then bad("Clear question","has the button \""..tostring(o.cancelTitle).."\"") end
            if ns.sentences(plain(o.summary))>2 then bad("Clear question","has a summary of "..ns.sentences(plain(o.summary)).." sentences") end
            chat={}
            local pressed=ns.press(ask.view.frame,"Clear recording")
            ctx.advance(1)
            local said
            for _,t in ipairs(chat) do if t:find("Recording cleared.",1,true) then said=true end end
            chat=nil
            if pressed and not said then bad("Clear question","does not say \"Recording cleared.\"") end
            if ask.view.Close then ask.view.Close() end
        end
        reply("debug off","Debug recording is off.")
    end
    DEFAULT_CHAT_FRAME.AddMessage=add
    -- Everything that the addon opened so far takes its theme.
    for _,m in ipairs(LTTRecord.made) do
        local mine
        for line in tostring(m.stack):gmatch("[^\n]+") do
            if line:find("/"..addon.name.."/",1,true) and not line:find("/Libs/",1,true) then mine=true end
        end
        if mine and not m.style then bad("Theme",m.name:gsub("^New","").." "..tostring(m.title or "").." does not take the theme") end
    end
end

function ns.press(top,title)
    local done
    local function deep(f)
        for _,c in ipairs({f:GetChildren()}) do if not done and c:IsVisible() then
            if c:GetObjectType()=="Button" then for _,r in ipairs({c:GetRegions()}) do
                if not done and r:GetObjectType()=="FontString" and r:GetText()==title then done=true;c:Click() return end
            end end
            deep(c)
        end end
    end
    deep(top)
    return done
end
