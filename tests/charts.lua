local lib=LibStub("LibThatThat-1.0")
local series={{id="a",title="A"},{id="b",title="B"}}
local rows={{id=1,values={a=1,b=-2}},{id=2,values={a=0}},{id=3,values={}},
    {id=4,values={a=3,b=9}},{id=5,values={a=5},joined=false}}
local layout=assert(lib.ChartLayout(rows,series,300,110,true))
assert(layout.zero==20 and layout.points[2].a.y==20)
assert(layout.points[2].a.joined and not layout.points[2].b)
assert(not layout.points[4].a.joined and not layout.points[5].a.joined)
assert(not lib.ChartLayout({rows[1],rows[1]},series,200,90))
assert(not lib.ChartLayout({{id=1,values={a=0/0}}},series,200,90))
assert(not lib.ChartLayout(rows,series,0,90))
local dense={}
for i=1,90 do dense[i]={id=i,values={a=1}} end
dense[30].values.a=30
dense[31].values.a=-20
dense[45].values={}
local sampled=assert(lib.SampleSeries(dense,"a",12))
assert(#sampled<=12 and sampled[1].id==1 and sampled[#sampled].id==90)
local high,low,gap
for _,p in ipairs(sampled) do
    high=high or p.id==30
    low=low or p.id==31
    gap=gap or (p.id>45 and not p.joined)
end
assert(high and low and gap and not dense[1].joined)
print("standalone chart geometry passed")
local guides=lib.ChartLayout({rows[1]},series,100,100,false,{reference=8,zone=3})
assert(guides.reference==100 and guides.zone==50)
assert(lib.ChartLayout({},series,100,100).empty)
for _,count in ipairs({7,30,90}) do
    for _,value in ipairs({-100,0,100}) do
        local history={}
        for i=1,count do history[i]={id=i,values={a=value}} end
        local g=assert(lib.ChartLayout(history,series,90,64,false))
        assert(g.points[1].a.y==32 and g.points[count].a.y==32)
    end
end
local older=setmetatable({},{__index=_G})
older._G=older
older.LibStub=false
local function loadOlder(path,...)
    return setfenv(assert(loadfile(path)),older)(...)
end
loadOlder("vendor/LibStub.lua")
loadOlder("tests/fixtures/minor6.lua")
local ns={}
loadOlder("samples/Integration.lua","Older",ns)
local example,why=ns.financeExample({})
assert(not example and why=="use local controls")
