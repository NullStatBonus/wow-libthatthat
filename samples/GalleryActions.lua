-- Synthetic stock and cursor only. No bags, item APIs, saved state or transactions.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local g=ns.gallery

g.pages[2]=function(parent)
    local stock={
        {"Dusk opal","Gems",8,1750,134089},{"Sunbloom","Herbs",18,325,134414},
        {"Storm iron","Ore",12,860,134572},{"Frostleaf","Herbs",6,410,134205},
        {"Astral shard","Gems",3,2400,134088},{"Moonsteel","Ore",9,760,133232},
    }
    local v={rows={},status=g.label(parent,"",0,38,150)}
    g.pouch=v
    local tip=g.label(parent,"Change filters and sort order together. Escape closes the menu.",0,0,260)
    local show,sort={Herbs=true,Ore=true,Gems=true},3
    local width
    local function paint()
        local list={}
        for _,item in ipairs(stock) do if show[item[2]] then list[#list+1]=item end end
        table.sort(list,function(a,b)
            if sort==1 then return a[1]<b[1] end
            return a[sort]>b[sort]
        end)
        v.status:SetText(#list.." of 6 stacks")
        local y=tip:GetStringHeight()+47
        for i,row in ipairs(v.rows) do
            local item=list[i]
            row.frame:SetShown(item~=nil)
            if item then
                local badge=("%d × %dg %02ds each"):format(item[3],math.floor(item[4]/100),item[4]%100)
                g.place(row.frame,0,y)
                y=y+row.Bind({id=item[1],title=item[1],badge=badge,icon=item[5]},width)+3
            end
        end
    end
    for i=1,#stock do v.rows[i]=assert(lib.NewItemCue(parent,{})) end
    local order={quantity=3,name=1,price=4}
    v.filters=assert(lib.NewControl(parent,{kind="multi",keepOpen=true,width=138,
        choices={{id="Herbs",title="Herbs",section="Show materials"},{id="Ore",title="Ore"},
            {id="Gems",title="Gems"},{id="quantity",title="Quantity",mark="radio",section="Sort by"},
            {id="name",title="Name",mark="radio"},{id="price",title="Unit price",mark="radio"}},
        get=function(id)return order[id]==sort or show[id]end,
        format=function()return "Filter & sort" end,
        set=function(id,on)
            if order[id] then sort=order[id] else show[id]=on end
            paint()
        end}))
    return function(w)
        tip:SetWidth(w)
        local y=tip:GetStringHeight()+8
        g.place(v.status,0,y+6)
        g.place(v.filters.frame,w-138,y)
        width=w>=425 and w-174 or w
        paint()
        return y+40+#stock*47
    end
end

g.pages[5]=function(parent)
    local goods={{"Duskiron","5s 36c",134572},{"Mistleaf","2s 17c",134205},
        {"Tide opal","17s 44c",134089},{"Oathblade"}}
    local v={goods={}}
    g.pack=v
    local held,locked,text,width=nil,false,"",280
    local tip=g.label(parent,"Pick a sample, then click the search field or the price card. Try a bound item or lock the field.",0,0,260)
    local status=g.label(parent,"No sample held",0,0,260)
    local function describe()
        local item=goods[held]
        status:SetText(locked and "Locked. Unlock before dropping." or
            (not item and "No sample held" or item[1]..(item[2] and " ready to drop." or " is bound.")))
    end
    local function paint()
        local result={id="price",title="Reagent prices",badge=text=="" and "Choose or type a reagent" or "No match",icon=133784}
        for _,item in ipairs(goods) do
            if text~="" and item[2] and item[1]:lower():find(text:lower(),1,true) then
                result.title,result.badge,result.icon=item[1],item[2].." each",item[3]
                break
            end
        end
        v.target.Bind(result,width)
    end
    local function disabled() return locked and "Search locked" end
    local drop={label="Drop a reagent",cursor=function()if held then return "item",held end end,
        eligible=function(id)return goods[id][2]~=nil end,
        accept=function(id)
            held,text=nil,goods[id][1]
            v.search.Discard()
            status:SetText(text.." accepted.")
            paint()
        end}
    v.search=assert(lib.NewControl(parent,{kind="search",itemDrop=drop,disabled=disabled,
        get=function()return text end,set=function(value)text=value;paint()end}))
    v.target=assert(lib.NewItemCue(parent,{itemDrop=drop,disabled=disabled}))
    for i,item in ipairs(goods) do
        v.goods[i]=g.button(parent,item[1],0,0,116,function()
            held=held~=i and i or nil
            describe()
        end)
    end
    v.lock=g.button(parent,"Lock",0,0,84,function()
        locked=not locked
        v.lock.SetText(locked and "Unlock" or "Lock")
        v.search.Refresh()
        describe()
    end)
    return function(w)
        width=w
        tip:SetWidth(w)
        local y=tip:GetStringHeight()+12
        local cols=w>=460 and 4 or 2
        local cell=(w+6)/cols
        for i,b in ipairs(v.goods) do
            b.Refresh(cell-6)
            g.place(b.frame,((i-1)%cols)*cell,y+math.floor((i-1)/cols)*38)
        end
        y=y+4/cols*38
        g.place(status,0,y+6)
        status:SetWidth(w-90)
        g.place(v.lock.frame,w-84,y)
        g.place(v.search.frame,0,y+44)
        v.search.Refresh(w)
        g.place(v.target.frame,0,y+88)
        paint()
        return y+146
    end
end
