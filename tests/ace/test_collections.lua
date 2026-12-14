local ct = ...
local function fixture()
    local items={}
    for i=1,1100 do
        items[i]={id="i"..i,itemID=i,title="Material "..i,shortage=i,owned=i,required="12–16",remaining="?"}
    end
    items[1].title="Arcanite Bar"
    local first={id="smith",title="Blacksmithing",expanded=true,items=items}
    local other={id="engineer",title="Engineering",items={items[1]}}
    local state={writes=0,marks={},opens=0,groups={first,other}}
    local model={
        groups=function() return state.groups end,
        categories={{id="endgame",label="Endgame",rgb={.7,.5,1}},
            {id="leveling",label="Leveling",rgb={.4,.8,.4}}},
        detail=function(g,item)
            state.opens=state.opens+1
            return {description=g.title,sections={{title="Stock",rows={{label="Unknown bank",value="7+"},
                string.rep("Long localized name ",10)}}},actions={{id="copy",label="Copy"}}}
        end,
        setMode=function(mode) state.mode=mode state.writes=state.writes+1 end,
        getMode=function() return state.mode end,
        getMark=function(id,cat) return state.marks[id..cat] or false end,
        setMark=function(id,cat,on) state.marks[id..cat]=on state.writes=state.writes+1 end,
    }
    return model,state
end

ct.test("three collection views share one path, query, marks and inspector",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local model,s=fixture()
    local a=assert(lib.NewCollectionBrowser(UIParent,model))
    local b=assert(lib.NewCollectionBrowser(UIParent,fixture()))
    b.Layout(340,180)
    a.Layout(720,420)
    ctx.eq(a.mode,"tree")
    ctx.eq(s.writes,0)
    ctx.eq(s.opens,0)
    assert(#a.buttons<25)
    assert(a.Select("smith","i1"))
    a.SetQuery("arc")
    a.modes.ledger:Click()
    ctx.eq(a.mode,"ledger")
    ctx.eq(a.query,"arc")
    ctx.eq(s.writes,1)
    a.modes.ledger:Click()
    ctx.eq(s.writes,1)
    assert(a.ToggleMark("endgame"))
    assert(a.ToggleMark("leveling"))
    ctx.eq(s.writes,3)
    a.Sort()
    a.modes.gallery:Click()
    local inspector=assert(a.inspector)
    assert(inspector.frame:IsShown())
    assert(a.Select("engineer","i1"))
    ctx.eq(a.selected[1],"engineer")
    assert(a.inspector==inspector)
    assert(a.ToggleMark("endgame"))
    assert(a.ToggleMark("leveling"))
    ctx.eq(s.marks["1endgame"],false)
    ctx.eq(s.marks["1leveling"],false)
    ctx.eq(s.writes,6)
    inspector.close:Click()
    assert(a.frame:IsShown() and not inspector.frame:IsShown())
    assert(a.Inspect())
    inspector.frame:GetScript("OnKeyDown")(inspector.frame,"ESCAPE")
    assert(not inspector.frame:IsShown())
    a.SetMode("tree")
    a.Layout(340,190)
    assert(a.Select("engineer","i1"))
    assert(a.detail:IsShown() and not a.scroll:IsShown())
    a.Back()
    ctx.eq(a.query,"arc")
    assert(a.scroll:IsShown() and not a.detail:IsShown())
    s.groups[2]=nil
    a.Refresh()
    ctx.eq(a.selected,nil)
    a.SetQuery("missing")
    a.SetQuery("")
    a.Layout(940,410)
    a.scroll:SetVerticalScroll(420)
    a.Refresh()
    ctx.eq(a.scroll:GetVerticalScroll(),420)
    a.SetMode("ledger")
    a.SetMode("tree")
    ctx.eq(a.scroll:GetVerticalScroll(),420)
    s.groups[1].items={{id="last",title="Last"}}
    a.Refresh()
    ctx.eq(a.scroll:GetVerticalScroll(),0)
    a.Close()
    ctx.eq(b.mode,"tree")
    assert(b.frame:IsShown())
    b.Close()
end)

ct.test("collection page, preference reload, disabled actions and fallback",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local model,s=fixture()
    local calls,failures=0,0
    model.run=function(id,group)
        assert(id=="export" and group=="smith")
        calls=calls+1
    end
    local group=s.groups[1]
    group.actions={{id="export",label="Export",disabledReason="Provider missing"}}
    local view=assert(lib.NewSettingsWindow({app="Collections",title="Collections",pages={
        {id="home",title="Home",render=function() return 40 end},
        {id="materials",title="Materials",render=lib.NewCollectionPage(model)},
    },fallback=function() failures=failures+1 end}))
    for _,w in ipairs({340,580,940}) do
        view.frame:SetSize(w,340)
        assert(view.Open("materials"))
        local b=view.collection
        b.buttons[2]:Click()
        ctx.eq(calls,0)
        group.actions[1].disabledReason=nil
        b.Refresh()
        b.buttons[2]:Click()
        ctx.eq(calls,1)
        group.actions[1].disabledReason="Provider missing"
        calls=0
        assert(b.Select("smith","i1"))
        assert(b.SetMode("gallery"))
        assert(b.inspector.frame:IsShown())
        view.frame:GetScript("OnKeyDown")(view.frame,"ESCAPE")
        assert(view.frame:IsShown() and not b.inspector.frame:IsShown())
        view.Close()
        assert(view.Open("materials") and view.collection==b)
        ctx.eq(b.mode,"gallery")
        s.mode=nil
        view.Refresh()
        ctx.eq(b.mode,"tree")
    end
    ctx.eq(s.writes,3)
    local b=view.collection
    b.SetMode("ledger")
    assert(b.SetGroup("engineer"))
    b.Filter(1)
    b.Filter(0)
    b.SetMode("tree")
    b.SetQuery("material")
    b.search:GetScript("OnEnterPressed")(b.search)
    assert(b.selected and b.selected[2]=="i2")
    model.groups=function() error("unsupported") end
    assert(not view.Refresh())
    ctx.eq(failures,1)
    assert(not view.frame:IsShown())
end)
