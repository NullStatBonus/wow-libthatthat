-- Synthetic host for UX-6. No registered consumer commands or saved variables.
local _,ns=...
local ux=ns.UX
local opacity,style="appearance.toast.text-opacity","appearance.notification-style"

function ux.Scope(store,refresh)
    local s={owner={},writes=0}
    function s.select(name,testing)
        if not store[name] then return false end
        s.owner,s.name,s.testing,s.failure={},name,testing,nil
        s.active=testing and {buy=false,opacity=100,style="toast"} or store[name]
        return true
    end
    function s.opacity()return s.active.opacity or s.active.oldOpacity or 100 end
    function s.write(key,value,owner)
        if owner~=s.owner then return false,"Profile changed. Review again." end
        if s.testing then return false,"Restore live settings first." end
        local field
        if key==opacity and type(value)=="number" and value>=0 and value<=100 and value%1==0 then
            field="opacity"
        elseif key==style and (value=="warning" or value=="toast") then field="style"
        elseif key=="buy" and type(value)=="boolean" then field="buy"
        elseif key=="changed" and value==false then field="changed"
        else return false,"Unsupported key or value." end
        s.writes=s.writes+1
        local ok,result=pcall(store.save,s.name,field,value)
        if owner~=s.owner then return false,"Profile changed. Review again." end
        s.active=store[s.name]
        s.failure=nil
        if not ok or result==false then s.failure="Save uncertain. Check the current value." end
        refresh()
        if s.failure then return false,s.failure end
        return true
    end
    function s.command(line)
        local key,value=line:match("^set ([%a%.%-]+) (%S+)$")
        if key==opacity and value:match("^%d+$") then value=tonumber(value)
        elseif key~=style then return false end
        return s.write(key,value,s.owner)
    end
    return s
end

ux.Page("Home",function(window)
    local store={Mira={oldOpacity=80,style="warning",buy=false,changed=true},
        Corin={style="toast",buy=true}}
    function store.save(name,key,value) store[name][key]=value end
    local s=ux.Scope(store,ux.Refresh)
    s.select("Mira")
    local prompt=ux.lib.NewConfirmation(window.frame)
    ux.scope,ux.rule=s,prompt
    local function activate(name,test)
        prompt.Close()
        s.select(name,test)
        ux.Refresh()
    end
    local function lock() if s.testing then return "Restore your profile to edit." end end
    local function scope()return s.owner end
    local function review()
        if s.testing then return end
        local owner,value=s.owner,not s.active.buy
        prompt.Open({title=value and "Ask before buying?" or "Turn buying off?",
            summary=s.name.." · "..(value and "Ask for each purchase. Nothing is bought now." or "Spend no gold."),
            label="Sample settings",reason="Only this character changes.",confirmTitle="Apply",cancelTitle="Cancel",
            confirm=function()s.write("buy",value,owner)end})
    end
    return {
        ux.Status(function()return s.testing and "warning" or "info",s.name..(s.testing and " · Temporary test" or " · This character"),
            s.failure or (s.testing and "Buying off. Restore your profile to edit.") or
            s.active.buy and "Ask before every purchase. No automatic spending." or "Buying off. No gold can be spent."end),
        {visible=function()return s.active.changed end,create=function(parent)
            local v=ux.lib.NewStatus(parent)
            function v.Refresh(w)return v.Render(w,"info","Upgrade kept buying off","Use Review buying to change this.")end
            return v
        end},
        {visible=function()return s.active.changed end,actions={{title="Dismiss update",run=function()
            s.write("changed",false,s.owner)
        end}}},
        {disabled=lock,actions={{title="Review buying",run=review}}},
        ux.Actions("Switch character",function()activate(s.name=="Mira" and "Corin" or "Mira")end,
            "Try test settings",function()activate(s.name,true)end,"Restore profile",function()activate(s.name)end),
        {heading="Appearance · Example public keys"},
        {kind="number",title="Text opacity (%)",integer=true,scope=scope,disabled=lock,
            get=s.opacity,set=function(v)return s.write(opacity,v,s.owner)end},
        {kind="choice",title="Notification style",choices={{id="toast",title="Toast"},{id="warning",title="Warning"}},
            scope=scope,disabled=lock,get=function()return s.active.style end,set=function(v)return s.write(style,v,s.owner)end},
        {disabled=lock,actions={{title="Set opacity to 80",run=function()s.command("set "..opacity.." 80")end},
            {title="Set style to Toast",run=function()s.command("set "..style.." toast")end}}}
    },function()prompt.Close();s.select(s.name)end
end)
