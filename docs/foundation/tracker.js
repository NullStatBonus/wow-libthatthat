// Browser-only rehearsal. All names, links and outcomes are fictional.
const $=id=>document.getElementById(id)
const all=(q,parent=document)=>[...parent.querySelectorAll(q)]
const esc=v=>String(v).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;")
const localized=choices=>choices.split("|")[$("language").selectedIndex]
const t=key=>localized({
 expand:"Expand|Aufklappen|Развернуть|展开",fold:"Collapse|Zuklappen|Свернуть|折叠",more:"More|Mehr|Ещё|更多",
 steps:"Steps|Schritte|Шаги|步骤",jump:"Jump to|Springen zu|Перейти к|跳到",actions:"Actions|Aktionen|Действия|操作",
 search:"Filter categories|Kategorien durchsuchen|Найти категорию|筛选类别",back:"Back|Zurück|Назад|返回",
 closed:"Close|Schließen|Закрыть|关闭",clear:"Clear|Löschen|Очистить|清空",other:"Other vendors|Andere Händler|Другие торговцы|其他商人",
 supplies:"Find supplies|Vorräte suchen|Поиск припасов|查找补给",shop:"Shopping lists|Einkaufslisten|Списки покупок|购物清单",
 locked:"Locked|Gesperrt|Закреплено|已锁定",save:"Save|Speichern|Сохранить|保存",
 item:"Item link|Gegenstandsverknüpfung|Ссылка на предмет|物品链接",plans:"Categories|Kategorien|Категории|类别"
}[key])
const topics={
 ct:["Checklist","CheckThat","Three actions on one row","Click a title to jump. Expand a different category or try More. Only a jump should move the gold marker.",
 "The 14-row sample stresses 20 px controls. Switch to 24 px for larger targets. Wider labels can wrap. The three examples share a single run, query and page."],
 cv:["Vendor HUD","Closest Vendor","Find another seller","Open Other vendors. Type a name, page through the results and close the picker. Try typing in chat afterward.",
 "The HUD is locked. Open the gear to unlock it. Hold Shift to drag the title, then save or cancel the move. Preview mode never sets a destination."],
 kt:["Materials","KeepThat","Return to the same material","Search for Arcanite Bar, choose Gallery and inspect the Blacksmithing row. Open Shopping lists, then go Back.",
 "Move the inspector across the search bar. The layer underneath should stay inert. Repeat with the item removed. No export or shopping action runs."],
 ddt:["Item links","Don’t Do That","Put a link in the right field","Focus the item field and Shift-click an item. Press Enter once. Try a bad link and change the character while editing.",
 "The host validates sample links. A scope change invalidates earlier insertion requests. A live notice takes priority over preview."],
 st:["Sale records","SellThat","Keep the item through a rescan","Filter and sort the sale records. Select an item, rescan and check the detail target. Try a wheel over a row.",
 "Mock margins are in gold. Changing the order leaves the selected item intact. No trade, posting or purchase controls are available."],
 card:["Run card","CheckThat","Leave the secure action alone","Enter combat, then resize, expand and close the checklist. Leave combat to apply the last request, or change runs to discard it.",
 "The dashed area represents a host-owned secure action. It is inert. The sample never calls a protected action or changes its attributes."]
}
const designs={prior:"16 · Jump inside More",a:"A · Split",b:"B · Labels",c:"C · Reveal"}
const labels={prior:"Title opens menu",a:"Expand on the left",b:"Two named buttons",c:"Expand actions on focus"}
const marks={chevron:"1 · Chevron",box:"2 · Boxed + / − (default)",folder:"3 · Gold folder"}
function mark(type,open){
 const path=type==="chevron"?
  `<path d="${open?"M3 5.5l5 5 5-5":"M5.5 3l5 5-5 5"}" stroke-width="2.4" stroke-linecap="butt" stroke-linejoin="miter"/>`:
  type==="box"?
  `<rect x="1.5" y="1.5" width="13" height="13" rx="2.5"/><path d="M5 8h6${open?"":"M8 5v6"}" stroke-width="1.9"/>`:
  `<path d="M1 13V3h5l2 2h6v8Z" fill="#996334" stroke="#ffcd78"/><path d="${open?"M1 13l3-6h11l-3 6Z":"M1 13V6h13v7Z"}" fill="${open?"#ffdf99":"#d59943"}" stroke="#ffe3ad"/>`
 return `<svg class="expand-icon" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="${type==="folder"?1:1.5}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${path}</svg>`
}
const categories=["Login & setup","Chat commands","Bag search","Item tooltips","Vendor prices","Equipment comparison and bag location checks","Repairs","Mail attachments","Trade window","Auction results","Merchant filters","Restock reminders","Route preview","Profile switch","Class training","Recipe tracking","Inventory sorting","Vendor history","Travel expenses","Bank search","Crafting orders","Quest log","Combat reminders","Action bars","Import plan","Role selection","Daily rewards","Map pins","Tracker position","Saved reports"]
function name(i){
 if(i===6)return localized("Equipment comparison and bag location checks|Ausrüstungsvergleich und Prüfung der Gegenstandsposition im Inventar|Сравнение снаряжения и проверка расположения предметов|装备比较及物品背包位置检查")
 if(i===3)return localized("Bag search|Taschensuche|Поиск в сумках|背包搜索")
 return categories[i-1]
}
const icons={
 ct:"M5 6h15v15H5z M8 13l3 3 6-7",cv:"M12 2l9 9-9 11L3 11z M12 7l-3 7 3-1 3 1z",kt:"M3 7l9-4 9 4v10l-9 5-9-5z M3 7l9 5 9-5 M12 12v10",
 ddt:"M12 3L2 21h20z M12 9v5 M12 16v1",st:"M3 5v15h18 M6 16l6-6 3 3 6-8",card:"M12 2l8 4v6l-8 10-8-10V6z M9 11l2 2 4-5"}
const glyph=()=>`<span class="badge"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" aria-hidden="true"><path d="${icons[topic]}"/></svg></span>`
function ingot(color="#71bbee"){
 return `<svg class="ingot" aria-hidden="true" viewBox="0 0 48 48"><path d="M2 28 26 7l16 4 4 11-25 20L3 39z" fill="${color}"/><path d="M2 28l17 4L42 11 26 7z" fill="#ffffff66"/><path d="M19 32l2 10 25-20-4-11z" fill="#0005"/><path d="M9 25 26 10l7 2z" fill="#fff9"/></svg>`
}
const btn=(a,text,key="",cls="",attrs="")=>`<button data-do="${a}" data-id="${key}" class="${cls}" ${attrs}>${text}</button>`
const named=name=>`aria-label="${esc(name)}" title="${esc(name)}"`
const field=(id,title,value)=>`<input autocomplete="off" data-field="${id}" aria-label="${title}" placeholder="${title}" value="${esc(value)}">`
const set=(id,text)=>$(id).textContent=text
const sheet=$("sheet")
let topic,design,s,store,combat,moves,layer
function init(){
 combat=false;moves=0
 store={}
 for(const host in topics)store[host]={log:[],calls:0,writes:0,closed:false,condition:"ready",q:"",page:0,selected:3,step:2,expanded:new Set(),visible:new Set(categories.map((_,i)=>i+1)),pick:"",index:0,
 route:0,x:0,y:0,locked:true,preview:false,find:"",result:"",layout:"ledger",item:0,gone:new Set(),draft:"",owner:1,saved:"",live:true,order:"profit",quality:"all",detail:0,rescans:0,note:"",large:false,wide:false,deferred:null,applied:0}
 if(location.hash==="#ct/icons")store.ct.expanded.add(4)
 all(".tools select,#client").forEach(e=>e.selectedIndex=0)
 all(".tools input").forEach(e=>e.checked=false)
 $("chat").value=""
}
function stats(){
 set("calls",s.calls);set("writes",s.writes);set("moves",moves+" movement keys")
 set("combat",combat?"Leave combat":"Enter combat")
 $("combat").setAttribute("aria-pressed",combat)
 set("owner",topics[topic][1]+" · "+$("client").value+" · "+(combat?"In combat":"Out of combat"))
 $("log").innerHTML=s.log.map(msg=>"<li>"+esc(msg)+"</li>").join("")
 set("activity",s.log[0]||topics[topic][4])
}
function trace(msg,call=0,write=0,host=s){
 host.calls+=call;host.writes+=write;host.log.unshift(msg);host.log.length=Math.min(host.log.length,8);stats()
}
function head(title,caption,extra=""){
 return `<div class="head"><div class="title tools-row">${glyph()}<div><h2>${title}</h2><small>${esc(caption)}</small></div></div>${extra}${btn("close","×","","square close",named(t("closed")))}</div>`
}
function pager(page,total,size,action){
 return `<div class="paging">${btn(action,"‹",page-1,"square",named("Previous page")+(page?"":" disabled"))}<span>${page+1} / ${Math.max(1,Math.ceil(total/size))} · ${total} results</span>${btn(action,"›",page+1,"square",named("Next page")+((page+1)*size>=total?" disabled":""))}</div>`
}
const matches=(text,q)=>text.toLowerCase().includes(q.trim().toLowerCase())
function filtered(){return categories.map((_,i)=>i+1).filter(i=>s.visible.has(i)&&matches(name(i),s.q))}
function checklist(v){
 const icon=Object.hasOwn(marks,v),split=v==="a"||icon
 const ids=filtered()
 s.page=Math.min(s.page,Math.max(0,Math.ceil(ids.length/14)-1))
 function row(id){
  const label=esc(name(id)),active=id===s.selected,expanded=s.expanded.has(id),locked=id===10
  const expand=btn("expand",split?mark(icon?v:"box",expanded):v==="b"?(expanded?"− ":"+ ")+t("steps"):expanded?"▾":"▸",id,"side",named((expanded?t("fold"):t("expand"))+" · "+name(id))+' aria-expanded="'+expanded+'"')
  const more=btn("more",v==="b"?t("more"):"•••",id,"side",named(t("more")+" · "+name(id)))
  const reveal=btn("reveal",t("actions")+" ›",id,"side",named(t("actions")+" · "+name(id))+' aria-expanded="false"')
  const main=btn(v==="prior"?"more":"jump",`<span class="pos ${id<3?"complete":""}">${active?"▶":id<3?"✓":id}</span><span class="caption">${label}</span><span class="step-count">${locked?"Locked":id<3?"4 / 4":active?s.step+" / 4":"0 / 4"}</span>`,id,"jump",named((v==="prior"?t("more"):t("jump"))+" · "+name(id)+(locked?" · Auction House closed":""))+(active?' aria-current="step"':"")+(locked&&v!=="prior"?' aria-disabled="true"':""))
  return `<div class="cat${active?" active":""}"><div class="entry${id===6?" long":""}" data-row="${id}">${split?expand:""}${main}${v==="prior"?expand:v==="b"?expand+more:split?more:reveal+'<span class="revealed" hidden>'+expand+more+'</span>'}</div>
   ${expanded?`<div class="substeps"><strong>${label}</strong>${locked?"Auction House closed. Jump unavailable.":[1,2,3,4].map(n=>btn("step",n+" · "+["Start fresh","Check the result","Try again","Restore settings"][n-1],id+"-"+n,"secondary")).join("")}</div>`:""}</div>`
 }
 return head("CheckThat","Field kit · 30 categories",btn("choose",t("plans"),"","secondary"))+
 `<div class="hero"><p>Current &nbsp; <strong>${esc(name(s.selected))}</strong> · Step ${s.step} / 4</p><div class="barline"><i style="width:${s.step*25}%"></i></div></div>
 <div class="search">${field("q",t("search"),s.q)}${btn("clear","×","","square secondary",named(t("clear")))}</div>
 <div class="lines" data-scroll="list">${ids.slice(s.page*14,s.page*14+14).map(row).join("")||'<p class="body">No matching categories. Clear the filter or change Categories.</p>'}</div>`+pager(s.page,ids.length,14,"page")
}

const vendors=["Iona · Trade District","Merrin · Old Town","Sable · Market Row","Torren · West Gate","Fenna · Stormwind","Mara · Stormwind","Ellis · Cathedral","Nina · Goldshire","Ash · Old Town","Willow · Harbor","Talon · Harbor","Bryn · Harbor"]
function hud(){
 return head("Closest Vendor",s.preview?"Preview · no navigation":s.locked?t("locked")+" · Trade District":"Shift-drag to move",btn("gear","⚙","","square",named("HUD settings")))+
 `<div class="body"><h3>Nearby supplies</h3>${["Arrows","Repairs","Food"].map((kind,i)=>`<div class="tools-row"><div><b>${kind} · ${[48,82,115][i]} yd</b><small style="display:block">${vendors[i]}</small></div>${btn("vendors",t("other"),i,"secondary")}</div>`).join("")}
 <p>${s.route?"Route · "+vendors[s.route-1]:"No destination selected"}</p>
 ${s.moving?'<div class="tools-row">'+btn("done","Done")+btn("cancelMove","Cancel")+'</div>':""}
 <div class="tools-row">${field("find","Arrows, repairs or food",s.find)}${btn("find",t("supplies"))}</div>
 <p>${esc(s.result||"Press Enter or Find supplies.")}</p></div>`
}
const mats=["Arcanite Bar","Arcanite Bar","Copper Bar","Iron Bar","Gold Bar","Mithril Bar","Thorium Bar","Truesilver Bar"]
function materials(){
 const chosen=idx=>idx===1?"Engineering":"Blacksmithing"
 const cards=mats.map((label,id)=>!matches(label,s.q)||s.gone.has(id+1)?"":btn("inspect",
  `<span class="stamp">${s.layout==="tree"?"▸":ingot(["#8cc8fc","#8cc8fc","#ee9b69","#c9c5bc","#ebba50"][id])}<span><b>${label}</b><small>${chosen(id)}</small></span></span><span class="amt">${id+2} / 12</span>`,
  id+1,"",'aria-pressed="'+(s.item===id+1)+'"')).join("")
 return head("KeepThat","Materials · "+($("client").selectedIndex?"Classic Era":"WoW Forever"))+
 `<div class="body"><div class="tools-row">${field("q","Search materials",s.q)}${btn("clear",t("clear"),"","secondary")}</div><div class="tools-row">${["Tree","Ledger","Gallery"].map(n=>btn("mode",n,n.toLowerCase(),"secondary",'aria-pressed="'+(s.layout===n.toLowerCase())+'"')).join("")}</div>
 <div class="records ${s.layout}" data-scroll="list">${cards||"No matching materials."}</div>
 <p>${!s.item&&s.gone.size?"Original item gone. Search preserved.":s.item?chosen(s.item-1)+" · "+mats[s.item-1]:"Choose a profession and material."}</p></div>`
}
const links=["[Arcanite Bar]","[Copper Bar]"]
function itemForm(){
 return head("Don’t Do That","Item rule · Character "+s.owner)+`<div class="body">
 <div class="box"><h3>Equipment warnings</h3>${field("draft",t("item"),s.draft)}<p>${esc(s.result||"Focus the item field, then Shift-click a link or use Insert.")}</p>
 <div class="tools-row">${btn("save",t("save"))}${btn("switch","Switch character","","secondary")}</div></div>
 ${links.map((l,i)=>`<div class="tools-row">${ingot(i?"#e89c71":undefined)}${btn("link",l,i,"secondary")}${btn("insert","Insert",i)}</div>`).join("")}
 <p>Saved · ${esc(s.saved||"None")}</p>
 <div class="box"><b>${s.live?"Live · Low funds":s.preview?"Preview · Trainer available":"No active notice"}</b><div class="tools-row">${btn("preview","Preview","","",'aria-disabled="'+s.live+'"')}${btn("notice",s.live?"Dismiss":"Show live notice","","secondary")}</div>${s.live?"<small>Dismiss the active notice before previewing.</small>":""}</div></div>`
}
const stock=[...mats.slice(1),"Healing Potion","Fine Thread","Wool Cloth","Silk Cloth","Runecloth","Star Ruby","Black Pearl","Citrine","Moonstone","Linen Cloth"]
function sales(){
 const list=stock.map((n,i)=>({id:i+1,n,profit:((i+1)*17+s.rescans*23)%61+1,quality:i%2?"Common":"Rare"}))
 const detail=list[s.detail-1]
 const rows=list.filter(x=>matches(x.n,s.q)&&(s.quality==="all"||x.quality===s.quality)).sort((a,b)=>s.order==="profit"?b.profit-a.profit:a.n.localeCompare(b.n))
 return head("SellThat","Sale records · Practice data",btn("scan","Rescan"))+`<div class="body">
 <div class="tools-row">${field("q","Search sales",s.q)}${btn("clear",t("clear"),"","secondary")}</div>
 <div class="tools-row"><label>Quality <select data-field="quality">${["all","Common","Rare"].map(n=>`<option ${s.quality===n?"selected":""}>${n}</option>`).join("")}</select></label>${btn("sort",s.order==="profit"?"Profit ↓":"Name ↑","","secondary")}</div>
 <div class="records" data-scroll="list">${rows.map(x=>btn("sale",`<span>${x.n}<small>${x.quality}</small></span><span class="money gold">${x.profit}g</span>`,x.id,"",'aria-pressed="'+(x.id===s.detail)+'"')).join("")||"No matching sales."}</div>
 <div class="box">${detail?`<strong>${detail.n} · ${detail.profit}g</strong>Record ${detail.id} · ${rows.includes(detail)?"Selected":"Outside current filter"}`:"Choose a record for details."}</div></div>`
}
function card(){
 return head("CheckThat","Run "+s.owner+" · Step 2 of 4",btn("choose",t("plans"),"","secondary"))+`<div class="body">
 <h2>Check the quest log</h2>
 <p>Open the log and verify the highlighted objective.</p>
 <div class="guard">Host control · Open quest log<br><small>Protected action · inert example</small></div>
 <div class="tools-row">${btn("verdict","Pass","pass")}${btn("verdict","Fail","fail")}${btn("verdict","Skip","skip")}</div>
 <div class="tools-row">${btn("large",s.large?"Collapse":"Expand","","secondary")}${btn("wide","Resize","","secondary")}${btn("note","+ Add note","","secondary")}</div>
 ${s.large?"<p>Setup · Use a quest with two objectives. Close the log after checking both.</p>":""}
 <p>${esc(s.note||"No saved note")} · ${s.visible.size} categories</p>
 <div class="box">${s.deferred?"Queued · "+desired(s.deferred):"Applied after combat · "+s.applied}${btn("switch","Switch run","","secondary")}</div>
 </div>`
}
const desired=x=>[x.closed?"Close":"Open",x.wide?"Wide":"Compact",x.large?"Expanded":"Collapsed"].join(" · ")
const keyFor=e=>e?.dataset.field?["field",e.dataset.field]:e?.dataset.do?["button",e.dataset.do,e.dataset.id]:null
const token=(a,id="")=>["button",a,String(id)]
const fieldKey=id=>["field",id]
const get=(parent,k)=>k&&all(k[0]==="field"?"[data-field]":"[data-do]",parent).find(e=>k[0]==="field"?e.dataset.field===k[1]:e.dataset.do===k[1]&&e.dataset.id===k[2])
const variant=e=>e?.closest("[data-v]")?.dataset.v
const panel=v=>$("screen").querySelector('[data-v="'+v+'"]')||$("screen").firstElementChild
function focus(parent,k,scroll=true){
 const el=get(parent,k)
 if(!el||el.disabled)return false
 if(el.closest(".revealed"))reveal(el.closest(".entry"))
 el.focus({preventScroll:!scroll})
 return document.activeElement===el
}
function reveal(row,show=true){
 if(!row?.querySelector(".revealed"))return
 row.querySelector(".revealed").hidden=!show
 row.querySelector('[data-do="reveal"]').setAttribute("aria-expanded",show)
}
function draw(k,v,reset=false){
 const prev=document.activeElement,active=variant(prev),saved={}
 const start=prev.selectionStart,end=prev.selectionEnd
 for(const area of all("[data-scroll]"))saved[variant(area)]=area.scrollTop
 const compareMarks=topic==="ct"&&design==="icons"
 const multi=compareMarks||topic==="ct"&&design==="compare"
 if(topic==="ct"){
  set("title",compareMarks?"Expand and collapse a row":topics.ct[2])
  set("brief",compareMarks?"The side buttons start without outlines. Expand a row, then Tab through the controls. The focus ring and gold current step stay visible.":topics.ct[3])
 }
 $("outlineChoice").hidden=!(multi||design==="a")
 $("variants").hidden=topic!=="ct";$("room").hidden=topic!=="ct"
 for(const b of all("[data-design]"))b.setAttribute("aria-pressed",b.dataset.design===design)
 $("stage").className=$("scene").value+($("short").checked?" short":"")+($("clear").checked?" glass":"")
 document.documentElement.style.setProperty("--scale",parseInt($("scale").value)/100)
 document.documentElement.style.setProperty("--width",($("width").value)+"px")
 $("screen").className=(multi?"multi ":"")+($("roomy").checked?"roomy":"")
 $("screen").classList.toggle("outlined",!$("outlineChoice").hidden&&$("outlines").checked)
 const fault={none:"The host returned no records.",pending:"Waiting for the host to respond.",error:"Couldn’t read this view. Your previous state is safe.",partial:"Required component unavailable. The host can still provide diagnostics."}[s.condition]
 const content=v=>s.closed?btn("reopen","Reopen "+topics[topic][1]):fault?head(topics[topic][1],"Practice data")+`<div class="body"><p>${fault}</p>${s.condition==="partial"?btn("diagnostic","Diagnostic summary"):""}${btn("retry","Retry")}</div>`:
  ({ct:checklist,cv:hud,kt:materials,ddt:itemForm,st:sales,card})[topic](v)
 const views=compareMarks?Object.keys(marks):multi?["a","b","c"]:[topic==="ct"?design:"a"]
 $("screen").innerHTML=views.map(id=>{
  const heading=compareMarks?`<strong class="mark-pair"><span>${marks[id]}</span>${mark(id,false)}<small aria-hidden="true">→</small>${mark(id,true)}</strong>`:
   topic==="ct"?`<strong><span>${designs[id]}</span> ${labels[id]}</strong>`:""
  return `<section class="sample" data-v="${id}">${heading}<div class="demo" data-skin="b">${content(id)}</div></section>`
 }).join("")
 for(const area of all("[data-scroll]"))area.scrollTop=reset?0:saved[variant(area)]??Object.values(saved)[0]??0
 if(topic==="cv")positionHUD()
 if(topic==="card"&&s.wide)$("screen").querySelector(".demo").style.maxWidth="580px"
 if(!layer&&(k||active)){
  const parent=panel(v||active),key=k||keyFor(prev)
  if(!focus(parent,key,!!k))focus(parent,fieldKey("q"))
  if(key?.[0]==="field"&&start!==null&&start!=null&&document.activeElement.setSelectionRange)document.activeElement.setSelectionRange(start,end)
 }
 stats()
}
function jump(id,n=1){
 if(+id===10){trace("Auction House closed. Choose an available category.");return}
 if(combat){trace("Leave combat before jumping.");return}
 s.selected=+id;s.step=+n
 trace("Jumped to "+name(+id)+" · Step "+n,1)
}
function choosePage(n){
 s.page=Math.max(0,Math.min(n,Math.ceil(filtered().length/14)-1))
}
function load(hash){
 if(layer)closeSheet()
 if(s)s.insertOwner=null
 if(s?.moving)cancelMove()
 const [target,opt]=hash.split("/")
 topic=Object.hasOwn(topics,target)?target:"ct"
 design=Object.hasOwn(designs,opt)||opt==="icons"?opt:"compare"
 s=store[topic]
 const [,owner,title,brief,check]=topics[topic]
 set("title",title);set("brief",brief);set("check",check);set("eyebrow",owner+" · Fictional practice data")
 set("keys",topic==="ct"?"Tab to a row. Use arrows to move, Enter to act, Escape to leave. Try Page Down.":"Use Tab to choose a control. Enter activates it. Escape dismisses the active layer.")
 $("fault").value=s.condition
 $("topics").innerHTML=Object.entries(topics).map(([id,value])=>`<button data-topic="${id}" aria-current="${topic===id}">${value[0]}</button>`).join("")
 draw(null,null,true)
}

function popup(type,trigger,id,mouse=false){
 layer={type,mouse,source:keyFor(trigger),v:variant(trigger),id:+id,checked:new Set(s.visible)}
 sheet.style.transform=""
 pageSheet()
 sheet.showModal()
 focus(sheet,type==="vendors"?fieldKey("pick"):type==="note"?fieldKey("note"):token("back"))
}
function pageSheet(){
 const {type,id}=layer
 let title,body
 if(type==="menu"){
  title=name(id)
  body=`<p>Category ${id} · ${id===s.selected?"Current step "+s.step:"Four steps"}</p>
   ${id===10?'<p class="error">Auction House closed. Jump unavailable.</p>':""}
   ${layer.v==="prior"?btn("legacyJump",t("jump")+" "+esc(title),id,"",id===10?'aria-disabled="true"':""):""}
   ${btn("details","Read setup") }${btn("combatMenu","Enter combat · sample")}`
 }else if(type==="details"){
  title=name(id);body="<p>Start with two free bag slots and the practice character. Use a fresh item for this category.</p>"
 }else if(type==="choose"){
  title=t("plans")
  body=`<p>Choose which categories to display. The current step stays active.</p><div class="check-list">${categories.map((_,i)=>`<label><input type="checkbox" data-index="${i+1}" ${layer.checked.has(i+1)?"checked":""}>${esc(name(i+1))}</label>`).join("")}</div>${btn("invert","Reverse order")}${btn("apply",t("save"))}`
 }else if(type==="vendors"){
  title=t("other")+" · "+["Arrows","Repairs","Food"][id]
  body=`<div class="tools-row">${field("pick","Search sellers",s.pick)}${btn("resetPick",t("clear"))}</div><div id="options"></div>${btn("updatePicker","Refresh sellers")}`
 }else if(type==="gear"){
  title="HUD settings"
  body=`<p>${s.locked?"Locked. Unlock to move with Shift.":"Unlocked. Hold Shift and drag the title."}</p>${btn("lock",s.locked?"Unlock":"Lock")}${btn("routePreview",s.preview?"Return to route":"Preview HUD")}`
 }else if(type==="inspect"){
  title=mats[id-1]
  body=`<div class="tools-row">${ingot()}<div><b>${id===2?"Engineering":"Blacksmithing"}</b><p>${id+1} owned · 12 required</p></div></div>
  <p>${id<3?"Item 12360":"Crafting material"} · Drag the title to move.</p>${btn("shopping",t("shop"),"","",$("client").selectedIndex?"disabled":"")}${$("client").selectedIndex?"<p>This shopping integration is unavailable in the Era example.</p>":""}`
 }else if(type==="shop"){
  title=t("shop")
  body=`<strong>${mats[id-1]}</strong><p>${s.gone.has(id)?"Item disappeared. Return to the filtered list.":"Missing "+(11-id)+" · Raid supplies"}</p>${btn("removeItem","Simulate item removal","","",s.gone.has(id)?"disabled":"")}`
 }else if(type==="note"){
  title="Add a note"
  body=field("note","Run note",s.note)+btn("saveNote",t("save"))
 }else if(type==="diagnostic"){
  title="Diagnostic summary"
  body="<p>"+topics[topic][1]+" · "+$("client").value+"</p><p>Sample provider is missing a required widget. Retry to restore the existing view. No second window or report was created.</p>"
 }else if(type==="verdict"){
  title="Practice result"
  body="<p>Sample only. No result recorded and no run certified.</p>"
 }
 sheet.innerHTML=`<div class="bar"><b id="sheet-title">${esc(title)}</b>${btn("back","×","","",named(t("closed")))}</div><div class="content">${body}${btn("return","‹ "+t("back"))}</div>`
 if(type==="vendors")picker()
}
function picker(){
 const allVendors=vendors.map((n,id)=>[n,id]).filter(([n,id])=>id!==layer.id&&matches(n,s.pick))
 s.index=Math.max(0,Math.min(s.index,Math.ceil(allVendors.length/4)-1))
 $("options").innerHTML=`<div class="records">${allVendors.slice(s.index*4,s.index*4+4).map(([n,i])=>btn("route",esc(n)+" · "+(42+i*47)+" yd",i)).join("")||"No matching sellers."}</div>${pager(s.index,allVendors.length,4,"pickerPage")}<p>${s.preview?"Preview only. Choose a seller to inspect.":"Select a mock destination."}</p>`
}
function closeSheet(){
 const previous=layer;layer=null
 sheet.close()
 if(previous?.mouse)document.activeElement.blur()
 else if(previous)focus(panel(previous.v),previous.source)
}
function back(){
 if(layer.type==="details"){layer.type="menu";pageSheet();focus(sheet,token("details"));return}
 if(layer.type==="shop"&&!s.gone.has(layer.id)){layer.type="inspect";pageSheet();focus(sheet,token("shopping"));return}
 const lost=layer.type==="shop"&&s.gone.has(layer.id)
 closeSheet()
 trace(lost?"Item removed. Search restored.":"Closed only the active layer.")
 if(lost){s.item=0;draw(fieldKey("q"))}
}
sheet.oncancel=e=>{e.preventDefault();back()}
sheet.oninput=e=>{
 if(e.target.dataset.field==="pick"){s.pick=e.target.value;s.index=0;picker()}
 if(e.target.dataset.index){
  const id=+e.target.dataset.index
  if(e.target.checked)layer.checked.add(id);else layer.checked.delete(id)
 }
}
sheet.onclick=e=>{
 const b=e.target.closest("button")
 if(!b||!layer)return
 const {id}=layer,op=b.dataset.do,n=+b.dataset.id
 if(op==="back"||op==="return")return back()
 if(op==="combatMenu"){closeSheet();return toggleCombat()}
 if(op==="legacyJump"){
  if(id===10)return
  closeSheet();jump(id);draw();return
 }
 if(op==="invert"){const list=sheet.querySelector(".check-list");list.append(...[...list.children].reverse());return}
 if(op==="apply"){s.visible=layer.checked;choosePage(s.page);trace("Saved category choices. Current step unchanged.",1,1)}
 if(op==="details"||op==="shopping"||op==="removeItem"){
  if(op==="removeItem")s.gone.add(id)
  else layer.type=op==="shopping"?"shop":"details"
  pageSheet();focus(sheet,token("return"));return
 }
 if(op==="lock"){
  if(s.moving)cancelMove()
  s.locked=!s.locked;trace(s.locked?"HUD locked.":"Shift-drag the title to move.",1,1)
 }
 if(op==="routePreview"){s.preview=!s.preview;trace("Navigation unchanged.")}
 if(op==="updatePicker"||op==="resetPick"||op==="pickerPage"){
  if(op==="resetPick"){s.index=0;s.pick="";get(sheet,fieldKey("pick")).value=""}
  if(op==="pickerPage")s.index=n
  picker()
  focus(sheet,op==="pickerPage"?keyFor(all('[data-do="route"]',sheet)[0]):fieldKey("pick"))
  return
 }
 if(op==="route"){
  if(!s.preview)s.route=n+1
  trace((s.preview?"Preview only · ":"Simulated route · ")+vendors[n],s.preview?0:1)
 }
 if(op==="saveNote"){s.note=get(sheet,fieldKey("note")).value;trace("Practice note saved.",1,1)}
 closeSheet();draw()
}
function changeLayout(op){
 const target=s.deferred?.owner===s.owner?s.deferred:{owner:s.owner,large:s.large,wide:s.wide,closed:s.closed}
 target[op]=op==="closed"||!target[op]
 if(combat){s.deferred=target;trace("Queued · "+desired(target))}
 else{Object.assign(s,target);trace("Layout changed once.")}
}
function toggleCombat(){
 combat=!combat
 if(combat){
  if(s.moving)cancelMove()
  for(const e of all(".revealed"))reveal(e.closest(".entry"),false)
  if($("screen").contains(document.activeElement))document.activeElement.blur()
  trace("Combat started. Keyboard released. Menus paused.")
 }else{
  const card=store.card
  if(card.deferred){
   const current=card.owner===card.deferred.owner
   if(current){Object.assign(card,card.deferred);card.applied++}
   card.deferred=null
   trace(current?"Applied the final layout once.":"Run changed. Discarded queued layout.",0,0,card)
   if(s!==card)trace("Combat ended.")
  }else trace("Combat ended. No changes queued.")
 }
 draw()
}
function submit(){
 if(topic==="cv"){
  const found=["arrows","repairs","food"].indexOf(s.find.toLowerCase().trim())
  s.result=found<0?"Try Arrows, repairs or food.":"Found · "+vendors[found]
  trace(s.result,1)
 }else{
  const valid=links.includes(s.draft)
  if(valid&&s.draft===s.saved){s.result="Already saved.";trace(s.result);draw();return}
  if(valid)s.saved=s.draft
  s.result=valid?"Item rule saved.":"Choose a valid item link. Draft preserved."
  trace(s.result,valid?1:0,valid?1:0)
 }
 draw()
}
function changeScope(){
 s.owner++
 s.note=""
 if(topic==="ddt"){s.draft="";s.saved="";s.result="Character changed. Focus the item field again.";s.insertOwner=null}
 trace("Scope changed. Old requests can no longer apply.")
}
$("screen").onmousedown=e=>{if(e.target.closest('[data-do="reveal"]'))e.preventDefault()}
$("screen").onclick=e=>{
 const b=e.target.closest("button")
 if(!b)return
 const op=b.dataset.do,key=b.dataset.id,n=+key,v=variant(b)
 let target=null,reset=false
 if(["choose","more","vendors","gear","inspect","note","verdict","diagnostic"].includes(op)){
  if(combat){trace("Menus paused during combat.");return}
  if(op==="inspect"){s.item=n;draw();return popup(op,get(panel(v),keyFor(b)),key)}
  if(op==="vendors"){s.pick="";s.index=0}
  if(op==="more")trace("Opened More · "+name(n)+". Current step preserved.",1)
  return popup(op==="more"?"menu":op,b,key,e.detail>0)
 }
 switch(op){
 case "retry":s.condition="ready";$("fault").value="ready";trace("Recovered the previous view.");break
 case "reopen":s.closed=false;trace("Reopened without taking keyboard input.");break
 case "close":
  if(topic==="card"){changeLayout("closed");break}
  if(s.moving)cancelMove()
  s.closed=true;s.insertOwner=null;trace("View closed. The host session continues.");break
 case "large":case "wide":changeLayout(op);break
 case "switch":changeScope();break
 case "reveal":
  if(b.getAttribute("aria-expanded")==="true"){
   focus(panel(v),token("jump",n));reveal(b.closest(".entry"),false)
  }else{reveal(b.closest(".entry"));focus(panel(v),token("expand",n))}
  return
 case "expand":
  if(s.expanded.has(n))s.expanded.delete(n);else s.expanded.add(n)
  trace((s.expanded.has(n)?"Expanded ":"Collapsed ")+name(n)+". Current step preserved.",1)
  break
 case "jump":jump(n);break
 case "step":jump(...key.split("-"));break
 case "clear":s.q="";s.page=0;target=fieldKey("q");reset=true;break
 case "page":choosePage(n);target=token(v==="prior"?"more":"jump",filtered()[s.page*14]);reset=true;break
 case "done":s.moving=null;trace("Position saved.",1,1);break
 case "cancelMove":cancelMove();break
 case "find":case "save":submit();return
 case "mode":s.layout=key;break
 case "link":case "insert":
  if(op==="link"&&!e.shiftKey){trace("Shift-click to insert a link.");return}
  if(s.insertOwner!==s.owner){trace("Focus the current item field first.");return}
  s.draft=links[n];s.result="Press Enter or Save to commit.";target=fieldKey("draft");trace("One link inserted. Saved value unchanged.");break
 case "notice":s.live=!s.live;s.preview=false;break
 case "preview":if(!s.live)s.preview=true;else trace("Live notice preserved.");break
 case "sort":s.order=s.order==="profit"?"name":"profit";break
 case "sale":s.detail=n;trace("Selected record "+n,1);break
 case "scan":s.rescans++;trace("Rescanned. Selection follows record ID.",1);break
 }
 draw(target,v,reset)
 if(e.detail>0&&["jump","step","page","expand","reopen"].includes(op)&&document.activeElement.matches("button"))document.activeElement.blur()
}
$("screen").oninput=e=>{
 const k=e.target.dataset.field
 if(!k)return
 s[k]=e.target.value
 if(k==="q"||k==="quality"){s.page=0;draw(null,variant(e.target),true)}
}
$("screen").addEventListener("focusin",e=>{
 const el=e.target
 if(el.dataset.field==="draft")s.insertOwner=s.owner
 if(el.dataset.do==="reveal")reveal(el.closest(".entry"))
})
$("screen").addEventListener("focusout",e=>{
 const row=e.target.closest(".entry")
 if(row&&!row.contains(e.relatedTarget))reveal(row,false)
})
function leave(){
 if(s.moving){cancelMove();draw();return}
 s.insertOwner=null
 document.activeElement.blur()
 trace("Keyboard released. Press W to check movement.")
}
$("screen").onkeydown=e=>{
 const el=e.target,key=e.key
 if(key==="Escape"){e.preventDefault();leave();return}
 if(key==="Enter"&&["draft","find"].includes(el.dataset.field)){e.preventDefault();if(!e.repeat)submit();return}
 if(e.repeat&&el.matches("button")&&["Enter"," "].includes(key)){e.preventDefault();return}
 const row=el.closest(".entry")
 if(!row||combat)return
 const v=variant(row),items=all(".entry",panel(v)),i=items.indexOf(row)
 const delta={ArrowUp:-1,ArrowDown:1,PageDown:1,PageUp:-1}[key]
 if(delta){
  e.preventDefault()
  if(key.startsWith("Page")){
   choosePage(s.page+delta)
   draw(token(v==="prior"?"more":"jump",filtered()[s.page*14]),v,true)
  }else items[(i+delta+items.length)%items.length].querySelector(".jump").focus()
 }else if(key==="ArrowRight"||key==="ArrowLeft"){
  e.preventDefault()
  const controls=all("button",row).filter(x=>x.offsetWidth)
  controls[(controls.indexOf(el)+(key==="ArrowRight"?1:-1)+controls.length)%controls.length].focus()
 }
}
document.addEventListener("focusin",e=>set("focus","Focus · "+(e.target.getAttribute("aria-label")||e.target.innerText?.trim().slice(0,45)||e.target.id)))
document.addEventListener("focusin",e=>{if(s&&topic==="ddt"&&!$("screen").contains(e.target))s.insertOwner=null})
document.addEventListener("focusout",()=>set("focus","Focus · none"))
document.addEventListener("keydown",e=>{
 if(!layer&&s.moving&&e.key==="Escape"){cancelMove();draw();return}
 if(!layer&&!e.defaultPrevented&&!e.ctrlKey&&!e.metaKey&&!e.altKey&&!e.target.matches("input,select,textarea")&&["w","a","s","d"," "].includes(e.key.toLowerCase())&&!(e.key===" "&&e.target.matches("button")))set("moves",++moves+" movement keys")
})
$("game").onclick=()=>{$("game").blur();trace("Game sample active. Press W, A, S, D or Space.")}
$("variants").onclick=e=>{if(e.target.dataset.design){design=e.target.dataset.design;draw();url()}}
$("topics").onclick=e=>{if(e.target.dataset.topic){load(e.target.dataset.topic+"/"+design);url()}}
function url(){history.replaceState(null,"","#"+topic+"/"+design)}
$("outlines").onchange=()=>draw()
$("reset").onclick=()=>{$("outlines").checked=false;init();load(topic+"/"+design)}
$("combat").onclick=toggleCombat
$("refresh").onclick=()=>{trace("Refreshed the active view.",1);draw()}
$("fault").onchange=e=>{s.condition=e.target.value;draw()}
$("client").onchange=draw.bind(null,null,null,false)
for(const el of all(".tools select,.tools input"))el.onchange=()=>draw()
function cancelMove(){
 Object.assign(s,s.moving);s.moving=null;trace("Position restored. No write.")
}
function positionHUD(){
 const node=$("screen").querySelector(".demo")
 const stage=$("stage").getBoundingClientRect(),rect=node.getBoundingClientRect()
 const limit=(value,span)=>Math.sign(value)*Math.min(Math.abs(value),Math.max(0,span/2-6))
 s.x=limit(s.x,stage.width-rect.width);s.y=limit(s.y,stage.height-rect.height)
 node.style.transform="translate("+s.x+"px,"+s.y+"px)"
 node.querySelector(".head")?.classList.add("draggable")
}
document.addEventListener("pointerdown",e=>{
 if(e.button||e.target.closest("button"))return
 const handle=e.target.closest(".draggable,#sheet .bar")
 if(!handle)return
 const hud=handle.classList.contains("draggable")
 if(hud&&(s.locked||!e.shiftKey)){trace(s.locked?"HUD locked. Unlock in settings.":"Hold Shift to move.");return}
 const el=hud?handle.closest(".demo"):sheet
 const box=el.getBoundingClientRect(),bounds=hud?$("stage").getBoundingClientRect():{x:0,y:0,width:innerWidth,height:innerHeight}
 if(hud&&!s.moving)s.moving={x:s.x,y:s.y}
 const x=box.x-bounds.x-(bounds.width-box.width)/2,y=box.y-bounds.y-(bounds.height-box.height)/2
 handle.setPointerCapture(e.pointerId)
 handle.onpointermove=m=>{
  if(!handle.hasPointerCapture(m.pointerId))return
  const span=(n,d)=>Math.max(-d,Math.min(d,n))
  const dx=span(x+m.clientX-e.clientX,Math.max(0,(bounds.width-box.width)/2-5)),dy=span(y+m.clientY-e.clientY,Math.max(0,(bounds.height-box.height)/2-5))
  el.style.transform="translate("+dx+"px,"+dy+"px)"
  if(hud){s.x=dx;s.y=dy}
 }
 handle.onpointerup=()=>{handle.onpointermove=null;if(hud)draw()}
})
window.addEventListener("resize",()=>{if(layer)sheet.style.transform="";if(topic==="cv"&&!layer)draw()})
window.addEventListener("hashchange",()=>load(location.hash.slice(1)))
init()
load(location.hash.slice(1))
