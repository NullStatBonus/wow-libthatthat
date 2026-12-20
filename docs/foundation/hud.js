// Fictional run using the category order and step wording of the Closest Vendor core plan.
const $=id=>document.getElementById(id)
const groups=[
 ["Setup",["Check the ClosestVendor version","Turn on Lua errors and debug logging","Isolate bag space warnings","Reload with the test settings"]],
 ["Selling: a real warning, the waypoint, the vendor and the status window",["WoW Forever: make bag space low and click Yes","Classic Era: make bag space low and click Yes","Open that vendor: the waypoint goes away and the vendor is learned","Clear the warning and reload"]],
 ["Learn and find a profession trainer",["Open a profession trainer","Ask for a trainer and click No"]],
 ["Finish",["After the reload, open the same vendor again","Turn test settings off, then check for Lua errors"]]
]
const stocks=[
 ["Food: 37",["Dara · Old Town","Mina · Cathedral Square","Ben · Trade District"]],
 ["Bag space: 51 free",["Fenna · Trade District","Mara · Old Town","Iona · Stormwind Harbor"]],
 ["Durability: 100%",["Torren · Dwarven District","Falk · Trade District","Hallan · Old Town"]]
]
const styles={chevron:"Chevron",box:"Boxed ±",folder:"Gold folder"}
function icon(key,open=false,size=16){
 const paths={
  chevron:`<path d="M5.5 3 10.5 8 5.5 13" stroke-width="2.4" stroke-linecap="butt" transform="rotate(${open?90:0} 8 8)"/>`,
  box:`<rect x="1.75" y="1.75" width="12.5" height="12.5" rx="2" fill="none" stroke-width="1.5"/><path d="M5 8h6${open?"":"M8 5v6"}" stroke-width="1.8"/>`,
  folder:`<path fill="#975620" stroke="#ffce77" stroke-linejoin="round" d="M1.5 13V3h5L8 5h5.5v8Z"/><path d="M4 8V6h8v2" stroke="#fff2c0" stroke-width="1.4"/><path fill="${open?"#ffdb86":"#d7943a"}" stroke="#ffe0a1" stroke-linejoin="round" d="${open?"M1.5 13 4 7h11l-2.5 6Z":"M1.5 13V7h12v6Z"}"/>`,
  more:'<g fill="currentColor" stroke="none"><circle cx="3" cy="8" r="1.5"/><circle cx="8" cy="8" r="1.5"/><circle cx="13" cy="8" r="1.5"/></g>',
  close:'<path d="m4 4 8 8m0-8-8 8" stroke-width="2"/>',
  gear:'<g stroke-width="2"><circle cx="8" cy="8" r="4.5"/><path d="M8 1V3M8 13v2M1 8H3M13 8h2M3 3l1 1m8 8 1 1M3 13l1-1m8-8 1-1"/></g>'
 }
 return `<svg aria-hidden="true" width="${size}" height="${size}" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-linecap="round">${paths[key]}</svg>`
}
function button(label,run,parent,html,css=""){
 const el=document.createElement("button")
 el.type="button"
 el.className=css
 if(html){el.innerHTML=html;el.setAttribute("aria-label",label);el.title=label}
 else el.textContent=label
 el.onclick=run
 parent.append(el)
 return el
}
function tell(text){$("message").textContent=text}
function menu(title,items,body=""){
 $("heading").textContent=title
 const pane=$("options")
 pane.innerHTML=body
 for(const [label,act] of items)button(label,()=>{$("popup").close();act()},pane)
 $("popup").showModal()
}
function elm(parent,css,html=""){
 const d=document.createElement("div")
 d.className=css
 d.innerHTML=html
 parent.append(d)
 return d
}
let style,expanded,active,results,filter
const openStep=n=>results[n].indexOf("open")
function jump(i,j){
 if(j<0){tell("This category has no open steps. Use More to review its actions.");return}
 active=[i,j]
 draw()
 tell("Current step · "+groups[i][1][j])
}
function toggle(i){
 if(expanded.has(i))expanded.delete(i)
 else expanded.add(i)
 draw("toggle"+i)
 tell((expanded.has(i)?"Expanded":"Collapsed")+" · "+groups[i][0]+". Current step unchanged.")
}
function options(i){
 const items=[]
 if(openStep(i)>=0)items.push(["Go to first open step",()=>jump(i,openStep(i))])
 items.push([expanded.has(i)?"Hide steps":"Show steps",()=>toggle(i)])
 if(results[i].includes("passed"))items.push(["Rerun category",()=>menu("Rerun this category?",[
  ["Cancel",()=>tell("Results kept.")],["Rerun",()=>{
   results[i]=results[i].map(x=>x==="passed"?"open":x)
   filter="All checks"
   jump(i,openStep(i))
  }]
 ],`<p>Clear the practice results for ${groups[i][0]}?</p>`)])
 menu(groups[i][0],items)
}
function draw(focus){
 const last=focus||document.activeElement.id
 $("marks").replaceChildren()
 for(const [k,label] of Object.entries(styles)){
  const b=button(label,()=>{style=k;draw()},$("marks"),icon(k)+label)
  b.id="pick"+k
  b.setAttribute("aria-pressed",k===style)
 }
 const ct=$("ct")
 ct.replaceChildren()
 const head=elm(ct,"top","<strong>Categories</strong>")
 button("Close Categories",()=>{$("checks").hidden=true;$("restore").hidden=false;$("restore").focus()},head,icon("close"),"icon")
 const pass=results.flat().filter(v=>v==="passed").length
 const summary=elm(ct,"summary",`<span>In progress · ${pass} of 11 passed</span>`)
 button("Filter · "+filter,()=>menu("Categories",["All checks","Open","Needs review"].map(v=>[v,()=>{filter=v;draw()}])),summary,filter+icon("chevron",true,12)).id="filter"
 let visible=0
 groups.forEach(([title,steps],i)=>{
  const list=results[i],left=list.filter(x=>x==="open").length,done=list.filter(x=>x==="passed").length
  if(filter==="Open"&&!left||filter==="Needs review"&&!list.includes("failed"))return
  visible++
  const show=expanded.has(i)
  const row=elm(ct,"line"+(i===active[0]?" current":""))
  const expand=button((show?"Collapse ":"Expand ")+title,()=>toggle(i),row,icon(style,show),"icon")
  expand.id="toggle"+i
  expand.setAttribute("aria-expanded",show)
  const main=button(title,()=>jump(i,openStep(i)),row,null,"main")
  main.id="jump"+i
  main.disabled=!left
  if(i===active[0]&&!show)main.setAttribute("aria-current","step")
  if(!left)main.title="All steps passed. Use More for category actions."
  const text=document.createElement("span")
  if(!left)text.className="pass"
  text.textContent=(!left?`${done} of ${done} passed`:done?`${done} passed · ${left} open`:`${left} open`)
  main.append(text)
  button("More for "+title,()=>options(i),row,icon("more"),"icon").id="more"+i
  if(show)steps.forEach((step,j)=>{
   const line=elm(ct,"line child")
   const b=button(step,()=>jump(i,j),line,null,"main")
   b.id="step"+i+"-"+j
   b.disabled=list[j]==="not for this client"
   const current=i===active[0]&&j===active[1]
   if(current)b.setAttribute("aria-current","step")
   const verdict=document.createElement("span")
   verdict.textContent=current?"· current step":"· "+list[j]
   if(list[j]==="passed")verdict.className="pass"
   b.append(verdict)
  })
 })
 if(!visible)elm(ct,"summary","No matching checks.")
 if(last)($(last)||$("filter")).focus({preventScroll:true})
}
function route(i,who){tell(stocks[i][0].split(":")[0]+" · Route preview to "+who+". No waypoint set.")}
function sellers(i){
 const items=stocks[i][1].map(who=>[who,()=>route(i,who)])
 menu("Other vendors",items,'<input id="search" aria-label="Find a vendor" placeholder="Find a vendor"><p id="empty" hidden>No matching vendors.</p>')
 $("search").oninput=e=>{
  const query=e.target.value.trim().toLowerCase()
  const vendors=Array.from($("options").querySelectorAll("button"))
  for(const b of vendors)b.hidden=!b.textContent.toLowerCase().includes(query)
  $("empty").hidden=vendors.some(b=>!b.hidden)
 }
 $("search").focus()
}
function settings(){
 menu("Status window",[["Done",()=>{}]],'<label for="alpha">HUD background</label><input id="alpha" type="range" min="0" max="100"><output id="value" for="alpha"></output>')
 const range=$("alpha")
 range.value=Math.round(parseFloat(getComputedStyle($("cv")).getPropertyValue("--fill"))*100)
 range.oninput=()=>{
  $("cv").style.setProperty("--fill",range.value/100)
  $("cv").classList.toggle("transparent",range.value==="0")
  $("value").textContent=range.value+"%"
 }
 range.oninput()
}
function reset(){
 style="box";expanded=new Set([1]);active=[1,2];filter="All checks"
 results=[Array(4).fill("passed"),["passed","not for this client","open","open"],["open","open"],["open","open"]]
 $("outline").checked=false;$("world").classList.remove("outlined")
 $("cv").style.removeProperty("--fill")
 $("cv").classList.remove("transparent")
 $("sky").selectedIndex=0;$("sky").onchange()
 $("zoom").selectedIndex=2;$("zoom").onchange()
 $("checks").hidden=false;$("restore").hidden=true
 tell("Practice only. No routes, results or preferences are saved.")
 draw()
}
$("close").innerHTML=icon("close")
$("restore").onclick=()=>{$("checks").hidden=false;$("restore").hidden=true;$("filter").focus()}
$("reset").onclick=reset
$("outline").onchange=e=>$("world").classList.toggle("outlined",e.target.checked)
$("zoom").onchange=()=>document.documentElement.style.setProperty("--zoom",parseInt($("zoom").value)/100)
$("sky").onchange=()=>$("world").dataset.scene=$("sky").value
button("HUD appearance",settings,elm($("cv"),"top","<strong>Closest Vendor</strong>"),icon("gear"),"icon")
stocks.forEach(([label,names],i)=>{
 const row=elm($("cv"),"line")
 button(label,()=>route(i,names[0]),row,null,"main")
 button("Other vendors for "+label.split(":")[0],()=>sellers(i),row,icon("chevron",false,14),"icon")
})
let seed=27
function rnd(){seed=seed*16807%2147483647;return seed/2147483647}
for(const [y,scale,ink] of [[257,.62,"#303747"],[315,1.25,"#1a2937"],[410,2.6,"#101a24"]]){
 const base=x=>y+Math.sin(x/101)*22+Math.sin(x/62)*12+Math.max(0,240-Math.abs(x-640))*.32
 let shape="M-10 510",trees=""
 for(let x=-10;x<1260;x+=7){
  const h=base(x),s=scale*(.25+rnd()*.94)
  shape+=`L${x} ${h-10*scale-2}`
  trees+=`<use href="#pine" transform="translate(${x} ${h}) scale(${s*.68} ${s})"/>`
 }
 $("forest").insertAdjacentHTML("beforeend",`<g fill="${ink}"><path d="${shape} L1260 510Z"/>${trees}</g>`)
}
reset()
