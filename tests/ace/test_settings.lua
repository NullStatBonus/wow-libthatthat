local ct = ...
local function control(view,key)
    for _,w in ipairs(view.pane.children[1].children) do
        local path = w:GetUserData("path")
        if path and path[#path]==key then return w end
    end
    error("missing "..key)
end

ct.test("real AceConfig callbacks, focus, independent hosts, release and fallback",function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local registry = LibStub("AceConfigRegistry-3.0")
    local values = {a=false,b=true,count=0,extra={future="saved"},search="initial"}
    local calls, fallback = 0,0
    local locked,hidden = false,false
    local handler = {}
    function handler:Get(info) return values[info[#info]] end
    function handler:Set(info,value)
        calls = calls+1
        values[info[2]] = value
        values.path = table.concat(info,"/")
    end
    local group = {type="group",name="Options",args={
        a={type="toggle",name="A",order=1},
        b={type="toggle",name="B",order=2,disabled=function() return locked end,
           hidden=function() return hidden end},
        search={type="input",name="Search",order=3},
        count={type="range",name="Quantity",min=0,max=99,order=4},
        choice={type="select",name="Mode",values=function() return {one="One"} end,order=5},
    }}
    local pages = {{id="home",title="Home",group="Setup",cards={
        {id="a",title="First",description="First independent toggle"},
        {id="b",title="Second",description="Second independent toggle"}}},
        {id="broken",title="Broken",render=function() error("expected failure") end},
        {id="original",title="Original",legacy=true}}
    local function create(app)
        registry:RegisterOptionsTable(app,{type="group",name=app,handler=handler,
            get="Get",set="Set",args={home=group}})
        return assert(lib.NewSettingsWindow({app=app,title=app,pages=pages,
            fallback=function() fallback=fallback+1 end}))
    end
    local a,b = create("First"),create("Second")
    assert(a.Open())
    assert(b.Open())
    local pane = a.pane
    assert(pane~=b.pane)
    local edit = control(a,"search")
    edit:SetText("unfinished")
    edit:SetFocus()
    assert(a.Refresh())
    ctx.eq(control(a,"search"):GetText(),"unfinished")
    ctx.eq(values.search,"initial")
    ctx.eq(calls,0)
    local function click(index)
        a.pane.cards[control(a,"a")].buttons[index]:Click()
    end
    click(1)
    ctx.eq(values.path,"home/a")
    ctx.eq(values.a,true)
    click(2)
    ctx.eq(values.b,false)
    click(1)
    ctx.eq(values.a,false)
    click(2)
    ctx.eq(values.b,true)
    ctx.eq(calls,4)
    locked = true
    assert(a.Refresh())
    local deck = a.pane.cards[control(a,"b")]
    deck.buttons[2]:Click()
    ctx.eq(calls,4)
    hidden = true
    assert(a.Refresh())
    assert(not next(a.pane.cards))
    assert(control(a,"a").frame:IsShown())
    hidden,locked = false,false
    a.frame:SetSize(420,330)
    registry:NotifyChange("First")
    a.Close()
    assert(b.frame:IsShown() and not a.pane)
    assert(a.Open())
    assert(a.pane==pane)
    assert(not a.Select("broken"))
    assert(not a.frame:IsShown())
    assert(not a.Open("original"))
    ctx.eq(fallback,2)
    b.Close()
    ctx.eq(calls,4)
    ctx.eq(values.count,0)
    ctx.eq(values.extra.future,"saved")
end)

ct.test("AceDBOptions profile round trip and rollback",function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local db = LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
    local initial = db:GetCurrentProfile()
    db.profile.enabled=false
    db.profile.limit=0
    db.profile.future={key="untouched"}
    local function verify()
        ctx.eq(db:GetCurrentProfile(),initial)
        ctx.eq(db.profile.enabled,false)
        ctx.eq(db.profile.limit,0)
        ctx.eq(db.profile.future.key,"untouched")
    end
    local profiles = assert(lib.ProfileOptions(db))
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("ProfilesFixture",
        {type="group",name="Fixture",args={profiles=profiles}})
    local view = assert(lib.NewSettingsWindow({app="ProfilesFixture",title="Fixture",
        scope=function() return db:GetCurrentProfile() end,pages={{id="profiles",title="Profiles"}}}))
    assert(view.Open())
    assert(view.Refresh())
    verify()
    local new = control(view,"new")
    new:SetText("Custom")
    new:Fire("OnEnterPressed","Custom")
    ctx.eq(db:GetCurrentProfile(),"Custom")
    db.profile.enabled=true
    control(view,"choose"):Fire("OnValueChanged",initial)
    verify()
    view.Close()
    ctx.reload()
    db = LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
    verify()
    db:SetProfile("Custom")
    ctx.eq(db.profile.enabled,true)
    db:SetProfile(initial)
    verify()
end)
