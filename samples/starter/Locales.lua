local _,ns=...
local translated={
    deDE={Home="Start",Profiles="Profile",About="Info",["Show greeting"]="Begrüßung anzeigen",
        ["Hello!"]="Hallo!",Libraries="Bibliotheken",Embedded="Enthalten",Active="Aktiv"},
}
ns.L=setmetatable(translated[GetLocale()] or {},{__index=function(_,key)return key end})
