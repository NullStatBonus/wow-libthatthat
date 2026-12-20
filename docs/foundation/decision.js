// Offline review only. Each tab owns a fresh fictional host and one question at a time.
const $=id=>document.getElementById(id)
const topics={
 item:["Item exception","Buy once or remember this item?","Compare how Don’t Do That separates one purchase from a lasting exception. All three views answer the same question.","Try the exception, then simulate a failed purchase. The exception still applies to this character. Replay with a price change before answering.","UX36 · Native purchase boundary. Only the host can authorize a purchase or change an exception."],
 route:["Vendor choice","Which vendor should I visit?","Closest Vendor found a nearby shop and one on the current map. Compare alternatives, then try the single destination.","Choose the other destination, cancel, then request directions again. Check the named target before confirming.","UX18 · One waypoint per accepted request. CV owns route changes. A different destination grants no purchasing permission."],
 quote:["Merchant","Check the price before buying","Three bundles requested. Authorize one at a time. The merchant, stock and exact cost must still match.","Change the price or close the shop. Try a late answer. Reopen, accept one bundle, then wait for an observed result.","UX37 · Native purchase boundary. The merchant and purchase callbacks stay with the host. All amounts are fictional."],
 log:["Clear log","Clear only the requested history","Test a command and a Settings action. Each one names the exact scope before any destructive step.","Queue another addon while this question is open. Dismiss the first, then replay its answer. The second request stays intact.","UX18–19 · Only the named host’s diagnostic records can be cleared. No shortcut clears a second history."],
 trainer:["Trainer","Explain a warning without taking over","Pin the reason for a training warning. Filter or reuse the native row while its explanation or question is open.","Start a sample with a pinned explanation. Close the sample, then test disabling the row and closing the trainer. Inspect the separate talent reset warning.","UX20, 36, 40 · Blizzard owns the reset and trainer controls. Filtering, purchases and protected input stay native."],
 notices:["Notices","A decision always comes first","Start a sample. Deliver a warning and a question. Test a stack of five independent owners with and without sound.","Repeat the same event and compare the cue count. Pin the warning. Advance the clock past expiry while another request waits.","UX20–21 · Cue counts are illustrative. No sound plays. A muted warning cannot silence a required decision."],
 bags:["Bag marks","Protection comes before price","Inspect a bag slot. Hold Shift without moving, or use the details button. Switch owners and items while waiting for a reply.","Delay a price update, select the other item and deliver the old result. A separate tint sample leaves the bag unchanged.","UX25 · The host supplies cached facts. Native counts, tooltip redraw and provider layering require in-game verification."],
 recovery:["Recovery","Keep a useful way back","Break one presentation helper at a time. Preserve the draft, redacted history, warnings and safe next step.","Edit the sample draft before a failure. Try an older provider. Restore the helper and retry. No action can run through the failed view.","UX31–35 · A safe local response and read-only data remain available. No second settings page, legacy editor or duplicate notice."]
}
const variants={a:"A · Secondary action",b:"B · Separate follow-up",c:"C · Explicit choices"}
const hosts={item:"Don’t Do That",route:"Closest Vendor",quote:"Closest Vendor",log:"Don’t Do That",cvlog:"Closest Vendor",trainer:"Don’t Do That"}
const providers=["Blizzard bags","Blizzard bank","Bagnon","Baganator","EllesmereUI"]
const paths={settings:"ST · Settings",copy:"KT · Copy",ddt:"DDT · Copy",history:"ST · History",list:"CT · Tracker",notice:"DDT · Notice",preview:"CV · Preview"}
const faults={ready:"Ready",missing:"Missing helper",failed:"Render failed",older:"Older provider"}
const $labels={
 en:["Arcanite Bar","Buy once","Always allow","Review exception","Cancel","Back","Use selection","Go to Northshire","Go to Goldshire","Other destination","Keep · Blacksmithing","Excluded from sale","This character skips future warnings for this item, even if this purchase fails. A large price increase can still trigger a warning.","Frost Nova · Rank 2","Clear log","Buy one bundle","Learn once"],
 de:["Arkanitbarren für die Schmiedekunst","Einmal kaufen","Immer erlauben","Ausnahme überprüfen","Abbrechen","Zurück","Auswahl bestätigen","Nach Nordhain","Nach Goldhain","Anderes Ziel","Behalten · Schmiedekunst","Vom Verkauf ausgeschlossen","Für diesen Charakter entfällt die Warnung bei weiteren Käufen dieses Gegenstands, auch wenn der jetzige Kauf fehlschlägt. Bei einer deutlichen Preiserhöhung kann erneut eine Warnung erscheinen.","Frostnova · Rang 2","Protokoll löschen","Ein Bündel kaufen","Einmal erlernen"],
 ru:["Арканитовый слиток для кузнечного дела","Купить один раз","Всегда разрешать","Проверить исключение","Отмена","Назад","Подтвердить выбор","В Североземье","В Златоземье","Другой пункт","Сохранить · Кузнечное дело","Исключено из продажи","Этот персонаж больше не получит предупреждений о покупке предмета, даже если текущая покупка не удастся. Значительный рост цены может снова вызвать предупреждение.","Кольцо льда · Уровень 2","Очистить журнал","Купить одну связку","Изучить один раз"],
 zh:["锻造专业所需的奥金锭","仅购买这一次","始终允许购买","查看例外规则","取消","返回","确认选择","前往北郡","前往闪金镇","其他目的地","保留 · 锻造","已排除出售","即使此次购买失败，当前角色以后购买这件物品时也将跳过警告。价格大幅上涨时仍可能再次出现警告。","冰霜新星 · 等级 2","清空诊断日志","购买一捆","仅学习一次"]
}
const t=index=>$labels[$("language").value][index]
const esc=v=>String(v).replaceAll("&","&amp;").replaceAll('"',"&quot;").replaceAll("<","&lt;").replaceAll(">","&gt;")
const button=(id,text,cls="",attrs="")=>`<button data-do="${id}" class="${cls}" ${attrs}>${text}</button>`
const quiet=(id,label)=>button(id,label,"secondary")
const primary=(id,label)=>button(id,label,"primary")
const toggle=(id,text,on)=>button(id,text,"",`aria-pressed="${!!on}"`)
const pick=(key,label,list)=>`<label>${label} <select data-pick="${key}">${Object.entries(list).map(([v,n])=>`<option value="${v}" ${s[key]==v?"selected":""}>${n}</option>`).join("")}</select></label>`
const close=(id,label)=>button(id,"×","square close",`aria-label="${label}" title="${label}"`)
const explanation=(heading,text)=>`<div class="notice"><b>${heading}</b><p>${text}</p></div>`
const more=()=>!$("long").checked?"":`<p>Review the requested action and its exact scope. If the source, character, price or quantity changes, the host must discard this request. Closing this view cannot approve another request.</p><p>Check the reason even when the sound is muted. If anything looks unfamiliar, cancel and review the current information before starting again. A later request needs its own answer.</p>`
function art(type){
 const paths={
  bar:['#69d1c5','<path d="M5 29 24 10 39 12 44 21 23 40 5 37Z"/><path d="M5 29 24 10 39 12 19 31Z" fill="#fff7"/><path d="M19 31 39 12 44 21 23 40Z" fill="#0004"/>'],
  leaf:['#91ce6f','<path d="M6 27Q8 7 41 4Q36 37 14 32L7 42 4 40Z"/><path d="M11 30 33 11 16 30Z" fill="#fff9"/>'],
  frost:['#92d5ff','<path d="M24 3V45M6 14 42 34M6 34 42 14M13 9 24 16 35 9M13 39 24 32 35 39M7 23 16 19 15 9M41 25 32 29 33 39" stroke="currentColor" stroke-width="3"/>'],
  map:['#ffcf7c','<path d="M24 41Q10 24 10 18A14 14 0 1 1 38 18Q38 24 24 41"/><circle cx="24" cy="18" r="7" fill="#3a3024"/>'],
  book:['#eeb981','<path d="M8 7H39V41H8Z"/><path d="M14 8V40M19 16H34M19 22H30" stroke="#563821" stroke-width="3"/>'],
  arrow:['#ffdd97','<path d="M4 33 28 9 37 11 43 20 20 44 17 36Z"/><path d="M20 29 36 12 43 20 24 38Z" fill="#0005"/>']
 }
 const [color,path]=paths[type]
 return `<svg class="art" viewBox="0 0 48 48" style="color:${color}" fill="currentColor" aria-hidden="true"><rect width="48" height="48" rx="6" fill="#111a22"/><rect x=".75" y=".75" width="46.5" height="46.5" rx="6" fill="currentColor" fill-opacity=".13" stroke="currentColor" stroke-opacity=".66"/>${path}</svg>`
}
const subject=(icon,title,subtitle)=>`<div class="subject">${art(icon)}<div><h3>${title}</h3><small>${subtitle}</small></div></div>`
function amount(copper,label="Total cost"){
 const n=[Math.floor(copper/10000),Math.floor(copper/100)%100,copper%100]
 return `<div class="amount"><b>${label}</b><span class="currency" aria-label="${n[0]}g ${n[1]}s ${n[2]}c">${n.map(v=>`<i>${v}</i>`).join("")}</span></div>`
}
function frame(name,subtitle,body,foot="",dismiss="",attrs="",total=""){
 return `<div class="demo" data-skin="b" ${attrs}><div class="head"><h2>${name}</h2><small>${subtitle}</small>${dismiss}</div><div class="pane" tabindex="0" role="region" aria-label="${name} details">${body}</div>${total}${foot?`<div class="foot">${foot}</div>`:""}</div>`
}
let topic,design,s,shift=false
function record(message){
 s.events.unshift(message)
 $("activity").textContent=message
}
function request(kind){
 if(s.logs[kind]===0){
  record("No records to clear · no question opened")
  return
 }
 if(s.active?.kind===kind||s.wait?.kind===kind||s.pending?.kind===kind){
  record("Duplicate request ignored · no second question")
  return
 }
 if(s.wait){
  record("Queue full. Finish both requests before asking again.")
  return
 }
 const q={id:++s.serial,kind,price:s.price,profile:s.profile,target:s.target}
 if(s.active){
  s.wait=q
  record(`Deferred #${q.id} · ${hosts[kind]} waits for #${s.active.id}`)
 }else{
  s.active=q
  s.sample=false
  record(`#${q.id} · ${hosts[kind]} asks once. Cancel is the safe exit.`)
 }
}
function settle(message,answer=""){
 const q=s.active
 if(!q)return
 s.settled++
 s.last=q.id
 if(answer){
  s.calls++
  if(["item","quote","trainer"].includes(q.kind)){
   s.pending=q
   if(answer==="alternate")s.exception=true
   message=(s.exception?"Character exception remembered. ":"")+"Awaiting host result. No purchase confirmed."
  }else if(q.kind==="route")message="Sample waypoint requested · "+(answer==="alternate"?"Goldshire":"Northshire")
  else{
   s.logs[q.kind]=0
   message=hosts[q.kind]+" sample log cleared. Other records preserved."
  }
 }
 s.result=message
 s.active=s.wait
 s.deferred=!!s.active
 s.wait=null
 s.review=false
 s.choice=""
 s.race=false
 record(`#${q.id} · ${message}${s.active?" Now showing deferred #"+s.active.id:""}`)
}
function expire(message,affected=topic){
 if(s.active?.kind===affected)settle(message)
}
function reset(){
 s={serial:0,settled:0,calls:0,cues:0,events:[],logs:{log:18,cvlog:7},profile:"Leveling",target:0,
    price:topic==="quote"?500:12400,stock:true,shop:true,spell:true,open:true,
    notices:[],time:0,order:"kt",provider:"0",tint:65,epoch:0,prices:["50s","10c"],path:"settings",fault:"ready",draft:"12g 40s",source:"log"}
 if(["item","route","log","quote"].includes(topic))request(topic)
 else record("Fictional "+topics[topic][0].toLowerCase()+" · no live actions")
}
function question(v){
 const q=s.active,kind=q.kind
 if(s.deferred){
  const detail=s.logs[kind]!==undefined?s.logs[kind]+" diagnostic records · "+hosts[kind]:"Separate request · "+hosts[kind]
  return frame(hosts[kind],"Request "+q.id,subject("book","Another request is waiting",detail)+primary("next","Review next request")+explanation("Previous request",s.result),button("cancel",t(4)),close("cancel",t(4)),`data-request="${q.id}"`)
 }
 const item=kind==="item",route=kind==="route",third=item||route&&!s.single
 let body,action,alternative,next,explain
 if(item){
  action=t(1)
  alternative=t(2)
  next=t(3)
  explain=t(12)
  body=subject(s.target?"leaf":"bar",s.target?"Peacebloom":t(0),`Buy 1 · ${s.profile} · over your 1g limit`)+explanation("Always allow · buy now and remember",explain)
 }else if(route){
  action=t(7)
  alternative=t(8)
  next=t(9)
  explain="Replace the current waypoint with the closest vendor by distance."
  body=subject("map","Replace the Lakeshire waypoint?","Northshire · current map · 320 yd")+(!s.single?`<div class="amount"><b>Goldshire</b><span>Nearest by distance · 210 yd</span></div>`:"")+explanation("Directions only","Replaces your saved waypoint. No fare or purchase.")
 }else if(kind==="quote"){
  action=t(15)
  body=subject("arrow","Buy 200 Sharp Arrows?","1 bundle of 200 · 3 requested · Kaja")+explanation("This bundle only","Two more bundles need separate approval. The merchant must still have stock.")
 }else if(kind==="trainer"){
  action=t(16)
  body=subject("frost",s.target?"Ice Barrier · Rank 1":t(13),"Learn one rank · Mage trainer")+explanation("Optional upgrade",s.target?"A defensive shield for solo fights.":"Improves damage. The root duration stays the same.")
 }else{
  action=t(14)
  body=subject("book","Clear diagnostic history?",s.logs[kind]+" records · "+hosts[kind])+explanation("This cannot be undone","Only this addon’s diagnostic log will be removed. Settings, profiles and sales history stay intact.")
 }
 const cancel=button("cancel",t(4)),normal=primary("accept",action)
 let foot=cancel+normal
 body+=more()
 if(third&&v==="a")foot=cancel+quiet("alternate",alternative)+normal
 if(third&&v==="b"){
  if(s.review){
   body=subject(item?(s.target?"leaf":"bar"):"map",item?"Buy and remember this item?":"Replace the Lakeshire waypoint?",item?`1 × ${s.target?"Peacebloom":t(0)} · this character`:"Goldshire · 210 yd")+explanation(alternative,explain)+more()
   foot=cancel+quiet("back",t(5))+primary("alternate",alternative)
  }else foot=cancel+quiet("review",next+" ›")+normal
 }
 if(third&&v==="c"){
  const option=(id,title,desc)=>button(id,`<i aria-hidden="true">${s.choice===id?"◉":"○"}</i><span>${title}<small>${desc}</small></span>`,"option",`aria-pressed="${s.choice===id}"`)
  body+=`<div class="cards">${option("once",action,item?"Ask again next time":"Current map · 320 yd")}${option("lasting",alternative,item?"Buy now and remember this item":"Closest vendor · 210 yd")}</div>`
  foot=cancel+button("confirm",t(6),"primary",s.choice?"":"disabled")
 }
 if(s.wait)body+=`<p class="mint">Waiting · ${hosts[s.wait.kind]} #${s.wait.id}</p>`
 if(s.pending)body+=`<p class="mint">Awaiting host result · ${hosts[s.pending.kind]} #${s.pending.id}</p>`
 if(topic==="notices")body+=`<p>${s.notices.length} notices held clear of this question.</p>`
 const lasting=item&&(v==="b"&&s.review||v==="c"&&s.choice==="lasting")
 const total=item||kind==="quote"?amount(q.price,lasting?"Saved even on failure":"Total cost"):kind==="trainer"?amount(1800):""
 return frame(hosts[kind],`Request ${q.id}`,body,foot,close("cancel",t(4)),`role="group" aria-label="${hosts[kind]} request ${q.id}" data-request="${q.id}"`,total)
}
function outcome(){
 const pending=s.pending
 const blocked=topic==="quote"&&(!s.shop||!s.stock)
 const kind=pending?.kind||(topic==="log"&&s.source==="cvlog"?"cvlog":topic)
 let body=explanation(pending?"Waiting for confirmation":"Decision closed",pending?"Awaiting host result. No purchase confirmed.":s.result)
 if(pending)body+=`<p>Request #${pending.id} · ${pending.kind==="trainer"?(pending.target?"Ice Barrier · Rank 1":t(13)):pending.kind==="quote"?"200 Sharp Arrows":pending.target?"Peacebloom":t(0)}</p>`+amount(pending.kind==="trainer"?1800:pending.price)
 if(s.exception)body+=`<p class="gold">Character exception active · no additional purchase authorized.</p>`
 if(topic==="log")body+=`<p>DDT · ${s.logs.log} records &nbsp; / &nbsp; CV · ${s.logs.cvlog} records</p>`
 if(blocked&&!pending)body+=`<p>${s.shop?"Out of stock. Restock to continue.":"Merchant closed. Reopen to check the latest price."}</p>`
 const foot=pending?quiet("refused","Simulate refusal")+primary("observed","Observe success"):blocked?primary("reopen","Reopen and restock"):!s.logs[kind]&&topic==="log"?primary("seed","Load sample records"):primary("ask",s.exception?"New example":"Ask again")
 return frame(hosts[kind],"Sample",body,foot)
}
function controls(){
 const fault=pick("fault","Condition",faults)
 if(topic==="recovery")return pick("path","Surface",paths)+fault
 if(topic==="bags")return pick("provider","Provider",providers)+pick("order","Load order",{kt:"KT → ST",st:"ST → KT"})+toggle("exclude","Show exclusion",!s.priceOnly)+button("delay","Delay reply")+button("reply","Deliver reply","",s.reply?"":"disabled")
 let items=""
 if(topic==="item"||topic==="quote")items=button("price","Change price")+button("profile","Switch profile")+(topic==="item"?button("swap","Change item"):button("stock","Lose stock")+button("merchant","Close shop"))+(s.active?.kind===topic?toggle("race","Price changes on accept",s.race):"")
 if(topic==="route")items=button("single","One destination","",`aria-pressed="${!!s.single}" ${s.active&&s.active.kind!=="route"?"disabled":""}`)
 if(topic==="log")items=pick("source","Open via",{log:"/ddt log clear",settings:"DDT Settings",cvlog:"/cvn log clear"})
 if(topic==="trainer")items=(s.open?toggle("filter","Hide optional spells",s.filtered)+toggle("disable","Disable row",!s.spell)+button("reuse","Reuse row")+button("resetWarn","Reset warning"):"")+button("trainer",s.open?"Close trainer":"Open trainer")
 if(topic==="notices")items=button("sample","Start sample")+button("live","Deliver warning")+button("ask","Ask to train")+toggle("mute","Mute",s.mute)+button("stack","Five owners")+button("tick","Advance 5s")
 else items+=button("queue","Queue another addon","",!s.active||s.wait||!s.logs[peer()]?"disabled":"")
 return items+button("expire","Expire request","",s.active?"":"disabled")+button("late","Replay old answer","",s.last?"":"disabled")
}
const peer=()=>hosts[s.active.kind]==="Closest Vendor"?"log":"cvlog"
function trainer(){
 if(s.resetWarn)return frame("Blizzard · Native boundary","Talent reset",subject("book","Reset all mage talents?","Trainer warning · read only")+amount(10000)+explanation("Only the game can approve this reset","The warning adds context without creating a second confirmation."),button("dismiss","Dismiss warning")+button("native","Reset in game only","","disabled"))
 if(!s.open)return frame("Mage trainer","Closed","Trainer closed. Explanations and row bindings released.",primary("trainer","Open trainer"))
 const row=`<div class="item">${art("frost")}<div><b>${s.target?"Ice Barrier · Rank 1":t(13)}</b><small>${s.spell?"Optional · 18s":"Disabled · rank unavailable"}</small></div>${toggle("pin",s.pin?"Unpin":"Explain",s.pin)}</div>`
 const pinned=explanation("Pinned · "+(s.target?"Ice Barrier":t(13)),s.target?"A defensive shield. Learn it if you plan to fight alone.":"The root lasts just as long at Rank 1. Save 18s if you use Frost Nova for control.")+more()
 let body=s.filtered?`<p>No spells match. Optional spells are hidden.</p>${quiet("filter","Clear filter")}`:row+(s.pin?pinned:"")
 if(s.sample)body+=`<div class="signal"><div><b>Sample · Optional</b><p>Keep your gold for the next rank.</p></div>${close("stop","End sample")}</div>`
 if(s.result)body+=`<p class="mint">${s.result}</p>`
 const foot=quiet(s.sample?"stop":"sample",s.sample?"End sample":"Preview warning")+button("ask","Review training","primary",s.filtered||!s.spell?"disabled":"")
 return frame("Mage trainer","Native rows",body,foot,close("trainer","Close trainer"))
}
const messages={
 DDT:["Optional · Frost Nova","Rank 1 already roots enemies for as long."],
 KT:["Keep · Arcanite Bar","20 in bags for Blacksmithing."],
 CV:["Low ammo","200 arrows left. Visit a vendor."],
 ST:["Excluded from sale","20 Arcanite Bars are protected."],
 CT:["Plan paused","Three checks remain."]
}
function deliver(owners){
 s.sample=false
 let count=0
 for(const id of owners){
  if(s.notices.some(n=>n.id===id))continue
  s.notices.push({id,expires:s.time+5})
  count++
 }
 if(!s.mute&&!s.active&&!s.pending)s.cues+=count
 record(count?count+" distinct notices · "+(s.active||s.pending?"held silently behind decision":s.mute?"muted":"one cue each"):"Repeated event coalesced · no new cues or timeout")
}
function notices(){
 let body=`<div class="pairing"><b class="mint">${s.mute?"Muted":"Sound enabled"}</b><span>· ${s.time}s · ${s.notices.length} active</span></div>`
 if(s.sample)body+=`<div class="signal"><div><b>Sample · KeepThat</b><p>Arcanite Bar added to your bags.</p></div>${close("stop","End sample")}</div>`
 if(!s.sample&&!s.notices.length)body+=`<p>No notices. Try a sample, then deliver a trainer warning.</p>`
 for(const {id} of s.notices){
  const [title,detail]=messages[id]
  body+=`<div class="signal ${id==="DDT"?"warn":""}" data-owner="${id}"><div><b>${id} · ${title}</b><p>${detail}</p></div>${id==="DDT"?toggle("pin",s.pin?"Unpin":"Pin",s.pin):""}${close("hide"+id,"Dismiss "+id)}</div>`
 }
 if(s.pin)body+=explanation("Pinned · "+t(13),"Optional damage upgrade. Delay training to save 18s.")+more()+quiet("pin","Close explanation")
 if(s.result)body+=`<p class="mint">${s.result}</p>`
 return frame("Notifications","Simulated clock",body,quiet("live","Repeat warning")+primary("attempt","New attempt"))
}
function bags(){
 const bar=!s.target,details=shift||s.details
 const slot=(icon,total,selected,mark)=>button(icon,`${art(icon)}${mark?"<i>✓</i>":""}<b>${total}</b>`,"slot"+(mark?" tinted":""),`aria-label="${icon==="bar"?t(0):"Peacebloom"} × ${total}" aria-pressed="${selected}"`)
 const warning=bar?`<div data-owner="KT"><b class="gold">${t(10)}</b>${details?"<p>20 in bags · Bank unknown. Visit a bank to refresh.</p>":""}</div>`:""
 const sale=`<div data-owner="ST"><b>${bar&&!s.priceOnly?t(11):"Vendor price · "+s.prices[s.target]+" each"}</b>${details?"<p>Cached vendor price · checked 2 min ago</p>":""}</div>`
 const sections=s.order==="kt"?[warning,sale]:[sale,warning]
 const ordered=sections.sort((a,b)=>Number(b===warning)-Number(a===warning)).join("")
 const body=`<div class="bag" style="--tint:.65"><div class="wrap">${slot("bar",20,bar,true)}${slot("leaf",4,!bar,false)}</div>
 <div class="inset"><b class="mint">${bar?t(0):"Peacebloom"} × ${bar?20:4}</b>${ordered}${s.reply?.epoch===s.epoch?"<p>Price update pending…</p>":""}</div></div>
 <p>Hold Shift for details or toggle them below.</p>${bar&&details?more():""}
 ${s.sample?`<div class="item" style="--tint:${s.tint/100}"><div class="slot tinted">${art("bar")}<i>✓</i><b>20</b></div><div><b>Sample · ${s.tint}% tint</b><label><input type="range" min="0" max="100" value="${s.tint}" aria-label="Sample tint" id="tint"></label></div>${quiet("stop","End sample")}</div>`:""}
 <p class="mint">Hover scans · 0 &nbsp; / &nbsp; Stale rows · 0 &nbsp; / &nbsp; Rejected replies · ${s.rejected||0}</p>`
 return frame("KeepThat + SellThat",providers[s.provider],body,toggle("details","Shift details",details)+quiet(s.sample?"stop":"sample",s.sample?"Hide sample":"Preview tint"))
}
const recoveryData={
 settings:["SellThat","Keep the current settings. Reopen after restoring the settings helper."],
 copy:["KeepThat","Redacted diagnostics remain available for manual copy."],
 ddt:["Don’t Do That","Use the redacted report. Private messages are never echoed."],
 history:["SellThat","The last redacted sale record is still readable."],
 list:["CheckThat","Plan paused. The last known step is available below."],
 notice:["Don’t Do That","Training warning remains available as plain text."],
 preview:["Closest Vendor","Preview unavailable. The current waypoint stays active."]
}
function recovery(){
 const [owner,help]=recoveryData[s.path],bad=s.fault!=="ready"
 let body=bad?explanation(faults[s.fault]+" · action blocked",help):""
 const data={
  settings:`<label>Saved draft · minimum price<input id="draft" value="${esc(s.draft)}" ${bad?"readonly":""}></label>`,
  copy:"KeepThat • 20 items protected • character redacted",
  ddt:"Don’t Do That • 1 warning • character redacted",
  history:"Sold 3 of 5 stacks · 42s confirmed · character redacted",
  list:subject("book","Step 2 of 5","Inspect trainer warning · pending"),
  notice:explanation(t(13),"This rank costs 18s. The root duration stays the same."),
  preview:subject("map",bad?"Current route · Lakeshire":"Sample only · Low ammo","Waypoint unchanged")
 }
 const copy=["copy","ddt","history"].includes(s.path)
 body+=copy?`<textarea readonly aria-label="Redacted text">${data[s.path]}</textarea>`:data[s.path]
 body+=more()
 if(s.restored)body+='<p class="mint">Helper restored. Retry to reopen the same view.</p>'
 let foot=copy?quiet("select","Select text"):""
 if(bad)foot+=s.restored?primary("retry","Retry"):button("restore",s.fault==="older"?"Upgrade provider":"Restore helper")
 else foot+=quiet("fail","Simulate failure")
 return frame(owner,paths[s.path].split(" · ")[1],body,foot)
}
function evidence(){
 const owner=s.active?hosts[s.active.kind]+" #"+s.active.id:s.pending?hosts[s.pending.kind]+" · pending":topic==="bags"?(s.order==="kt"?"KT → ST":"ST → KT")+" · "+providers[s.provider]:topic==="recovery"?paths[s.path]:topic==="notices"?"Notice stack":hosts[topic]
 $("owner").textContent="Owner · "+owner+(s.wait?" · deferred #"+s.wait.id:"")
 $("context").textContent=[$("client").value,"browser only",innerWidth+" × "+innerHeight,$("width").value+" px target",$("language").value,$("scale").value,topic==="recovery"?faults[s.fault]:"M6 prototype"].join(" · ")
 for(const key of ["calls","settled","cues"])$(key).textContent=s[key]
 $("log").innerHTML=s.events.slice(0,12).map(m=>"<li>"+esc(m)+"</li>").join("")
}
const findAction=(el,id)=>id&&el.querySelector(`[data-do="${id}"]:not(:disabled)`)
function paint(focus="",variant="",keep=false){
 const active=document.activeElement
 const where=active.closest(".sample")?.dataset.view
 const old=active.dataset.do
 const oldPick=active.dataset.pick
 const top=$("screen").querySelector(".pane")?.scrollTop
 const kind=s.active?.kind||s.pending?.kind||topic
 const multi=["item","route"].includes(kind)&&!s.single
 const views=multi&&s.active&&design==="compare"?Object.keys(variants):[design]
 $("variants").hidden=!multi
 for(const b of $("variants").querySelectorAll("button"))b.setAttribute("aria-pressed",b.dataset.design===design)
 $("controls").innerHTML=controls()
 $("stage").className=[$("scene").value,$("short").checked?"short":"",$("clear").checked?"glass":""].join(" ")
 $("screen").className=views.length>1?"multi":""
 $("screen").style.setProperty("--width",$("width").value+"px")
 $("screen").style.setProperty("--scale",parseInt($("scale").value)/100)
 const content=()=>s.pending?outcome():({trainer,notices,bags,recovery}[topic]||outcome)()
 const caption=["item","quote"].includes(kind)?"Native purchase boundary":["cvlog","log"].includes(kind)?"Clear log":topics[topic][0]
 $("screen").innerHTML=views.map(v=>`<section class="sample" data-view="${v}"><strong>${views.length>1?variants[v]:"Fictional · "+caption}</strong>${s.active?question(v):content()}</section>`).join("")
 if(keep&&top)for(const node of $("screen").querySelectorAll(".pane"))node.scrollTop=top
 const root=$("screen").querySelector(`[data-view="${variant||where}"]`)||$("screen").firstElementChild
 const target=focus?findAction(root,focus):oldPick?$("controls").querySelector(`[data-pick="${oldPick}"]`):active.id==="tint"?$("tint"):where?findAction(root,old):findAction($("controls"),old)
 if(target){
  target.focus({preventScroll:true})
  if(target.closest(".pane")&&!keep)target.scrollIntoView({block:"nearest"})
 }
 else if(!active.isConnected)(findAction(root,s.active?"cancel":"ask")||root.querySelector("button:not(:disabled),.pane")).focus({preventScroll:true})
 evidence()
}
function choose(name,variant){
 topic=Object.hasOwn(topics,name)?name:"item"
 design=Object.hasOwn(variants,variant)||variant==="compare"?variant:"compare"
 const [label,title,brief,check,boundary]=topics[topic]
 $("eyebrow").textContent="M6 · "+label+" · Offline simulation"
 for(const [id,text] of Object.entries({title,brief,check,boundary}))$(id).textContent=text
 for(const tab of $("topics").children)tab.setAttribute("aria-current",tab.dataset.topic===topic)
 reset()
 paint(s.active?"cancel":"")
}
function change(name,value){
 s.pointer=null
 if(name==="source"){
  expire("Source changed. Previous request cancelled.",s.active?.kind)
  s.source=value
  const kind=value==="settings"?"log":value
  if(s.logs[kind])request(kind)
  else s.result="No diagnostic records to clear."
 }else if(name==="provider"||name==="order"){
  s[name]=value
  s.epoch++
  record("Rebound cached item facts · protection first · no hover scans")
 }else{
  s[name]=value
  s.restored=false
  record(paths[s.path]+" · "+faults[s.fault]+" · one response")
 }
 paint(s.active?"cancel":"")
}
function act(id,view,requestId){
 let focus=""
 const current=s.active
 if(requestId&&String(current?.id)!==requestId){
  record("Rejected stale answer #"+requestId+" · no callback")
  evidence()
  return
 }
 if(id==="cancel")settle("Cancelled. No action authorized.")
 else if(id==="next"){
  s.deferred=false
  focus="cancel"
  record("Reviewing #"+current.id+" · separate permission required")
 }
 else if(id==="review"||id==="back"){
  s.review=id==="review"
  focus="cancel"
  record(s.review?"Reviewing the alternative · no permission yet":"Back to the original request")
 }else if(id==="once"||id==="lasting"){
  s.choice=id
  focus=id
  record("Selection only. Confirm or cancel.")
 }else if(["accept","alternate","confirm"].includes(id)){
  if(!current||id==="confirm"&&!s.choice)return
  if(s.race)s.price+=100
  if(["item","quote"].includes(current.kind)&&(current.price!==s.price||current.profile!==s.profile||current.target!==s.target||!s.stock||!s.shop))settle("Invalidated. No action authorized.")
  else settle("",id==="alternate"||id==="confirm"&&s.choice==="lasting"?"alternate":"accept")
 }else if(id==="queue")request(peer())
 else if(id==="race"){
  s.race=!s.race
  record(s.race?"Next approval will catch a price change before dispatch":"Price stays fixed during approval")
 }
 else if(id==="late")return act("accept",view,String(s.last))
 else if(id==="expire")settle("Request expired. Ask again for a fresh decision.")
 else if(["price","profile","swap","stock","merchant"].includes(id)){
  if(id==="price")s.price+=100
  if(id==="profile")s.profile=s.profile==="Leveling"?"Raid":"Leveling"
  if(id==="swap")s.target=1-s.target
  if(id==="stock")s.stock=false
  if(id==="merchant")s.shop=false
  const message={price:"Price changed",profile:"Profile changed",swap:"Item changed",stock:"Out of stock",merchant:"Merchant closed"}[id]+". Previous quote invalid."
  expire(message)
  s.result=message
  record(message)
 }else if(id==="ask"||id==="seed"||id==="reopen"){
  if(id==="reopen")s.stock=s.shop=true
  const kind=topic==="notices"?"trainer":topic==="log"&&s.source==="cvlog"?"cvlog":topic
  if(id==="seed")s.logs[kind]=kind==="cvlog"?7:18
  if(s.exception){s.exception=false;s.target=1-s.target}
  request(kind)
  focus="cancel"
 }else if(id==="observed"||id==="refused"){
  s.result=id==="observed"?(s.pending.kind==="quote"?"Confirmed 1 of 3 bundles · 200 arrows for "+s.pending.price+" copper.":s.pending.kind==="trainer"?"One rank learned in the sample.":"One purchase confirmed in the sample."):"Host refused the request. Nothing purchased."
  s.pending=null
  record(s.result)
 }else if(id==="single"){
  expire("Destination set changed. Previous request cancelled.")
  s.single=!s.single
  request("route")
  focus="cancel"
 }else if(id==="pin"){
  s.pin=!s.pin
  record(s.pin?"Explanation pinned":"Explanation closed")
 }else if(id==="sample"||id==="stop"){
  if(s.active||s.pending||s.notices.length)record("Sample suppressed · live content has priority")
  else{
   s.sample=id==="sample"
   record(s.sample?"Sample only · no host action":"Sample ended · live state preserved")
  }
 }else if(["trainer","reuse","disable","filter","resetWarn","dismiss"].includes(id)){
  expire("Trainer changed. Previous request cancelled.")
  s.pin=s.sample=false
  s.result=""
  s.resetWarn=id==="resetWarn"
  if(id==="trainer")s.open=!s.open
  if(id==="reuse")s.target=1-s.target
  if(id==="disable")s.spell=!s.spell
  if(id==="filter")s.filtered=!s.filtered
  record("Native trainer state updated · no protected input")
 }else if(id==="mute"){
  s.mute=!s.mute
  record(s.mute?"Silent mode · decisions stay active":"Cue counting enabled · browser remains silent")
 }else if(id==="live"||id==="attempt"||id==="stack"){
  if(id==="attempt")s.notices=s.notices.filter(n=>n.id!=="DDT")
  deliver(id==="stack"?Object.keys(messages):["DDT"])
 }else if(id==="tick"){
  s.time+=5
  s.notices=s.notices.filter(n=>n.expires>s.time)
  s.sample=false
  record("Expired notices discarded · pinned details preserved")
 }else if(id.startsWith("hide")){
  s.notices=s.notices.filter(n=>n.id!==id.slice(4))
  record("Notice dismissed · unrelated notices unchanged")
 }else if(id==="exclude"||id==="details"){
  if(id==="exclude")s.priceOnly=!s.priceOnly
  else s.details=!s.details
  record("Tooltip redrawn from cache · no hover scans")
 }else if(id==="bar"||id==="leaf"){
  const next=Number(id==="leaf")
  if(s.target!==next){s.target=next;s.epoch++}
  record("Item "+(next?"Peacebloom":t(0))+" · no hover scans")
 }else if(id==="delay"){
  s.reply={epoch:s.epoch}
  record("Price lookup pending · item token "+s.epoch)
 }else if(id==="reply"){
  if(s.reply.epoch!==s.epoch){
   s.rejected=(s.rejected||0)+1
   record("Rejected stale item reply · no stale rows")
  }else{
   s.prices[s.target]=s.target?"12c":"55s"
   record("Current reply accepted · cache refreshed")
  }
  s.reply=null
 }else if(id==="select"){
  $("screen").querySelector("textarea").select()
  record("Selected redacted text · copy manually")
  evidence()
  return
 }else if(id==="fail")return change("fault","failed")
 else if(id==="restore"){
  s.restored=true
  focus="retry"
  record("Helper available. Retry is safe.")
 }else if(id==="retry")return change("fault","ready")
 if(current!==s.active)focus=s.active?"cancel":s.pending?"refused":"ask"
 paint(focus,view)
}
$("topics").innerHTML=Object.entries(topics).map(([id,[name]])=>`<button data-topic="${id}">${name}</button>`).join("")
function sync(){history.replaceState(null,"","#"+topic+"/"+design)}
document.addEventListener("click",e=>{
 const b=e.target.closest("button")
 if(!b){s.pointer=null;return}
 // A revealed command must not inherit the second click of a double-click.
 const prev=s.pointer
 s.pointer=e.detail?{x:e.clientX,y:e.clientY,time:e.timeStamp}:null
 if(e.detail&&["accept","alternate","confirm","cancel","next"].includes(b.dataset.do)&&prev&&
    e.timeStamp-prev.time<500&&Math.abs(e.clientX-prev.x)<5&&Math.abs(e.clientY-prev.y)<5){
  record("Repeated click ignored. Review this request separately.")
  evidence()
  return
 }
 if(b.dataset.topic){choose(b.dataset.topic,design);sync()}
 else if(b.dataset.design){design=b.dataset.design;sync();paint(s.active?"cancel":"",design,true)}
 else if(b.id==="reset"){
  for(const n of document.querySelectorAll("main select"))n.selectedIndex=0
  for(const n of document.querySelectorAll("main input[type=checkbox]"))n.checked=false
  shift=false
  choose(topic,design)
 }else if(b.dataset.do)act(b.dataset.do,b.closest(".sample")?.dataset.view,b.closest("[data-request]")?.dataset.request)
})
document.addEventListener("change",e=>{
 const n=e.target
 if(n.dataset.pick)change(n.dataset.pick,n.value)
 else if(n.id!=="draft"&&n.id!=="tint")paint("","",true)
})
document.addEventListener("input",e=>{
 const n=e.target
 if(n.id==="draft")s.draft=n.value
 if(n.id==="tint"){
  s.tint=Number(n.value)
  n.closest(".item").style.setProperty("--tint",s.tint/100)
  n.closest("label").previousElementSibling.textContent="Sample · "+s.tint+"% tint"
 }
})
function hold(on){
 if(shift===on)return
 shift=on
 if(topic==="bags")paint("","",true)
}
document.addEventListener("keydown",e=>{
 s.pointer=null
 if(e.repeat&&["Enter"," "].includes(e.key)&&e.target.closest("#screen")){e.preventDefault();return}
 if(e.key==="Shift")hold(true)
 if(e.key!=="Escape"||e.repeat||e.target.tagName==="SELECT")return
 const id=s.active?"cancel":s.resetWarn?"dismiss":s.sample?"stop":s.pin?"pin":s.details?"details":""
 if(id)act(id,e.target.closest(".sample")?.dataset.view)
})
document.addEventListener("keyup",e=>{if(e.key==="Shift")hold(false)})
document.addEventListener("focusin",e=>{
 const f=e.target
 $("focus").textContent="Focus · "+(f.getAttribute("aria-label")||f.dataset.do||f.id||f.dataset.pick||f.textContent.slice(0,35))
})
window.addEventListener("blur",()=>hold(false))
window.addEventListener("resize",evidence)
window.addEventListener("hashchange",()=>choose(...location.hash.slice(1).split("/")))
choose(...location.hash.slice(1).split("/"))
