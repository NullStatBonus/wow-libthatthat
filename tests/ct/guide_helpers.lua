-- A small flat world for the guide tests: three maps of 1000 by 1000 yards. One yard is .001 on a map.
local H={}
local maps={[1411]={1,1000,1000},[1413]={1,1000,2000},[1429]={0,1000,1000}}
function H.world()
    local me={n=500,w=500,inst=1,facing=0}
    H.native=C_Map.SetUserWaypoint~=nil
    C_Map.GetMapInfo=function(id) return maps[id] and {mapID=id,name="Map "..id,mapType=3,parentMapID=0} end
    C_Map.GetWorldPosFromMapPos=function(id,at)
        local m=maps[id]
        if m then return m[1],CreateVector2D(m[2]-at.y*1000,m[3]-at.x*1000) end
    end
    if C_Map.CanSetUserWaypointOnMap then C_Map.CanSetUserWaypointOnMap=function(id) return maps[id]~=nil end end
    UnitPosition=function() if me.n then return me.n,me.w,0,me.inst end end
    GetPlayerFacing=function() return me.facing end
    IsInInstance=function() return me.inside==true,me.inside and "party" or "none" end
    return me
end
-- A point of map 1411 (or another map of the same continent) by world yards.
function H.at(n,w,title,more)
    local map=w>1000 and 1413 or 1411
    local p={map=map,x=((map==1413 and 2000 or 1000)-w)/1000,y=(1000-n)/1000,title=title}
    for k,v in pairs(more or {}) do p[k]=v end
    return p
end
function H.guide(id,o)
    o=o or {}
    o.id,o.title,o.settings=id,o.title or id,o.settings or {}
    local log={}
    o.changed=o.changed or function(...) log[#log+1]=table.concat({...}," ") end
    return assert(LibStub("LibThatThat-1.0").NewGuide(o)),log,o.settings
end
-- The one waypoint of the game as text. Classic Era has none.
function H.pin()
    local p=H.native and C_Map.GetUserWaypoint()
    return p and ("%d %.3f %.3f%s"):format(p.uiMapID,p.position.x,p.position.y,C_SuperTrack.IsSuperTrackingUserWaypoint() and " tracked" or "") or nil
end
function H.setPin(map,x,y,tracked)
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map,x,y))
    C_SuperTrack.SetSuperTrackedUserWaypoint(tracked==true)
end
-- Stand-ins for the two navigation addons that LTT can use.
function H.tomtom()
    local t={shown={}}
    local old=C_AddOns.IsAddOnLoaded
    C_AddOns.IsAddOnLoaded=function(name) if name=="TomTom" then return true,true end; return old(name) end
    TomTom={AddWaypoint=function(_,map,x,y,o) local uid={map,x,y,title=o.title}; t.shown[#t.shown+1]=uid; return uid end,
        RemoveWaypoint=function(_,uid) for i,v in ipairs(t.shown) do if v==uid then table.remove(t.shown,i) end end end}
    return t
end
function H.waypointui()
    local t={}
    WaypointUIAPI={Navigation={NewUserNavigation=function(o) t.now=o end,GetUserNavigation=function() return t.now end,
        ClearUserNavigation=function() t.now=nil end}}
    return t
end
-- A world map window of 800 by 600 that shows one map.
function H.map(id)
    local map=CreateFrame("Frame",nil,UIParent)
    map:SetSize(800,600);map:SetPoint("CENTER")
    local canvas=CreateFrame("Frame",nil,map)
    canvas:SetSize(800,600);canvas:SetPoint("TOPLEFT")
    map.id,map.scale,map.canvas=id,1,canvas
    function map:GetMapID() return self.id end
    function map:GetCanvas() return canvas end
    function map:GetCanvasScale() return self.scale end
    WorldMapFrame=map
    return map
end
-- What the layer on this frame shows now: {x,y,size,round,r,g,b,a} from the anchor, in drawing order.
function H.drawn(parent)
    local out={}
    for _,f in ipairs({parent:GetChildren()}) do
        if f:IsVisible() and not f:GetName() then
            for _,t in ipairs({f:GetRegions()}) do
                local r,g,b,a=t:GetVertexColor()
                if t:IsShown() and t.ink then
                    local _,on,_,x,y=t:GetPoint(1)
                    if on==f then out[#out+1]={x=x,y=y,size=t:GetWidth(),ink=t.ink,see=t.see,t=t,round=t:GetWidth()>1} end
                end
            end
        end
    end
    return out
end
function H.count(list,name,keep)
    local n=0
    for _,d in ipairs(list) do if d.ink==name and (not keep or keep(d)) then n=n+1 end end
    return n
end
function H.clean(ctx,lib)
    for id,g in pairs(lib.guides.members) do lib.guides.impl.Release(g) end
    ctx.advance(.3)
    ctx.eq(lib.guides.active,nil)
    ctx.eq(lib.guides.frame and lib.guides.frame:GetScript("OnUpdate"),nil)
end
-- Wrap one test: a fresh world before it, and nothing left after it.
function H.fresh(run)
    return function(ctx)
        local me=H.world()
        local lib=LibStub("LibThatThat-1.0")
        run(ctx,me,lib)
        H.clean(ctx,lib)
    end
end
return H
