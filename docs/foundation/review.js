"use strict"
const $=id=>document.getElementById(id)
const esc=v=>String(v).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;")
const on=(id,fn)=>{if($(id))$(id).onclick=fn}
const names={
 merchant:["Merchant","One approval, one bundle","Check what happens when the price changes or another request arrives. All amounts and results are fictional.","Try a price change","Review one bundle, approve it, then change the price before submitting."],
 baseline:["Current UX","Where the experience diverges","Reconstructed v1.0.16 flows from the first eight audit findings. These are interactive comparisons, not client captures.","Compare the paths","Open a registered group, a shared form and a host control. Compare how an edit reads, writes and cancels."],
 import:["Import a plan","Practice a plan import","Try /lttcheck17 in game. The combined layout uses two sample codes, TRAIL-17 and RIVER-24. Your draft follows you when you switch designs.","Try a bad paste","Enter an invalid code, switch layouts, then try TRAIL-17. Oversized drafts start at 81 bytes."],
 starter:["Starter","Start with a supply tracker","Simulate a project with saved settings or a temporary tracker. Inspect the package only if you need to.","Change the setup","Build once, then change the simulated package. The feature and screens should stay the same."],
 profiles:["Settings","One Profiles page","Every managed starter uses the same six controls. Only this page asks for confirmation.","Test recovery","Switch profiles, change a setting and reload. Try a missing dependency, then restore the original package."],
 input:["Input safety","Keep movement and chat available","Compare simulated combat reuse with intended behavior. This browser never intercepts game input.","Test a reopening","Open the menu, press Escape, enter combat, then try to reopen it. Type in chat afterward."]
}
const texts={
 en:["Review one bundle","Cancel","Import plan","Recent plans","Show low stock","Close report","Copy report","Switch profile"],
 de:["Ein einzelnes Bündel überprüfen","Abbrechen","Prüfplan importieren","Zuletzt verwendete Prüfpläne","Niedrige Bestände anzeigen","Bericht schließen","Bericht kopieren","Aktives Profil wechseln"],
 ru:["Проверить одну связку стрел","Отмена","Импортировать план","Недавние планы проверок","Показать нехватку припасов","Закрыть отчёт","Копировать отчёт","Сменить профиль"],
 zh:["检查一捆箭矢","取消","导入测试计划","最近使用的测试计划","显示库存不足的物品","关闭报告","复制报告","切换配置文件"]
}
const t=i=>texts[$("language").value][i]
const button=(id,label,primary=false,disabled=false)=>`<button id="${id}" ${primary?'class="primary"':''} ${disabled?"disabled":""}>${esc(label)}</button>`
const field=(label,detail,action)=>`<div class="row"><div><b>${esc(label)}</b>${detail?`<small>${esc(detail)}</small>`:""}</div>${action}</div>`
const note=(text,style="")=>`<div class="note ${style}">${esc(text)}</div>`
const panel=(name,sub,body,actions="",wide=false)=>`<div class="window ${wide?"wide":""}"><div class="bar"><b>${esc(name)}</b><small>${esc(sub)}</small></div><div class="content">${body}</div>${actions?`<div class="actions">${actions}</div>`:""}</div>`
const select=(id,label,values,current,empty="")=>`<select id="${id}" aria-label="${esc(label)}">${empty?`<option value="">${esc(empty)}</option>`:""}${values.map(v=>`<option ${current===v?"selected":""}>${esc(v)}</option>`).join("")}</select>`
const options={native:"Native load event",ace:"AceAddon · AceEvent",foundry:"Foundry Events · Lifecycle",late:"Login already fired",host:"Host store",existing:"Existing Foundry.DB",legacy:"Minor 16 · legacy route",bridge:"M3 · registration pending",missing:"Missing CallbackHandler",stale:"Incompatible module version",conflict:"Two possible owners"}
const blocked=()=>["missing","stale","conflict","bridge"].includes($("loader").value)
const scenario=()=>["native","ace","foundry","late"].includes($("loader").value)
const defaults=()=>({profile:'Default',profiles:{Default:true,Aster:false,Raids:true,Travel:false}})
let saved=defaults()
let topic="merchant", variant="a", compare=false, s, log, closing
function record(message,events=0){
 $("status").textContent=message
 s.events+=events
 log.unshift(message)
 $("trace").innerHTML=log.slice(0,5).map(x=>`<li>${esc(x)}</li>`).join("")
 for(const k of ["events","writes","dispatch"])$(k).textContent=s[k]
}
function reset(){
 if($("decision").open)$("decision").close()
 $("reportPane")?.remove()
 log=[]
 s={writes:0,dispatch:0,events:0,price:5,units:200,stock:3,order:"ready",epoch:0,plans:["TRAIL-17","RIVER-24"],draft:"",recent:false,step:1,imported:"",temporary:false,built:false,...saved,combat:false,surface:0,section:"01",enabled:true,selected:"Arcanite",search:"",reverse:false}
 render()
 record("Ready · fictional data only")
}
function modal(title,body,accept,run,extra="",cancel=()=>record("Cancelled · no changes")){
 const d=$("decision"),invoker=document.activeElement
 if(d.open)return record("Busy · request deferred")
 d.innerHTML=`<div class="bar"><b id="question">${esc(title)}</b></div><div class="content">${body}${extra}</div><div class="actions">${button("decline",t(1))}${accept?button("accept",accept,true):""}</div>`
 let done=false
 closing=fn=>{
  if(done)return
  done=true;d.close();fn()
  const target=$(invoker.id)
  const next=target&&!target.disabled?target:$("new")||$("cancelRequest")||$("complete")||$("chat")
  next?.focus()
 }
 on("accept",()=>closing(run))
 on("decline",()=>closing(cancel))
 d.oncancel=e=>{e.preventDefault();closing(cancel)}
 stressLabels(d);d.showModal();$("decline").focus()
}
const arrow=`<svg viewBox="0 0 72 72" aria-hidden="true"><rect x="1" y="1" width="70" height="70" rx="9" fill="#142228" stroke="#9e966a" stroke-width="2"/><path fill="#324843" d="M6 38 43 5H26L6 22zM16 66 67 15v17L35 66Z"/><g transform="rotate(31 35 36)"><path stroke="#cba066" stroke-width="3" d="M23 17 31 57M35 14v43M46 17 39 58"/><path fill="#cad4d6" d="m23 8 6 13-6-3-5 5zM35 4l6 14-6-3-6 3zM48 7l3 16-5-4-6 2z"/><path fill="#804b30" stroke="#dfaa60" stroke-width="2" d="M20 32h30l-6 28-8 6-10-6z"/><path fill="none" stroke="#f1ce87" stroke-width="2" d="M21 37h28M24 48l12 8 10-8M31 42l5 6 5-6"/></g></svg>`
function merchant(){
 const quote=s.quoted||s
 const price=quote.price,units=quote.units,ok=price!=null&&s.stock>0&&s.order==="ready"
 const cost=price==null?"Unknown":price+"s ("+price*100+"c)"
 const expired=s.stock==null?"Stock unknown. Refresh before reviewing.":s.stock===0?"Out of stock.":price==null?"Price unknown. Refresh before reviewing.":"Only one bundle can be approved at a time."
 const states={ready:expired,approved:"Approved for one bundle only. Check the quote again before submitting.",pending:"Submitted once · awaiting a merchant result.",partial:"100 arrows confirmed · remaining quantity unresolved. No automatic retry.",confirmed:units+" "+(units===1?"arrow":"arrows")+" confirmed. The other two bundles are unapproved.",closed:"Merchant closed. Previous approvals have expired.",cancelled:"Request cancelled. No purchase was submitted."}
 const primary=s.order==="approved"?button("send","Simulate submit",true):["pending","partial"].includes(s.order)?(s.order==="pending"&&units>100?button("partial","Confirm 100 arrows"):"")+button("complete",s.order==="partial"?"Confirm remainder":"Confirm full bundle",true):s.order==="ready"?button("ask",t(0),true,!ok):button("new","New request")
 $("screen").innerHTML=panel("Restock arrows","Closest Vendor",`<div class="item">${arrow}<div><div class="over">Requested at the merchant</div><h2>${units*3} arrows</h2><p>3 bundles × ${units} ${units===1?"arrow":"arrows"} · ${cost} per bundle</p></div></div><div class="box">
 ${field("Full request","3 bundles",`<b class="coin">${price==null?"Unknown":price*3+"s ("+price*300+"c)"}</b>`)}
 ${field("This decision","1 bundle · "+units+(units===1?" arrow":" arrows"),`<b class="coin">${cost}</b>`)}
 ${field("Available stock",s.quoted?"At submission":price==null?"Quote unavailable":"Quote checked just now",`<span>${quote.stock==null?"Unknown":quote.stock+" bundles"}</span>`)}
 </div>${note(states[s.order],ok||s.order==="confirmed"?"":"warn")}`,button("cancelRequest",t(1),false,!["ready","approved"].includes(s.order))+primary)
 $("lab").innerHTML=button("requote","Change price")+button("unknown","Unknown price")+button("stock","Change stock")+button("units","Change bundle size")+button("closeMerchant","Close merchant")+button("late","Replay old approval")+button("nativePrompt","Inspect native boundary")
 function invalidate(msg,closed=false){
  s.epoch++
  if(s.quoted){render();record("Market changed · submitted quote retained",1);return}
  if(!["pending","partial","confirmed","cancelled"].includes(s.order))s.order=closed?"closed":"ready"
  render();record(msg,1)
 }
 function end(){s.order="cancelled";invalidate("Cancelled · request settled")}
 function close(){invalidate("Merchant closed · pending approval cancelled",true)}
 function authorize(epoch){
  if(epoch!==s.epoch||s.order!=="ready"||!ok)return record("Old approval rejected · no submission")
  s.order="approved";s.allowed=epoch;render();record("Approved once · no submission yet")
 }
 function reprice(){s.price=price===5?6:5;invalidate("Price changed · prior quote invalidated")}
 on("cancelRequest",end)
 on("ask",()=>{
  const epoch=s.epoch
  s.last=epoch
  modal("Approve one bundle?",`<h2>${units} ${units===1?"arrow":"arrows"} · ${cost}</h2><p>Don’t Do That · approval requested by Closest Vendor</p><p>The other two bundles stay unapproved. A changed price cancels this approval.</p>`,"Approve "+cost,()=>authorize(epoch),`<div class="box row"><div>Simulate an interruption</div>${button("compete","Another request")}${button("closeVendor","Close merchant")}${button("newPrice","Change quote")}</div><div id="busy" role="status"></div>`,()=>invalidate("Decision cancelled · a new approval is required"))
  on("compete",()=>{if($("busy").textContent)return;$("busy").textContent="Second request deferred. This question stays active.";record("Second owner notified of deferral",1)})
  on("closeVendor",()=>closing(close))
  on("newPrice",()=>closing(reprice))
 })
 on("send",()=>{if(s.order!=="approved"||s.allowed!==s.epoch)return;s.quoted={price,units,stock:s.stock};s.order="pending";s.dispatch++;render();record("Submitted once · awaiting evidence")})
 on("new",()=>{s.quoted=null;s.order="ready";invalidate("Fresh request · previous authorization cleared")})
 on("unknown",()=>{s.price=null;invalidate("Price unavailable · approval blocked")})
 on("stock",()=>{s.stock=s.stock===3?null:s.stock===null?0:3;invalidate("Stock changed · check availability")})
 on("units",()=>{s.units=s.units===200?1:200;invalidate("Bundle changed · prior approval expired")})
 on("requote",reprice);on("closeMerchant",close)
 on("late",()=>authorize(s.last==null?s.epoch-1:s.last))
 for(const key of ["partial","complete"])on(key,()=>{if(s.order!=="pending"&&!(key==="complete"&&s.order==="partial"))return;s.order=key==="partial"?key:"confirmed";render();record("Result recorded once",1)})
 on("nativePrompt",()=>modal("Native purchase boundary",note("The addon keeps the actual merchant prompt and transaction. This fixture has no purchase action.")))
}
const exampleNames=["CT · Plan import","CT · Run history","KT · Bag marks","KT · Auctionator","CV · Vendor HUD","CT · Tracker","ST · Report","ST · Opportunities"]
function baseline(){
 const k=s.section
 const registered=["02","03","04"].includes(k)
 const mode=registered?"Registered Ace group":k==="05"||k==="06"?"LTT + host workaround":"Host-built UI"
 const actions=["Paste a plan · abandon invalid text","Ask before deleting a test run","Select bags independently","Check a provider option","Select another vendor","Expand a step in a plan","Open a different report","Find an opportunity"]
 const why=["The editor and fallback use two different implementations.","An LTT frame can still open an Ace confirmation.","Choice cards already use LTT. Location checkboxes still belong to Ace.","The LTT index leads to registered provider fields.","The host reads pooled controls and hides scrollbars.","The host handles paging, resizing and focus cleanup.","The host owns borders, resizing and navigation cards.","The host owns the search box, sort trigger and two row lists."]
 const i=Number(k)-1
 $("lab").innerHTML=select("example","Audit example",exampleNames,exampleNames[i])+button("shared","Compare shared form")+button("original","View current path")
 $("example").onchange=e=>{s.section=String(e.target.selectedIndex+1).padStart(2,"0");s.shared=false;s.enabled=true;render();record("Opened UX"+s.section)}
 on("shared",()=>{s.shared=true;render();record("Proposed composition · edited by the same host")})
 on("original",()=>{s.shared=false;render();record("Current reconstruction")})
 const choices=`<div class="flex">${exampleNames.map((v,j)=>`<button aria-pressed="${i===j}" id="u${j}" aria-label="${v}">${String(j+1).padStart(2,"0")}</button>`).join("")}</div>`
 let example=""
 if(k==="01")example=`<label>Plan code <textarea id="sample" placeholder="TRAIL-17"></textarea></label><div class="flex">${button("back",t(1))}${button("use",t(2))}</div>`
 if(k==="02")example=field("Winter circuit","Saved run",button("deleteRun","Delete run"))
 if(k==="03"||k==="04"){
  const items=k==="03"?["Bags","Bank","Keyring"]:["Auctionator","Record debug information"]
  example=items.map((item,j)=>{
   const tick=`<input type="checkbox" id="check${j}" aria-label="${item}" ${(s[item]??true)?"checked":""} ${s.offline&&k==="04"&&j===0?"disabled":""}>`
   return s.shared?field(item,"",tick):`<div class="row"><label>${tick} ${item}</label></div>`
  }).join("")
  if(k==="04")example+=field(s.offline?"Era · provider unavailable":"Forever · provider available","",button("client","Switch client"))
 }
 if(k==="05"||k==="06")example=field(k==="05"?"Bowyer · 93 yd":"Test step 4",s.enabled?"Collapsed":"Expanded",button("fold",k==="05"?"Other vendors":"Toggle steps"))+(s.enabled?"":field(k==="05"?"Fletcher · 123 yd":"4.1 · Verify search","",button("jump","Select")))
 if(k==="07")example=field("Report",s.report||"Today",select("report","Report",["Today","Sell","Buy to Resell"],s.report))
 if(k==="08")example=`<div class="row"><input type="search" id="search" placeholder="Filter items" aria-label="Filter items" value="${esc(s.search)}">${button("sort","Profit "+(s.reverse?"↑":"↓"))}</div><div id="items"></div>`
 $("screen").innerHTML=panel(exampleNames[i],s.shared?"Shared form · proposal":mode,choices+`<div class="over">UX${k} · ${actions[i]}</div><div class="box ${s.shared?"":"prior"}">${example}</div>`+note(why[i]))
 exampleNames.forEach((v,j)=>on("u"+j,()=>{$("example").selectedIndex=j;$("example").dispatchEvent(new Event("change"))}))
 on("back",()=>{$("sample").value="";record("Draft discarded")})
 on("use",()=>{if($("sample").value!=="TRAIL-17")return record("Invalid plan · draft kept");s.writes++;$("sample").value="";record("Plan imported")})
 on("deleteRun",()=>modal(s.shared?"Delete this run?":"Ace confirmation","Delete Winter circuit from saved history?","Delete",()=>{s.writes++;$("deleteRun").disabled=true;record("One simulated deletion")}))
 on("fold",()=>{s.enabled=!s.enabled;render();record(s.enabled?"Collapsed":"Expanded")})
 on("jump",()=>record("Selection changed · no transaction"))
 on("client",()=>{s.offline=!s.offline;render();record(s.offline?"Unavailable · value preserved":"Provider active")})
 if($("report"))$("report").onchange=e=>{s.report=e.target.value;render();record("Selected "+s.report)}
 for(const el of $("screen").querySelectorAll('input[type=checkbox]'))el.onchange=()=>{s[el.ariaLabel]=el.checked;s.writes++;record("One edit to "+el.ariaLabel)}
 if($("search")){
  const draw=()=>{
   const rows=[["Arcanite",14],["Dreamfoil",9],["Copper ore",3]].filter(([n])=>n.toLowerCase().includes(s.search.toLowerCase()))
   if(s.reverse)rows.reverse()
   $("items").innerHTML=rows.map(([n,c])=>field(n,c+"s",button(n.replace(" ",""),s.selected===n?"Selected":"Select"))).join("")||note("No matches")
   rows.forEach(([n])=>on(n.replace(" ",""),()=>{s.selected=n;draw();record(n+" selected")}))
  }
  $("search").oninput=e=>{s.search=e.target.value;draw()}
  on("sort",()=>{s.reverse=!s.reverse;draw();record("Sorted · selection retained")});draw()
 }
}
function report(){
 const back=topic==="import"&&$("draft")?"draft":document.activeElement.id
 const practice=topic==="import"
 const body=practice?"Imported plans · "+s.writes+(back==="draft"?"\nPress Escape to return to your draft.":"\nPress Escape to close."):"Iron arrows · 600 requested\nPrice · 5s per bundle\nMerchant · [redacted]"
 if($("reportPane")){
  $("copyText").value=body
  return $("copyText").focus()
 }
 $("stage").insertAdjacentHTML("afterend",`<section id="reportPane" class="stack"><h2>${practice?"Practice report":"Supply report · redacted"}</h2><textarea id="copyText" readonly aria-label="Report text">${body}</textarea><div class="flex">${button("highlight","Select all")}${button("closeReport",t(5))}</div></section>`)
 on("highlight",()=>{$("copyText").select();record("Selection ready · use your system copy shortcut")})
 on("closeReport",()=>{
  const returnFocus=$("reportPane").contains(document.activeElement)
  $("reportPane").remove()
  if(returnFocus)$(back)?.focus()
  record("Report closed · draft retained")
 })
 $("copyText").focus()
}
document.addEventListener("keydown",e=>{
 if(e.key==="Escape"&&!$("decision").open&&$("closeReport"))$("closeReport").click()
})
function importPlan(){
 const size=()=>new TextEncoder().encode(s.draft).length
 function feedback(){
  if(!s.draft)return s.imported?"Imported · "+s.imported+" · "+s.writes+" saved for this session":"Paste a code or choose a recent plan."
  if(size()>80)return "Too large · 80 bytes maximum."
  if(!s.plans.includes(s.draft))return "Invalid code. Try TRAIL-17 or RIVER-24."
  if(s.imported===s.draft)return "Already imported · "+s.draft
  return s.draft==="TRAIL-17"?"Trail supplies · 7 checks · ready to import":"River crossing · 4 checks · ready to import"
 }
 const ready=()=>s.plans.includes(s.draft)&&s.imported!==s.draft
 function entry(id){
  const recent=select("recent"+id,t(3),s.plans,s.draft,"Choose a recent plan")
  const title=`<div class="over">${t(3)}</div>`
  const paste=`<label>Plan code<textarea id="draft${id}" aria-describedby="response${id}" placeholder="TRAIL-17" spellcheck="false">${esc(s.draft)}</textarea></label>`
  const confirm=`<div id="response${id}" role="status" class="note ${s.draft&&!s.plans.includes(s.draft)?"bad":""}">${feedback()}</div><div class="flex">${button("back"+id,t(1))}${button("commit"+id,t(2),true,!ready())}</div>`
  const v=id||variant
  if(v==="a")return (compare?"":"<p>Type TRAIL-17. Open the practice report and press Escape. Your cursor should return to the code. Import it twice. Only the first attempt should work.</p>")+title+recent+paste+confirm
  if(v==="b")return paste+button("toggle"+id,(s.recent?"▾ ":"▸ ")+t(3))+(s.recent?recent:"")+confirm
  return s.step===1?title+recent+button("paste"+id,s.draft?"Review draft":"Paste a code",true)+button("back"+id,t(1)):button("first"+id,"← Choose source")+paste+confirm
 }
 const list=compare?["a","b","c"]:[""]
 $("screen").innerHTML=compare?`<div class="compare">${list.map(id=>`<section class="option"><h3>${id.toUpperCase()} · ${({a:"Combined",b:"Expandable",c:"Two steps"})[id]}</h3>${entry(id)}</section>`).join("")}</div>`:panel("Import a plan","Practice only",entry("")+button("openReport","Open practice report"))
 $("lab").innerHTML=button("fill","Use valid sample")+button("big","Try 81 bytes")+(compare?button("openReport","Open practice report"):"")
 for(const key of list){
  if($("toggle"+key))$("toggle"+key).setAttribute("aria-expanded",s.recent)
  if($("recent"+key))$("recent"+key).onchange=e=>{s.draft=e.target.value;if(s.draft)s.step=2;render();$("draft"+key)?.focus();record("Recent plan · still a draft")}
  if($("draft"+key))$("draft"+key).oninput=e=>{
   s.draft=e.target.value
   for(const x of list)if($("draft"+x)){
    if(key!==x)$("draft"+x).value=s.draft
    $("response"+x).textContent=feedback()
    $("response"+x).classList.toggle("bad",!!s.draft&&!s.plans.includes(s.draft))
    $("commit"+x).disabled=!ready()
    if($("recent"+x))$("recent"+x).value=s.draft
   }
  }
  on("toggle"+key,()=>{s.recent=!s.recent;render();$("toggle"+key).focus()})
  on("paste"+key,()=>{s.step=2;render();$("draft"+key).focus()})
  on("first"+key,()=>{s.step=1;render();$("paste"+key).focus()})
  on("back"+key,()=>{s.step=1;s.draft="";render();record("Cancelled · draft removed")})
  on("commit"+key,()=>{if(!ready())return;s.writes++;s.imported=s.draft;s.draft="";render();$("draft"+key).focus();record("Imported one plan · duplicate submit blocked")})
 }
 for(const key of ["fill","big"])on(key,()=>{s.step=2;s.draft=key==="big"?"x".repeat(81):"TRAIL-17";render();record(feedback())})
 on("openReport",report)
}
function starter(){
 const key=$("loader").value
 let result=note("Preview only · generate to inspect the package.")
 if(s.built){
  if(blocked())result=note(options[key]+" · stopped before writing a file. Restore the required service or identify the existing owner.","warn")
  else result=`<div class="box">${field("SupplyTrail","Era 11509 · Forever 16001","Two manifests")}${field("Startup",options[key],"One handler")}${field("Stored settings",s.temporary?"None":scenario()?"AceDB + CallbackHandler":options[key],s.temporary?"Temporary":"Host owned")}${field("Checks","Login · input · cleanup · inventory","Generated")}</div><details><summary>Inspect generated files and checks</summary><p>SupplyTrail_Vanilla.toc · SupplyTrail_Camelot.toc · Startup.lua · Main.lua · Locales.lua · Versions.lua</p><p>tests/test_tracker.lua · login once, verify row count and release events${s.temporary?"":", switch and reload profiles"}</p></details>${note("Same tracker source · "+(s.temporary?"no database":"settings retained")+" · no live files written") }`
 }
 $("screen").innerHTML=panel("New addon","Author preview",`<h2>SupplyTrail</h2><p>Build a supply tracker${s.temporary?" for this session.":" and remember my settings."}</p><div class="box">${field("Iron arrows","600 needed","200 in bags")}${field("Morning dew","12 needed","12 in bags")}</div><label><input id="temporary" type="checkbox" ${s.temporary?"checked":""}> Temporary tracker only</label>${result}`,button("generate",s.built?"Rebuild":"Generate project",true))
 $("lab").innerHTML=button("rollback","Restore default package")+button("viewSettings","Try settings",false,s.temporary)
 on("generate",()=>{s.built=true;render();record(blocked()?"No files changed":"Simulated build · no feature code changes",1)})
 $("temporary").onchange=e=>{s.temporary=e.target.checked;s.built=false;render()}
 on("rollback",()=>{$("loader").value="native";s.built=true;render();record("Default restored · same source")})
 on("viewSettings",()=>change("profiles"))
}
function profiles(){
 const key=$("loader").value
 const active=s.profile, names=Object.keys(s.profiles), other=names.filter(n=>n!==active)
 const personal=active==="Aster"?"Default":"Aster"
 const unavailable=blocked()||key==="existing"
 const block=label=>`<div class="over">${label}</div>`
 let content=note("Profile management is unavailable. "+options[key]+". Your saved data is unchanged.","warn")
 if(!unavailable)content=block("Current Profile")+`<div class="box">${field(active,"Switch to "+personal+".",button("switch",t(7)))}${field("Reset Profile","Restore this profile to addon defaults.",button("resetProfile","Reset Profile"))}</div>`+
 block("Choose a profile")+`<div class="box">${field("New","Create a profile with default settings.",'<div class="flex"><input id="name" size="14" placeholder="Profile name" aria-label="New profile">'+button("create","Okay")+'</div>')}${field("Existing Profiles","Settings apply to everyone using this profile.",select("existing","Existing Profiles",names,active))}</div>`+
 block("Manage profiles")+`<div class="box">${field("Copy From","Replace this profile’s settings.",select("copy","Copy From",other,"","Choose profile"))}${field("Delete a Profile","Only unused profiles can be deleted.",select("delete","Delete a Profile",other.filter(n=>!["Default","Aster"].includes(n)),"","Choose profile"))}</div>`
 $("screen").innerHTML=panel("Profiles","SupplyTrail",content,"",true)
 $("lab").innerHTML=`<label><input type="checkbox" id="pref" ${s.profiles[active]?"checked":""} ${blocked()?"disabled":""}> ${t(4)}</label><label><input type="checkbox" id="unrelated" ${s.compact?"checked":""}> Compact view for this session</label>`+button("reload","Reload example")+button("readOnly","Read a report")
 $("unrelated").onchange=e=>{s.compact=e.target.checked;record("Session layout · "+(s.compact?"compact":"comfortable"))}
 $("pref").onchange=e=>{s.profiles[active]=e.target.checked;s.writes++;render();record("One write to "+active,1)}
 on("reload",()=>{saved=JSON.parse(JSON.stringify(saved));Object.assign(s,saved);render();record("Reloaded · "+active+" · data retained",1)})
 on("readOnly",report)
 if(unavailable)return
 const apply=(fn,msg)=>{fn();saved.profile=s.profile;s.writes++;render();record(msg,1)}
 const confirm=(op,who,detail,fn)=>modal(op+" profile?",`<h2>${esc(who)}</h2><p>${esc(detail)}</p>`,op,()=>apply(fn,op+" · one operation"),"",()=>{render();record("Cancelled · "+active+" unchanged")})
 function changeTo(n){confirm("Switch",n,"Leave "+active+" and use the settings in "+n+"?",()=>s.profile=n)}
 on("switch",()=>changeTo(personal))
 on("resetProfile",()=>confirm("Reset",active,"Restore default settings for everyone sharing this profile?",()=>s.profiles[active]=true))
 $("existing").onchange=e=>changeTo(e.target.value)
 $("copy").onchange=e=>{const n=e.target.value;if(n)confirm("Copy",n,"Replace settings in "+active+" with those from "+n+"?",()=>s.profiles[active]=s.profiles[n])}
 $("delete").onchange=e=>{const n=e.target.value;if(n)confirm("Delete",n,"Permanently delete this unused profile?",()=>delete s.profiles[n])}
 on("create",()=>{
  const n=$("name").value.trim()
  if(!n||n.length>32||n in s.profiles)return record("Use a new name of 1–32 characters.")
  apply(()=>{s.profiles[n]=true;s.profile=n},"Created and activated "+n)
 })
}
function input(){
 $("screen").innerHTML=panel("Other vendors","Input rehearsal",`<div class="box">${field("Borin · 93 yd","Ammo and ranged weapons",button("openMenu","Other vendors"))}${field("Fenna · 123 yd","Selected by mouse or keyboard",button("target","Focus row"))}</div><label>Chat rehearsal<input style="width:100%" id="chat" placeholder="Type after closing the menu" value="${esc(s.chat||"")}"></label>${note(s.combat?"Combat · keyboard navigation suspended.":"No keyboard capture while idle.",s.combat?"warn":"")}`,button("combat",s.combat?"Leave combat":"Enter combat"))
 $("lab").innerHTML=button("v16","Replay v16 issue")+button("train","Review training")
 on("combat",()=>{s.combat=!s.combat;render();record(s.combat?"In combat · no keyboard capture":"Out of combat · ready",1)})
 on("v16",()=>{
  const seen=[]
  let open=true,propagate=true,combat=false
  const show=()=>{if(!combat)propagate=true;open=true}
  function key(k){
   if(!combat){propagate=k!=="Escape";if(!propagate)open=false}
   seen.push(k+" · "+(!open?"hidden":propagate?"passes":"blocked"))
  }
  key("Escape");combat=true;show();["W","Space","1"].forEach(key)
  $("lab").insertAdjacentHTML("beforeend",note("v16 simulated combat reopen · "+seen.join(" → "),"warn"))
  $("screen").querySelector(".content").insertAdjacentHTML("beforeend",note("v16 · "+seen.slice(1).join(" · "),"warn"))
  $("v16").disabled=true;record("Model only · no browser keys blocked",1)
 })
 on("target",()=>{if(s.combat)return record("Row focus suspended in combat");$("target").focus();record("Row focused · Escape returns to chat")})
 $("target").onkeydown=e=>{if(e.key==="Escape")$("chat").focus()}
 $("chat").oninput=e=>{s.chat=e.target.value;record("Chat received input · no addon action")}
 on("openMenu",()=>{
  if(s.combat)return record("Menu deferred in combat · chat and movement remain available")
  modal("Other vendors","Choose Fenna · 123 yd","Select",()=>record("Selected Fenna · no movement"),button("midCombat","Enter combat"))
  on("midCombat",()=>closing(()=>{s.combat=true;render();record("Combat started · menu closed",1)}))
 })
 on("train",()=>modal("Learn Frost Nova?",note("Trainer · 1s · demonstration only"),"Simulate",()=>record("Training request simulated · no purchase")))
}
function change(k){
 history.replaceState(null,"","#"+k)
 topic=k
 for(const b of $("topics").children)b.setAttribute("aria-current",b.dataset.topic===k)
 const [,title,brief,tryIt,hint]=names[k]
 $("headline").textContent=title;$("brief").textContent=brief;$("challenge").textContent=tryIt;$("hint").textContent=hint
 $("eyebrow").textContent=["merchant","baseline"].includes(k)?"Baseline · 1.0.16":"Milestone 1 · design review"
 $("environment").hidden=!["profiles","starter"].includes(k)
 $("variants").hidden=k!=="import"
 reset()
}
// Stress labels in the player window. Developer instrumentation stays in English.
const labels={
 "Approve one bundle?":["Ein Bündel zum Kauf freigeben?","Разрешить покупку одной связки?","确认购买一捆吗？"],
 "Restock arrows":["Pfeilvorrat auffüllen","Пополнить запас стрел","补充箭矢"],
 "Full request":["Gesamte Anforderung","Запрошено всего","请求总量"],
 "This decision":["Diese Genehmigung","Подтверждаемое количество","本次确认"],
 "Available stock":["Verfügbarer Vorrat","Имеется в наличии","可用库存"],
 "Change quote":["Preisangebot ändern","Изменить цену предложения","更改报价"],
 "Close merchant":["Händlerfenster schließen","Закрыть окно торговца","关闭商人窗口"],
 "Simulate submit":["Übermittlung simulieren","Смоделировать отправку","模拟提交"],
 "Another request":["Weitere Anfrage","Другой запрос","另一项请求"],
 "Confirm full bundle":["Ganzes Bündel bestätigen","Подтвердить целую связку","确认整捆"],
 "Plan code":["Code des Prüfplans","Код плана проверки","测试计划代码"],
 "Import a plan":["Einen Prüfplan importieren","Импортировать план проверки","导入测试计划"],
 "Paste a code":["Code einfügen","Вставить код","粘贴代码"],
 "Choose a recent plan":["Zuletzt verwendeten Prüfplan wählen","Выбрать недавний план","选择最近的计划"],
 "Choose profile":["Profil auswählen","Выбрать профиль","选择配置文件"],
 "Existing Profiles":["Vorhandene Profile","Существующие профили","现有配置文件"],
 "Copy From":["Einstellungen kopieren von","Скопировать настройки из","复制自"],
 "Delete a Profile":["Ein Profil löschen","Удалить профиль","删除配置文件"],
 "Reset Profile":["Profil zurücksetzen","Сбросить настройки профиля","重置配置文件"],
 "Switch":["Profil wechseln","Переключить профиль","切换配置文件"],
 "Delete":["Endgültig löschen","Удалить безвозвратно","永久删除"],
 "Copy":["Einstellungen kopieren","Скопировать настройки","复制设置"],
 "Reset":["Zurücksetzen","Восстановить настройки","恢复默认设置"],
 "Other vendors":["Weitere Händler anzeigen","Другие продавцы","其他商人"],
 "Focus row":["Zeile fokussieren","Выделить строку","聚焦此行"],
 "Enter combat":["Kampfbeginn simulieren","Начать бой","进入战斗"],
 "Generate project":["Projekt erstellen","Создать проект дополнения","创建插件项目"]
}
function stressLabels(root){
 const i=["de","ru","zh"].indexOf($("language").value)
 root.lang=$("language").value
 if(i<0)return
 const walker=document.createTreeWalker(root,NodeFilter.SHOW_TEXT)
 while(walker.nextNode()){
  const n=walker.currentNode, key=n.nodeValue.trim()
  if(n.parentElement.tagName==="OPTION"&&!n.parentElement.hasAttribute("value"))continue
  if(Object.hasOwn(labels,key))n.nodeValue=n.nodeValue.replace(key,labels[key][i])
  if(key.startsWith("Approve "))n.nodeValue=key.replace("Approve ",["Kauf bestätigen · ","Подтвердить покупку · ","确认购买 · "][i])
 }
}
function render(){
 const held=document.activeElement.id
 $("service").textContent=options[$("loader").value]+" · simulated only"
 for(const el of document.querySelectorAll("[data-option]"))el.setAttribute("aria-pressed",!compare&&el.dataset.option===variant)
 $("compare").textContent=compare?"Single view":"Compare all"
 $("lab").replaceChildren()
 ;({merchant,baseline,import:importPlan,starter,profiles,input})[topic]()
 stressLabels($("screen"))
 if(topic==="profiles")$("service").textContent+=" · "+(scenario()?"LibStub · CallbackHandler 8 · AceDB 40 · ":"")+s.profile+" · low stock "+(s.profiles[s.profile]?"on":"off")
 if(held&&document.activeElement===document.body){
  const target=$(held)
  if(target&&!target.disabled)target.focus()
  else $("screen").querySelector("button:enabled,textarea,select:enabled")?.focus()
 }
}
$("topics").innerHTML=Object.keys(names).map(k=>`<button data-topic="${k}">${names[k][0]}</button>`).join("")
for(const b of $("topics").children)b.onclick=()=>change(b.dataset.topic)
for(const b of document.querySelectorAll("[data-option]"))b.onclick=()=>{variant=b.dataset.option;compare=false;render()}
on("compare",()=>{compare=!compare;render()})
on("reset",()=>{saved=defaults();compare=false;$("loader").value="native";reset()})
$("loader").onchange=()=>{render();record("Simulation changed · same feature and saved fixture")}
$("language").onchange=render
function display(){
 document.documentElement.style.setProperty("--width",$("width").value+"px")
 document.documentElement.style.setProperty("--scale",parseInt($("scale").value)/100)
 $("stage").className=$("scene").value+($("short").checked?" short":"")+($("clear").checked?" clear":"")
}
for(const id of ["width","scale","scene","short","clear"])$(id).onchange=display
document.addEventListener("focusin",e=>{$("focus").textContent="Focus · "+(e.target.getAttribute("aria-label")||e.target.id||e.target.textContent.trim().slice(0,28))})
display()
const initial=location.hash.slice(1)
change(Object.hasOwn(names,initial)?initial:"merchant")
