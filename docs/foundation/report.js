// Browser fixtures only. All money is integer copper. Null means no observation.
const $=id=>document.getElementById(id), all=(query,root=document)=>[...root.querySelectorAll(query)]
const esc=value=>String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;")
const words=text=>text.split("|")[{en:0,de:1,ru:2,zh:3}[$("language").value]]
const names={
 report:["Inventory","SellThat","Which stacks are worth reviewing?","Choose a stack and compare cost, proceeds and protection. Switch layouts, rescan or remove the selected stack.","Search for bars, compare quality and sort by profit. Open a protected stack, then try a stale quote. Move the report and cancel."],
 merchant:["Merchant","SellThat & KeepThat","Keep the merchant reachable","Switch docking sides. Open a second companion, start a warning and shrink the merchant. Closing a companion leaves the merchant open.","Choose the alternate companion when space is tight. Cancel a price check, resume it, then close the merchant during a sample question."],
 finance:["Finance","SellThat","What changed the balance?","Select a day to link both series and the exact ledger. Compare a loss, a measured zero and a missing date.","Change the range or scope. Hide one series. Use Tab and Enter to inspect a date without hovering over a bar."],
 checklist:["Checklist","CheckThat","See what’s left to verify","Advance a practice run and compare overall progress with the outcome counts in each category.","Switch to an unknown total, cancel and resume. Select any segment to read the category breakdown. No live checks run."],
 auction:["Auction House","SellThat","Return to an attached report","Dismiss the reminder, visit another tab, then reopen the report. Change the attachment and drag the minimap launcher.","Use arrow keys on the launcher to reposition it. The strip stays dismissed for this visit. Closing the Auction House ends the visit."],
 recovery:["Recovery","SellThat","Keep the draft through a failure","Type a local note, simulate a missing helper or older provider and open redacted history. Retry without losing your draft.","The same report shell stays open on failure. Select the log text, then Escape to return to the draft. Nothing is exported."]
}
const layouts={auto:"Recommended",a:"A · Fixed detail",b:"B · Drawer",c:"C · Inline"}
const pages={today:"Today|Heute|Сегодня|今天",sell:"Sell|Verkaufen|Продажа|出售",buy:"Buy to Resell|Zum Weiterverkauf|Для перепродажи|转售",finance:"Finance|Finanzen|Финансы|财务"}
const title=t=>words(pages[t])
const btn=(act,text,id="",cls="",attrs="")=>`<button data-do="${act}" data-id="${id}" class="${cls}" ${attrs}>${text}</button>`
const named=name=>`aria-label="${esc(name)}" title="${esc(name)}"`
const pressed=on=>`aria-pressed="${!!on}"`
const choose=(key,options,value,label)=>`<select data-pick="${key}" aria-label="${label}">${Object.entries(options).map(([id,name])=>`<option value="${id}" ${id==value?"selected":""}>${esc(name)}</option>`).join("")}</select>`
const input=(k,v,label)=>`<input data-field="${k}" autocomplete="off" value="${esc(v)}" placeholder="${label}" aria-label="${label}">`
const close=(act,label)=>btn(act,"×","","square close",named(label))
const small=(id,label)=>btn(id,label,"","secondary")
function money(copper,signed=false){
 if(copper==null)return '<span class="unknown">Unknown</span>'
 const units=["g","s","c"],n=Math.abs(copper),parts=[Math.floor(n/10000),Math.floor(n/100)%100,n%100]
 const sign=copper<0?"−":signed&&copper>0?"+":""
 return `<span class="currency" aria-label="${sign}${parts.map((v,i)=>v+units[i]).join(" ")}">${sign}${parts.map((v,i)=>`<i>${v}<u>${units[i]}</u></i>`).join("")}</span>`
}
const assets=[
 '<path d="M4 28 23 8l16 3 5 11-23 19L4 38z" fill="currentColor"/><path d="M4 28 23 8l16 3-21 20z" fill="#fff6"/><path d="M18 31 39 11l5 11-23 19z" fill="#0004"/><path d="M9 26 23 11l9 2z" fill="#fff8"/>',
 '<path d="M8 24Q6 6 40 4Q32 35 13 32L6 43l-3-2z" fill="currentColor"/><path d="M12 28 35 10 17 29z" fill="white"/><path d="M20 34Q30 22 45 24Q39 43 20 34" fill="currentColor"/>',
 '<path d="M8 6 39 12 44 33 12 42 4 33Z" fill="currentColor"/><path d="M8 6 39 12 35 33 4 33Z" fill="#fff4"/><path d="M21 8 17 34 20 39M5 20 37 22 41 23" fill="none" stroke="#f7d794" stroke-width="3"/>',
 '<path d="M7 16 18 4h15l9 13-16 27z" fill="currentColor"/><path d="M7 16 18 4h15l9 13z" fill="#fff6"/><path d="M26 44 32 16 42 17z" fill="#0005"/><path d="M17 16 25 6 32 16 26 32Z" fill="white" opacity=".55"/>'
]
const art=(i,color="#8bc7ef")=>`<svg class="glyph" aria-hidden="true" viewBox="0 0 48 48" style="color:${color}">${assets[i]}</svg>`
const stock=[
 ["Arcanite Bar|Arkanitbarren|Арканитовый слиток|奥金锭",0,"Rare",20,6500,7462,"#90c9ff"],
 ["Dreamfoil",1,"Common",8,1230,1725,"#aadc73"],
 ["Mooncloth",2,"Rare",3,4391,7860,"#abd2f7"],
 ["Star Ruby",3,"Uncommon",2,9903,8911,"#ff7076"],
 ["Mithril Bar",0,"Common",12,425,580,"#e5ccbf"],
 ["Mountain Silversage|Bergsilbersalbei aus dem Hochland|Горный серебряный шалфей|山鼠草",1,"Common",12,221,315,"#94dfda"],
 ["Enchanted Runecloth|Verzauberter Runenstoff der Verzauberkunst|Зачарованная руническая ткань|魔化符文布",2,"Uncommon",6,1450,2336,"#dca5ff"],
 ["Azerothian Diamond",3,"Rare",1,17100,20104,"#94e2f0"],
 ["Thorium Bar",0,"Common",4,316,316,"#adc4ba"],
 ["Black Lotus",1,"Rare",1,62318,86792,"#d7a2ff"],
 ["Silk Cloth",2,"Common",20,61,68,"#f9a198"],
 ["Large Brilliant Shard",3,"Rare",1,10732,12490,"#75b8ff"]
]
let s,topic,design,anchor={},moving
function init(){
 all("select:not(#screen select)").forEach(e=>e.selectedIndex=0)
 all("input[type=checkbox]").forEach(e=>e.checked=false)
 s={page:"sell",selected:1,view:true,source:"ready",q:"",order:"bag",quality:"all",gone:new Set(),batch:0,rescans:0,
  day:18,scope:"realm",range:7,auction:true,vendor:true,log:[],calls:0,closed:{},move:null,pos:{x:0,y:0},
  paused:{},scan:"running",checked:4,partner:true,manual:false,dock:"right",shortVendor:false,question:false,sellers:"merchant",
  outcome:"",step:7,run:"running",strip:true,tab:"st",visit:1,attached:"main",angle:32,note:"",history:false}
 anchor={}
}
function items(){
 const result=[]
 for(let i=0;i<Number($("count").value);i++){
  const id=i+1
  if(s.gone.has(id))continue
  const [phrase,picture,tier,qty,cost,value,color]=stock[i%stock.length]
  const name=phrase.includes("|")?words(phrase):phrase
  const unit=value+(id%4)*s.rescans
  const r={id,name,picture,tier,qty,cost:cost*qty,unit,proceeds:unit*qty,profit:(unit-cost)*qty,color,locked:i%12===0}
  result.push(r)
 }
 return result
}
const perPage=20
function filtered(data){
 const rows=data.filter(r=>(s.quality==="all"||s.quality===r.tier||s.quality==="locked"&&r.locked)&&
  (r.name+" #"+r.id).toLowerCase().includes(s.q.toLowerCase().trim()))
 if(s.order==="profit")rows.sort((a,b)=>b.profit-a.profit)
 if(s.order==="cost")rows.sort((a,b)=>a.cost-b.cost)
 if(s.order==="name")rows.sort((a,b)=>a.name.localeCompare(b.name))
 return rows
}
function info(text,action="",actionName="retry",kind=""){
 return `<div class="notice ${kind}"><span>${text}</span>${action?btn(actionName,action):""}</div>`
}
function problem(){
 const issue={
  pending:["Checking prices…","Finish sample","retry","pending"],
  stale:["Last quote 2 hours ago. This estimate needs a fresh price.","Refresh prices"],
  disabled:["Price checks are off for this character.","Enable in sample"],
  partial:["Bank counts are unknown. Only carried stacks are shown.","Read sample bank"],
  error:["Couldn’t read the inventory snapshot.","Retry","retry","failed"],
  missing:["The report helper is missing. The draft and redacted log are still available.","Retry"],
  older:["The loaded provider can’t show this report. The previous draft is safe.","Retry"]
 }[s.source]
 return issue?info(...issue):""
}
function events(msg,call=false){
 if(call)s.calls++
 if(msg){
  s.log.unshift(msg)
  s.log.length=Math.min(6,s.log.length)
 }
 $("calls").textContent=s.calls
 $("log").innerHTML=s.log.map(l=>`<li>${esc(l)}</li>`).join("")
 $("activity").textContent=s.log[0]||names[topic][4]
 $("owner").textContent=names[topic][1]+" · "+$("client").value+" · Fictional data"
}
function progress(value,total,state,key){
 const label=state==="cancelled"?"Cancelled":value===total?"Complete":state==="unknown"?"Total unknown":"In progress"
 const text=state==="unknown"?value+" checked":value+" / "+total
 const start=state==="cancelled"?"Resume":value===total?"Restart":"Advance"
 return `<div class="meter">
  <div class="flow"><strong>${key==="run"?"Practice":"Price checks"} · ${text}</strong><span>${label}</span></div>
  <div role="progressbar" aria-label="${key==="run"?"Checklist":"Prices"}" aria-valuetext="${label} · ${text}" aria-valuemin="0" aria-valuemax="${total}" ${state==="unknown"?"":`aria-valuenow="${value}"`} class="track ${state}">
  <div style="width:${state==="unknown"?100:100*value/total}%"></div></div>
  <div class="flow">${btn("advance",start,key)}${state!=="cancelled"&&value!==total?btn("unknown",state==="unknown"?"Show total":"Unknown total",key,"secondary")+btn("cancel","Cancel",key,"secondary"):""}</div></div>`
}
function detail(r,layout){
 const caveat=r.locked?words("Protected by KeepThat. Excluded from sale.|Durch KeepThat geschützt. Vom Verkauf ausgeschlossen.|Защищено KeepThat. Исключено из продажи.|KeepThat 已保护该组物品，不会出售。"):
  r.profit<0?"Estimated loss. Compare with the cost before continuing.":"Estimate only. Fees and final prices can change."
 const label=words("Back to items|Zurück zur Gegenstandsliste|Вернуться к предметам|返回物品列表")
 return `<section class="detail" data-detail="${r.id}" aria-label="Details for ${r.name}">
  <div class="flow"><strong>${layout==="b"?"Item details":"Stack #"+r.id}</strong>${btn("back","‹ "+label,r.id,"secondary")}</div>
  <div class="product">${art(r.picture,r.color)}<div><h2>${r.name}</h2><small>${r.tier} · ${r.qty} items · #${r.id}</small></div></div>
  <p class="${r.locked?"caution":""}">${r.locked?"◆ ":""}${caveat}</p>
  <div class="totals">
  ${[["Stack cost",r.cost],["Price per item",r.unit],["Gross proceeds",r.proceeds],["Gross profit",r.profit]].map(([name,n],i)=>`<div><span>${name}</span>${money(n,i===3)}</div>`).join("")}</div>
  <p>${s.source==="stale"?"Stale quote · 2 hours ago":"Quoted 4 min ago"} · ${r.qty} × ${money(r.unit)}</p>
  ${btn("refresh","Refresh estimate",r.id,"primary")}
 </section>`
}
function catalog(layout){
 const data=items(),rows=filtered(data)
 const find=rows.find(r=>r.id===s.selected),exists=data.some(r=>r.id===s.selected)
 s.batch=Math.min(s.batch,Math.max(0,Math.ceil(rows.length/perPage)-1))
 const start=s.batch*perPage,shown=rows.slice(start,start+perPage)
 const inspect=s.view&&find&&shown.includes(find)
 if(!data.length&&!(s.view&&s.selected&&s.gone.has(s.selected)))return info("No stacks in this inventory. Load the practice set to try a search.","Load 24 stacks","load")
 const missing=s.view&&s.selected&&!exists?info("Stack #"+s.selected+" left the inventory. Nothing was substituted.","Dismiss","dismiss"):
  s.view&&exists&&!find?info("The selected stack is outside this filter.","Clear filters","clear"):""
 const search=words("Find a stack or #ID|Im Inventar suchen|Поиск в инвентаре|搜索物品或编号")
 const controls=`<div class="filter">
   ${input("search",s.q,search)}${btn("clear","×","","secondary square",named("Clear filters"))}
   ${choose("quality",{all:"All qualities",Common:"Common",Uncommon:"Uncommon",Rare:"Rare",locked:"Protected"},s.quality,"Filter quality")}
   ${choose("order",{bag:"Bag order",profit:"Highest profit",cost:"Lowest cost",name:"Name A–Z"},s.order,"Sort stacks")}
 </div>`
 if(!data.length)return missing
 if(!rows.length)return controls+(missing||info("No stacks match this search.","Clear filters","clear"))
 const total=Math.ceil(rows.length/perPage)
 const page=(key,text,disabled)=>btn("batch",text,key,"secondary square",named({prev:"Previous page",next:"Next page",first:"First page",last:"Last page"}[key])+(disabled?" disabled":""))
 const pager=`<div class="paging"><span>${start+1}–${start+shown.length} of ${rows.length}</span>${total>1?page("first","«",!start)+page("prev","‹",!start)+page("next","›",s.batch+1===total)+page("last","»",s.batch+1===total):""}</div>`
 const list=shown.map(r=>`<div class="entry" data-row="${r.id}">
   <button data-do="inspect" data-id="${r.id}" class="stock" ${pressed(r===find)} aria-expanded="${!!inspect&&r===find}">
    ${art(r.picture,r.color)}
    <span class="caption"><b>${r===find?'<span class="mark">▶ </span>':""}${r.name}</b>
     <small>${r.qty} × · #${r.id} · ${r.locked?'<span class="caution">Protected</span>':r.tier}</small></span>
    <span class="cell cost">${money(r.cost)}</span><span class="cell gain ${r.profit<0?"negative":""}"><small>Profit</small>${money(r.profit,true)}</span>
   </button>
   ${layout==="c"&&inspect&&r===find?detail(r,layout):""}
 </div>`).join("")
 const table=`<div class="data"><div class="columns"><span>Stack</span><span class="cost">Stack cost</span><span>Est. profit</span></div>
  <div class="inventory" data-scroll="items" role="region" aria-label="Inventory stacks" tabindex="0">${list}</div>${pager}</div>`
 const drawer=layout==="b"&&inspect
 return controls+missing+`<div class="results ${inspect?layout:""}">${drawer?"":table}${inspect&&layout!=="c"?detail(find,layout):""}</div>`
}
function navigation(){
 const labels=Object.fromEntries(Object.keys(pages).map(id=>[id,title(id)]))
 return `<div class="tabs">${Object.entries(labels).map(([id,name])=>btn("page",name,id,"",pressed(id===s.page))).join("")}</div>
 <div class="compact">${choose("page",labels,s.page,"Report section")}</div>`
}
function today(){
 const data=items(),locked=data.filter(r=>r.locked).length
 return `<div class="ribbon">${art(0)}<div><h2>${data.length} stacks in your bags</h2><p>${locked} protected · ${data.length-locked} available for review</p></div></div>
 <div class="deck">${btn("page",`<span>Review inventory</span><b>${data.length} stacks ›</b><small>Inspect profit and costs</small>`,"sell","tile")}
 ${btn("page",`<span>Finance · Dec 20</span>${money(daily(20).net,true)}<small>Compare income and expenses ›</small>`,"finance","tile")}</div>
 ${progress(s.checked,12,s.scan,"scan")}`
}
// Series use the same dates and zero. Empty days have no bar or invented value.
const ledger=[
 [31744,2000],[-4287,3000],null,[5600,0],[27485,2903],[0,0],[9661,1411],
 [15420,1340],[-7800,3820],null,[0,0],[26411,-8600],[9450,1545],[-7668,2195]
]
function daily(day){
 const pair=ledger[day-7]
 if(!pair)return {day,net:null}
 const [a,b]=pair.map(n=>s.scope==="realm"?n:Math.trunc(n*.6))
 return {day,auction:a,vendor:b,net:a+b}
}
function finance(){
 const days=Array.from({length:s.range},(_,i)=>daily(21-s.range+i))
 const active=["auction","vendor"].filter(id=>s[id])
 const peak=Math.max(1,...days.flatMap(d=>active.map(id=>Math.abs(d[id]??0))))
 const selected=daily(s.day)
 const values=days.filter(d=>d.net!=null)
 const total=values.reduce((n,d)=>n+d.net,0)
 const label=(d,key)=>d[key]==null?"No record":(d[key]>0?"+":"")+d[key]+" copper"
 const bars=days.map(d=>{
  let plots=d.net==null?'<span class="gap">–</span>':active.map(id=>{
   const n=d[id]
   return `<span class="plot"><i class="${id}" style="${n<0?"top":"bottom"}:50%;height:${Math.abs(n)*49/peak}%"></i></span>`
  }).join("")
  return btn("date",`<span class="plotbox">${plots}${active.every(id=>d[id]===0)?'<span class="gap">0</span>':""}</span><span>${d.day}</span>`,d.day,"barbtn",
   pressed(d.day===s.day)+" "+named("Dec "+d.day+" · Auction "+label(d,"auction")+" · Vendor "+label(d,"vendor")))
 }).join("")
 const toggle=(id,name)=>btn("series",`<i class="${id}"></i>${name} ${s[id]?"✓":"off"}`,id,"secondary",pressed(s[id]))
 const tile=(name,value,more)=>`<div class="card"><small>${name}</small><b>${value}</b><p>${more}</p></div>`
 return `<div class="flow">${choose("scope",{realm:"All characters",character:"Current character"},s.scope,"Scope")}${choose("range",{7:"7 days",14:"14 days"},s.range,"History range")}</div>
  <div class="deck">${tile("Recorded net · all sources",money(total,true),values.length+" of "+s.range+" days recorded")}
   ${tile("December "+s.day+" · net",selected.net==null?"No record":money(selected.net,true),selected.net==null?"Excluded from total":label(selected,"net"))}</div>
  <div class="flow">${toggle("auction","Auction")}${toggle("vendor","Vendor")}<small>Visible series only · net includes both</small></div>
  <div data-scroll="chart" class="chart"><div class="axis" aria-hidden="true"><span>+</span><b>0</b><span>−</span></div><div class="bars" style="min-width:${days.length*32}px">${bars}</div></div>
  <p>December · – means no record · 0 means no change</p>
  <h3>Daily values</h3>
  <div class="daily" data-scroll="daily">${[...days].reverse().map(d=>btn("date",`<b>Dec ${d.day}</b>${d.net==null?"<span>No record</span>":["auction","vendor","net"].map(id=>`<span><small>${id}</small>${money(d[id],true)}</span>`).join("")}`,d.day,"day",pressed(d.day===s.day))).join("")}</div>`
}
function checklist(){
 const groups=["Inventory","Vendor prices","Pickup warnings"]
 const outcomes=["Pass","Review","Skipped","Pending"]
 return progress(s.step,12,s.run,"run")+groups.map((group,i)=>{
  const counts=[0,0,0,0]
  for(let j=0;j<4;j++)counts[i*4+j<s.step?[0,0,1,2][(i+j)%4]:3]++
  return `<section class="card"><div class="flow"><strong>${group}</strong><small>${4-counts[3]} of 4 checked</small></div>
   <div class="segments">${counts.map((n,i)=>n?btn("segment",n,group+"-"+i,"type"+i,"style='flex:"+n+"' "+named(group+" · "+n+" "+outcomes[i])):"").join("")}</div>
   <div class="flow">${counts.map((n,i)=>`<span>${outcomes[i]} ${n}</span>`).join("")}</div>
   ${s.outcome.startsWith(group+"-")?`<p class="mint">${group} · ${counts[s.outcome.split("-")[1]]} ${outcomes[s.outcome.split("-")[1]]} in this practice run</p>`:""}</section>`
 }).join("")+"<p>Practice only · no verdicts saved</p>"
}
function recovery(){
 if(s.history)return `<div class="flow"><h3>Redacted history</h3>${small("history","‹ Return to draft")}</div>
  <textarea aria-label="Sample history" readonly>[09:40:07] [SellThat] Opened report&#10;[09:40:12] [SellThat] Character [hidden]&#10;[09:40:15] [SellThat] Refresh requested</textarea><p>Only this sample is visible. The draft stays private.</p>`
 return `<label>Local draft ${input("note",s.note,"Optional note")}</label>${problem()||'<p class="mint">Report ready · draft kept for this session</p>'}${small("history","Read redacted history")}`
}
function header(name,subtitle,action,tool=""){
 return `<div class="head"><div class="title"><h2>${name}</h2><small>${subtitle}</small></div>${tool}${close(action,"Close "+name)}</div>`
}
const closed=name=>info(name+" closed.","Reopen "+name,"open")
function report(layout){
 let body=topic==="checklist"?checklist():topic==="recovery"?recovery():problem()
 const movable=topic==="report"
 const name=topic==="checklist"?"CheckThat":topic==="recovery"?"SellThat · Notes":topic==="merchant"?"SellThat · Merchant":"SellThat"
 const pane=topic==="finance"?"finance":s.page
 if(s.closed[topic])return `<div class="demo">${closed(name)}</div>`
 if(s.move&&movable)body=`<div class="card"><b>Position · ${s.move.x}, ${s.move.y}</b><p>Adjust by 8 px. Escape discards the move.</p>
  <div class="flow">${["←","↑","↓","→"].map((k,i)=>btn("nudge",k,i,"square",named(["Move left","Move up","Move down","Move right"][i]))).join("")}</div>
  <div class="flow">${btn("save","Done")}${small("zero","Reset position")}${small("discard","Cancel")}</div></div>`
 else if(["ready","stale","partial"].includes(s.source)&&!["checklist","recovery"].includes(topic)){
  if(topic==="merchant")body+=progress(s.checked,12,s.scan,"scan")
  body+=pane==="finance"?finance():pane==="today"?today():catalog(layout)
 }else if(["missing","older"].includes(s.source)&&!["checklist","recovery"].includes(topic))body+=small("recover","Open local draft and history")
 const pos=s.move||s.pos
 return `<article class="demo shell" data-skin="b" ${movable?`style="--x:${pos.x}px;--y:${pos.y}px"`:""}>
  ${header(name,"Practice · "+(topic==="checklist"?"12 checks":topic==="finance"?title("finance"):"Bags & bank"),"close",movable?small("move","Move"):"")}
  <div class="pane" data-scroll="pane">${!s.move&&["report","merchant","auction"].includes(topic)?navigation():""}${body}</div>
 </article>`
}
function merchant(layout){
 if(s.closed.vendor)return `<div class="demo">${closed("Merchant")}</div>`
 const kt=`<article class="demo companion" data-skin="b">
   ${header("KeepThat",s.manual?"Manual placement":"Companion","kt")}
   <div class="pane"><div class="product">${art(0)}<b>Arcanite Bar</b></div><p>Keep 20 in your bags. This stack is protected.</p>
   <p class="mint">Loot · +1 Dreamfoil</p>${small("manual",s.manual?"Return to dock":"Keep on left")}</div></article>`
 const question=s.question?
  `<div class="notice"><b>Don’t Do That · Sample</b><strong>200 arrows · 1 bundle</strong><span>Total ${money(500)}</span><p>Only this bundle would be covered. This review cannot buy arrows.</p>${btn("decline","Cancel")}${small("answer","Preview approval")}</div>`:
  `<span class="caution">Closest Vendor · Low ammo</span>${small("warn","Show sample question")}`
 const game=`<article class="demo native"><div class="head"><h2>Merchant</h2>${close("vendor","Close merchant")}</div>
   <div class="pane" data-scroll="vendor"><small>Blizzard surface · sample</small>${question}
   <div class="product">${art(2,"#ffc191")}<div>Arrows × 200<br>5s per bundle</div></div>
   ${small("shortVendor",s.shortVendor?"Taller merchant":"Shorter merchant")}
   ${small("side",s.dock==="right"?"Dock SellThat left":"Dock SellThat right")}
   ${small("kt",s.partner?"Hide KeepThat":"Show KeepThat")}
   ${small("preview","Ask for preview")}</div>
  </article>`
 const alternate=s.partner&&s.manual&&s.dock==="left"
 const physical=alternate?"right":s.dock
 const st=`<div class="sellhost">${report(layout)}</div>`
 const chooser=btn("showOwner","Merchant","merchant","gameTab",pressed(s.sellers==="merchant"))+
  btn("showOwner","SellThat","st","",pressed(s.sellers==="st"))+
  (s.partner?btn("showOwner","KeepThat","kt","",pressed(s.sellers==="kt")):"")
 return `<div class="dockbar"><b>${alternate?"Left side occupied · SellThat stays right":"SellThat · "+s.dock} · ${s.manual&&s.partner?"KeepThat fixed left":"Automatic placement"}</b>
  <div class="flow">${btn("side","Switch side")}${btn("kt",s.partner?"Hide KeepThat":"Add KeepThat")}${btn("shortVendor",s.shortVendor?"Taller merchant":"Shorter merchant")}</div></div>
  <div class="docknav">${chooser}</div>
  <div class="dock host-${s.sellers} ${s.shortVendor?"reduced":""} ${s.partner?"trio":""}">${physical==="left"?st:s.partner?kt:""}${game}${physical==="right"?st:s.partner?kt:""}</div>`
}
function auction(layout){
 if(s.closed.house)return `<div class="demo">${closed("Auction House")}</div>`
 const angle=s.angle*Math.PI/180
 const launcher=btn("launch","S","","map",named("SellThat launcher · drag or use arrow keys")+` style="left:${50+44*Math.cos(angle)}%;top:${50+44*Math.sin(angle)}%"`)
 return `<div class="demo mounted" data-skin="b">
  <div class="head"><div class="title"><h2>Auction House</h2><small>Sample · visit ${s.visit} · ${s.attached} host</small></div><div class="minimap">${launcher}</div>${close("auction","Close Auction House")}</div>
  <div class="flow attach">${btn("tab","Browse","browse","",pressed(s.tab==="browse"))}${btn("tab","SellThat","st","",pressed(s.tab==="st"))}${small("reparent","Change host")}</div>
  ${s.tab==="st"?`${s.strip?`<div class="strip"><span>Prices last checked 4 min ago</span>${small("scan","Refresh sample")}${close("strip","Dismiss reminder")}</div>`:""}${report(layout)}`:'<p class="attach">Browse · game-owned controls stay inert.</p>'}
 </div>`
}
function frame(v){
 const active=topic==="merchant"?merchant(v):topic==="auction"?auction(v):report(v)
 return `<div class="sample" data-v="${v}">${design==="compare"?`<strong>${layouts[v]}</strong>`:""}${active}</div>`
}
function current(){
 return ["report","merchant","auction"].includes(topic)&&["sell","buy"].includes(s.page)
}
function setup(){
 const data=names[topic]
 $("eyebrow").textContent="Fictional sample · "+data[1]
 $("title").textContent=data[2]
 $("brief").textContent=data[3]
 $("try").textContent="Try "+data[0]
 $("check").textContent=data[4]
 $("topics").innerHTML=Object.entries(names).map(([key,[name]])=>`<button data-topic="${key}" aria-current="${key===topic}">${name}</button>`).join("")
 $("extra").innerHTML=topic==="merchant"&&!s.closed.vendor?(s.question?"":btn("warn","Show question"))+btn("preview","Ask for preview"):
   topic==="recovery"?btn("missing","Remove helper")+btn("older","Load older provider"):topic==="report"?btn("protected","Inspect protected stack"):""
 $("variants").hidden=!["report","merchant","auction"].includes(topic)
 all("[data-design]").forEach(b=>b.setAttribute("aria-pressed",b.dataset.design===design))
 $("fault").disabled=topic==="checklist"
 $("fault").value=s.source
 $("count").disabled=!["report","merchant","auction"].includes(topic)
 $("rescan").disabled=!current()||s.source!=="ready"||s.closed[topic]||s.closed.vendor&&topic==="merchant"||(s.tab!=="st"||s.closed.house)&&topic==="auction"||!!s.move
 $("remove").disabled=$("rescan").disabled||!s.view||!items().some(r=>r.id===s.selected)
 const stage=$("stage")
 stage.className=[$("scene").value,$("short").checked?"short":"",$("clear").checked?"glass":""].join(" ")
 stage.style.setProperty("--scale",parseInt($("scale").value)/100)
 stage.style.setProperty("--width",$("width").value+"px")
 stage.style.setProperty("--text",parseInt($("ink").value)/100)
 stage.style.setProperty("--icon",parseInt($("icons").value)/100)
 $("screen").className=[design==="compare"?"multi":"",$("icons").value==="0%"?"no-icons":"",$("clear").checked?"low":"",topic].join(" ")
 history.replaceState(null,"","#"+topic+"/"+design)
}
function capture(){
 for(const panel of all(".sample"))for(const el of all("[data-scroll]",panel)){
  if(!el.offsetWidth)continue
  const first=all(".entry",el).find(b=>b.getBoundingClientRect().bottom>el.getBoundingClientRect().top+3)
  if(!anchor[panel.dataset.v])anchor[panel.dataset.v]={}
  anchor[panel.dataset.v][el.dataset.scroll]={y:el.scrollTop,x:el.scrollLeft,first:first?.dataset.row,offset:first?first.getBoundingClientRect().top-el.getBoundingClientRect().top:0}
 }
}
function paint({v,focus,show,top=false,reset=false}={}){
 if(!reset)capture()
 const prev=document.activeElement
 const cursor=prev?.selectionStart
 const inside=prev?.closest(".sample")
 const key=inside&&prev.dataset
 const query=key?.field?`[data-field="${key.field}"]`:key?.do?`[data-do="${key.do}"][data-id="${key.id}"]`:key?.pick?`[data-pick="${key.pick}"]`:null
 setup()
 const variants=design==="compare"?["a","b","c"]:[design]
 $("screen").innerHTML=variants.map(frame).join("")
 const target=v||inside?.dataset.v||variants[0]
 for(const panel of all(".sample")){
  const saved=anchor[panel.dataset.v]||anchor[v]||Object.values(anchor)[0]||{}
  if(!top)for(const el of all("[data-scroll]",panel)){
   const record=saved[el.dataset.scroll]
   if(!record)continue
   el.scrollTop=record.y
   el.scrollLeft=record.x
   const first=panel.querySelector(`[data-row="${record.first}"]`)
   if(first&&el.dataset.scroll==="items")el.scrollTop+=first.getBoundingClientRect().top-el.getBoundingClientRect().top-record.offset
  }
  const desired=focus===undefined?query:focus
  if(desired&&panel.dataset.v===target){
   const el=panel.querySelector(desired)
   if(el&&!el.disabled){
    el.focus({preventScroll:true})
    if(el.matches("input")&&cursor!=null)el.setSelectionRange(cursor,cursor)
   }
  }
  if(show){
   const el=panel.querySelector(show)
   if(el)reveal(el)
  }
 }
 if(!document.activeElement.closest(".sample")&&inside){
  const fallback=document.querySelector(`[data-v="${target}"] .head button:not([disabled])`)||document.querySelector("#screen button")
  fallback?.focus({preventScroll:true})
 }
 const a=document.activeElement
 if(a.closest(".sample")&&!a.matches("input"))reveal(a)
 events()
}
function reveal(el){
 for(let parent=el.parentElement;parent&&parent.id!=="screen";parent=parent.parentElement){
  if(!parent.hasAttribute("data-scroll"))continue
  const b=el.getBoundingClientRect(),p=parent.getBoundingClientRect()
  if(b.top<p.top+5||b.height>=p.height-10)parent.scrollTop+=b.top-p.top-5
  else if(b.bottom>p.bottom-5)parent.scrollTop+=b.bottom-p.bottom+5
  if(b.left<p.left+5)parent.scrollLeft+=b.left-p.left-5
  else if(b.right>p.right-5)parent.scrollLeft+=b.right-p.right+5
 }
}
const item=()=>`[data-do="inspect"][data-id="${s.selected}"]`
const viewDetail='[data-do="back"]'
function locate(){
 const i=filtered(items()).findIndex(r=>r.id===s.selected)
 s.batch=i<0?0:Math.floor(i/perPage)
}
function changeTopic(next){
 s.move=null
 if(topic==="merchant")s.question=false
 topic=next
 if(["report","merchant","auction"].includes(topic))design=s.design||design
 else{s.design=s.design||design;design="a"}
 anchor={}
 events(names[topic][0]+" · "+names[topic][1])
 paint({reset:true})
}
function run(act,id="",v){
 let focus,show,top=false,msg,call=false
 if(act==="inspect"){
  s.selected=+id;s.view=true;locate()
  msg="Inspect stack #"+id
  call=true;focus=viewDetail;show=".detail"
 }else if(act==="back"){
  s.view=false;focus=show=item()
  msg="Returned to stack #"+s.selected
 }else if(act==="dismiss"){s.selected=null;s.view=false;focus='[data-field="search"]'}
 else if(act==="batch"){
  const last=Math.max(0,Math.ceil(filtered(items()).length/perPage)-1)
  s.batch={first:0,last,next:Math.min(last,s.batch+1),prev:Math.max(0,s.batch-1)}[id]
  s.view=false;top=true;focus=show='[data-do="inspect"]'
  msg="Page "+(s.batch+1)
 }else if(act==="search"){s.q=id;locate()}
 else if(act==="clear"){s.quality="all";s.q="";locate();focus='[data-field="search"]';show=s.view?item():focus}
 else if(act==="order"||act==="quality"){s[act]=id;locate();show=s.view?item():null}
 else if(act==="load"||act==="count"){
  if(act==="load")$("count").value="24"
  s.gone.clear();s.selected=items().length?1:null;s.view=!!s.selected
  s.q="";s.batch=0;s.quality="all";top=true
 }else if(act==="page"){s.page=id;msg=title(id);top=true;focus=document.querySelector("[data-pick=page]")?.offsetWidth?'[data-pick="page"]':'[data-do="page"][data-id="'+id+'"]'}
 else if(act==="refresh"||act==="rescan"||act==="scan"){
  s.rescans++;s.source="ready";locate();call=true
  msg="Refreshed sample · "+items().length+" stacks"
  if(s.view)show=".detail"
 }else if(act==="remove"){
  s.gone.add(s.selected);msg="Removed stack #"+s.selected+" · no replacement chosen";show='[data-do="dismiss"]'
 }else if(act==="protected"){
  s.page="sell";s.quality="all";s.q="";s.source="ready";s.closed.report=false;s.move=null
  const r=items().find(r=>r.locked)
  if(!r){events("No protected stack remains. Load a new set or reset the examples.");return}
  return run("inspect",r.id,v)
 }else if(act==="retry"){s.source="ready";msg="Source available · unfinished edits kept";call=true}
 else if(act==="fault"||act==="missing"||act==="older"){
  s.source=act==="fault"?id:act
  show=".notice";msg="Report source · "+s.source
 }else if(act==="history"){s.history=!s.history;focus=show=s.history?"textarea":'[data-field="note"]'}
 else if(act==="recover")return changeTopic("recovery")
 else if(act==="scope"){s.scope=id}
 else if(act==="range"){s.range=+id;if(s.day<21-s.range)s.day=20}
 else if(act==="series"){
  if(s[id]&&!(id==="auction"?s.vendor:s.auction)){events("Keep one series visible to compare dates.");return}
  s[id]=!s[id]
 }else if(act==="date"){
  s.day=+id
  msg="Dec "+id+" · "+(daily(s.day).net==null?"No record":daily(s.day).net+" copper net")
  call=true
  const chart=document.activeElement.matches(".barbtn")
  focus=(chart?".barbtn":".day")+`[data-id="${id}"]`
  show=chart?".day[aria-pressed=true]":".barbtn[aria-pressed=true]"
 }else if(["advance","unknown","cancel"].includes(act)){
  const field=id==="run"?"step":"checked"
  if(act==="cancel"){s.paused[id]=s[id];s[id]="cancelled"}
  else if(act==="unknown")s[id]=s[id]==="unknown"?"running":"unknown"
  else if(s[id]==="cancelled")s[id]=s.paused[id]
  else{s[field]=(s[field]+1)%13;if(s[field]===12)s[id]="running"}
  s.outcome="";call=true
  msg=(id==="run"?"Practice":"Price checks")+" · "+s[field]+" checked"
  focus=show='[data-do="advance"]'
 }else if(act==="segment"){s.outcome=id;msg="Practice · selected "+id.split("-")[0]}
 else if(act==="side"){s.dock=s.dock==="left"?"right":"left";msg="Requested "+s.dock+" dock"}
 else if(act==="kt"||act==="manual"||act==="shortVendor"){
  const mode=act==="kt"?"partner":act;s[mode]=!s[mode]
  if(act==="kt")msg=s.partner?"KeepThat opened":"KeepThat closed · merchant still open"
  if(act==="manual")msg=s.manual?"Kept KeepThat on the left":"Returned KeepThat to automatic placement"
  if(act==="shortVendor")msg=s.shortVendor?"Short merchant · both companions capped":"Merchant size restored"
  if(act==="kt"&&!s.partner&&s.sellers==="kt"){
   s.sellers="merchant"
   focus='[data-do="vendor"]'
  }
 }else if(act==="showOwner"){
  if(s.question&&id!=="merchant"){events("Finish or cancel the sample decision first.");return}
  s.sellers=id
  msg="Showing "+({kt:"KeepThat",st:"SellThat",merchant:"Merchant"})[id]
 }else if(act==="warn"){
  if(s.question||s.closed.vendor)return
  s.sellers="merchant";s.question=true;focus=show='[data-do="decline"]';msg="Sample decision active · no purchase available"
 }else if(act==="decline"||act==="answer"){
  if(!s.question)return
  s.question=false;focus=show='[data-do="warn"]'
  msg=act==="decline"?"Cancelled · no purchase":"Previewed one bundle · no purchase";call=true
 }else if(act==="preview"){events(s.question?"Preview deferred while the sample decision is open.":"Preview · low ammo warning");return}
 else if(act==="vendor"){s.question=false;s.closed.vendor=true;focus='[data-do="open"]';msg="Merchant closed · both companions released"}
 else if(act==="auction"){s.closed.house=true;focus='[data-do="open"]';msg="Auction House closed · tab detached"}
 else if(act==="strip"){s.strip=false;msg="Dismissed for this visit"}
 else if(act==="tab"){s.tab=id}
 else if(act==="reparent"){s.attached=s.attached==="main"?"alternate":"main";msg="Reattached once to "+s.attached+" host"}
 else if(act==="launch"){s.tab="st";s.closed.auction=false;msg="Returned to the SellThat tab"}
 else if(act==="move"){s.move={...s.pos};focus='[data-do="nudge"]';top=true}
 else if(act==="nudge"){
  const field=+id===0||+id===3?"x":"y",dir=+id<2?-1:1
  s.move[field]=Math.max(-16,Math.min(16,s.move[field]+dir*8))
 }else if(act==="zero"){s.move={x:0,y:0}}
 else if(act==="save"||act==="discard"){
  if(act==="save"){s.pos=s.move;call=true}
  s.move=null;focus='[data-do="move"]'
  msg=act==="save"?"Saved practice position":"Move cancelled · previous position restored"
 }else if(act==="close"){
  s.move=null;s.closed[topic]=true;focus='[data-do="open"]'
  msg=topic==="merchant"?"SellThat closed · merchant still open":topic==="auction"?"SellThat closed · Auction House still open":names[topic][0]+" view closed"
 }else if(act==="open"){
  if(topic==="merchant")s.closed.vendor=false
  if(topic==="auction"&&s.closed.house){s.closed.house=false;s.strip=true;s.visit++;s.tab="st"}
  s.closed[topic]=false;focus='[data-do="close"]';msg=names[topic][0]+" view reopened"
 }else return
 events(msg,call)
 paint({v,focus,show,top})
}
function start(){
 const [route,layout]=location.hash.slice(1).split("/")
 topic=Object.hasOwn(names,route)?route:"report"
 design=Object.hasOwn(layouts,layout)||layout==="compare"?layout:"auto"
 if(!["report","merchant","auction"].includes(topic))design="a"
 init()
 paint({reset:true})
}
document.addEventListener("click",e=>{
 const b=e.target.closest("button")
 if(!b||b.disabled||b.getAttribute("aria-disabled")==="true")return
 const v=b.closest(".sample")?.dataset.v
 if(b.dataset.topic){changeTopic(b.dataset.topic);document.querySelector("[data-topic="+topic+"]").focus({preventScroll:true});return}
 if(b.dataset.design){
  design=b.dataset.design;s.design=design
  paint({show:current()&&s.view?viewDetail:null})
 }else if(b.id==="reset")start()
 else if(b.dataset.do==="launch"&&e.detail&&moving){moving=null}
 else run(b.dataset.do||b.id,b.dataset.id,v)
})
document.addEventListener("input",e=>{
 const {field}=e.target.dataset
 if(field==="note")s.note=e.target.value
 if(field==="search")run(field,e.target.value,e.target.closest(".sample").dataset.v)
})
document.addEventListener("change",e=>{
 const f=e.target
 if(f.dataset.pick||f.id==="count"||f.id==="fault")run(f.dataset.pick||f.id,f.value,f.closest(".sample")?.dataset.v)
 else if(f.id)paint()
})
document.addEventListener("focusin",e=>{
 const f=e.target
 $("focus").textContent="Focus · "+(f.getAttribute("aria-label")||f.dataset.do||f.id||f.textContent.slice(0,36))
})
document.addEventListener("keydown",e=>{
 const b=e.target
 const v=b.closest(".sample")?.dataset.v
 if(!v)return
 if(b.matches(".map")&&e.key.startsWith("Arrow")){
  e.preventDefault()
  s.angle+=e.key==="ArrowLeft"||e.key==="ArrowUp"?-15:15
  paint({v,focus:".map"})
 }else if(e.key==="Escape"){
  e.preventDefault()
  if(s.move)run("discard","",v)
  else if(topic==="merchant"&&s.question)run("decline","",v)
  else if(topic==="recovery"&&s.history)run("history","",v)
  else if(topic==="merchant"&&(b.closest(".companion")||b.dataset.do==="showOwner"&&s.sellers==="kt"))run("kt","",v)
  else if(topic==="merchant"&&(b.closest(".native")||b.dataset.do==="showOwner"&&s.sellers==="merchant"))run("vendor","",v)
  else if(topic==="auction"&&!b.closest(".shell"))run("auction","",v)
  else if(b.closest(".sample").querySelector(".detail")?.offsetWidth)run("back","",v)
  else if(!s.closed[topic])run("close","",v)
 }
})
document.addEventListener("pointerdown",e=>{
 if(!e.target.matches(".map"))return
 moving=null
 e.target.setPointerCapture(e.pointerId)
})
document.addEventListener("pointermove",e=>{
 const b=e.target
 if(!b.matches(".map")||!b.hasPointerCapture(e.pointerId)||!e.buttons)return
 const r=b.parentElement.getBoundingClientRect()
 const angle=Math.atan2(e.clientY-r.y-r.height/2,e.clientX-r.x-r.width/2)
 s.angle=angle*180/Math.PI
 moving=true
 for(const map of all(".map")){
  map.style.left=(50+44*Math.cos(angle))+"%"
  map.style.top=(50+44*Math.sin(angle))+"%"
 }
})
window.addEventListener("hashchange",start)
start()
