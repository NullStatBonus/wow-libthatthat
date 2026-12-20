local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local g=ns.gallery

local function price(silver)
    return ("%dg %02ds"):format(math.floor(silver/100),silver%100)
end

g.pages[1]=function(parent)
    local rows={
        {id="ore",item="Duskiron",lots=12,price=price(536)},
        {id="leaf",item="Mistleaf",lots=8,price=price(217)},
        {id="gem",item="Tide opal",lots=3,price=price(1744)},
        {id="fish",item="Pearlfin",lots=20,price=price(105)},
    }
    local hint=g.label(parent,"Compare Mistleaf bids with unrelated bids.",0,0,280)
    local status=g.label(parent,"Watching four goods.",0,224,280)
    local silver,bids,paints=217,0,0
    local view=assert(lib.NewDataTable(parent,{
        columns={{id="item",title="Item",weight=1.5},{id="lots",title="Lots",numeric=true},
            {id="price",title="Price",numeric=true,weight=1.3}},
        bind=function()
            if bids>0 then
                paints=paints+1
                status:SetText(bids.." bids · "..paints..(paints==1 and " row updated" or " rows updated"))
            end
        end}))
    g.place(view.frame,0,36)
    local function burst(matching)
        bids,paints=matching and 20 or 100,0
        for i=1,bids do
            if matching then
                silver=silver+1
                rows[2].price=price(silver)
            end
            view.Invalidate(matching and "leaf" or i)
        end
        status:SetText(bids.." bids · 0 rows updated")
    end
    g.market={view=view,status=status,
        matching=g.button(parent,"20 Mistleaf bids",0,186,134,function()burst(true)end),
        other=g.button(parent,"100 other bids",140,186,134,function()burst(false)end)}
    return function(w)
        bids=0
        hint:SetWidth(w)
        status:SetWidth(w)
        assert(view.Render(rows,w,140))
        return 248
    end
end

g.pages[3]=function(parent)
    local tasks={
        {"Letters from the pass","Deliver the dispatches."},{"The watch at dawn"},
        {"Frostbite","Gather six winterblooms."},{"A broken oath"},
        {"Lost provisions","Follow the cart tracks."},{"A strange light","Find the glow."},
        {"Shallows at dusk"},{"An uncharted sky","Climb the ridge."},
    }
    local hint=g.label(parent,"Reveal an entry. Click a row to select it.",0,0,280)
    local status=g.label(parent,"",0,304,280)
    local rows,selected,notes,width={},1,true
    local function entries()
        for i=1,1000 do
            local task=tasks[(i-1)%#tasks+1]
            local note=notes and task[2]
            rows[i]={id=i,note=note,title="#"..i.."  "..task[1]..(note and "\n|cffbac5d4"..note.."|r" or "")}
        end
    end
    entries()
    local view
    local function render()
        assert(view.Render(rows,width,220))
        status:SetText("Selected #"..selected.." of 1,000")
    end
    view=assert(lib.NewList(parent,{
        measure=function(r)return r.note and 46 or 28 end,
        selected=function()return selected end,
        select=function(id)selected=id;render()end}))
    g.place(view.frame,0,76)
    local function jump(id)return function()view.Reveal(id)end end
    local journal={view=view,status=status,
        first=g.button(parent,"First",0,36,52,jump(1)),
        middle=g.button(parent,"#500",58,36,56,jump(500)),
        last=g.button(parent,"Last",120,36,52,jump(1000))}
    journal.notes=g.button(parent,"Hide notes",178,36,100,function()
        notes=not notes
        journal.notes.SetText(notes and "Hide notes" or "Show notes")
        entries()
        render()
    end)
    g.expedition=journal
    return function(w)
        width=w
        hint:SetWidth(w)
        status:SetWidth(w)
        render()
        return 328
    end
end

g.pages[6]=function(parent)
    local rows={
        {id="gem",item="Dusk opal",qty=8,silver=1750},
        {id="herb",item="Sunbloom",qty=18,silver=325},
        {id="ore",item="Storm iron",qty=12,silver=860},
        {id="leaf",item="Frostleaf",qty=6,silver=410},
        {id="star",item="Astral shard",qty=3,silver=2400},
        {id="shield",item="Moonsteel",qty=9,silver=760},
    }
    local total=0
    for _,row in ipairs(rows) do
        row.price=price(row.silver)
        total=total+row.qty*row.silver
    end
    local hint=g.label(parent,"Select an item. Click a heading twice.",0,0,280)
    local status=g.label(parent,"",0,270,280)
    local key,dir,selected,width,view="price","desc",rows[1]
    local direction={price={asc="Lowest price",desc="Highest price"},
        qty={asc="Fewest",desc="Most"},item={asc="A to Z",desc="Z to A"}}
    local function render()
        assert(view.Render(rows,width,224,{item="Total value",price=price(total)}))
        status:SetText(selected.item.." selected · "..direction[key][dir].." first")
    end
    local function sort(id,direction)
        local field=id=="price" and "silver" or id
        table.sort(rows,function(a,b)
            if direction=="asc" then return a[field]<b[field] end
            return a[field]>b[field]
        end)
        key,dir=id,direction
        render()
    end
    view=assert(lib.NewDataTable(parent,{
        columns={{id="item",title="Item",sortable=true,weight=1.7},
            {id="qty",title="Qty",numeric=true,sortable=true},
            {id="price",title="Price",numeric=true,sortable=true,weight=1.4}},
        selected=function()return selected.id end,
        select=function(_,row)selected=row;render()end,
        sorted=function()return key,dir end,sort=sort}))
    g.place(view.frame,0,36)
    g.ledger={view=view,status=status}
    return function(w)
        width=w
        hint:SetWidth(w)
        status:SetWidth(w)
        sort(key,dir)
        return 294
    end
end
