// All data, host calls and writes here are local to this browser sample.
const $=id=>document.getElementById(id)
const all=s=>[...document.querySelectorAll(s)]
const copy={
 check:["Checklist","Prüfliste","Список проверок","检查清单"],
 vendor:["Vendor report","Händlerbericht","Отчёт о торговле","商人报告"],
 settings:["Settings","Einstellungen","Настройки","设置"],
 close:["Close","Schließen","Закрыть","关闭"],
 collapse:["Collapse","Einklappen","Свернуть","收起"],
 expand:["Expand","Ausklappen","Развернуть","展开"],
 reopen:["Reopen window","Fenster wieder öffnen","Открыть окно снова","重新打开窗口"],
 filter:["Categories","Kategorien auswählen","Выбрать категории","选择分类"],
 route:["Routes","Reiserouten","Маршруты","路线"],
 supplies:["Supplies","Verbrauchsmaterialien","Припасы","补给品"],
 quest:["Find the flight master","Den Flugmeister im Handelsviertel finden","Найдите распорядителя полётов в Торговом квартале","在贸易区找到飞行管理员"],
 goal:["Check the route to Lakeshire.","Überprüfe die Flugroute nach Seenhain.","Проверьте маршрут до Приозёрья.","检查前往湖畔镇的路线。"],
 ammo:["Restock arrows","Pfeilvorrat beim Händler überprüfen","Проверьте запас стрел у торговца","检查商人的箭矢库存"],
 count:["600 arrows needed for the next trip.","Für die nächste Reise werden 600 Pfeile benötigt.","На следующую поездку требуется 600 стрел.","下次出行需要 600 支箭。"],
 trip:["Lakeshire journey","Reise nach Seenhain","Поездка в Приозёрье","湖畔镇之旅"],
 auto:["Show checklist","Prüfliste anzeigen","Показать список","显示检查清单"],
 detail:["Row size","Zeilenhöhe","Высота строки","行高"],
 active:["Run in progress","Prüfung läuft","Проверка продолжается","检查进行中"],
 pin:["Pin","Anheften","Закрепить","固定"],
 unpin:["Unpin","Lösen","Открепить","取消固定"],
 next:["Next check","Nächste Überprüfung","Следующая проверка","下一项检查"],
 period:["Time range","Zeitraum auswählen","Выбрать период","选择时间范围"],
 today:["Today","Heute","Сегодня","今日"],
 week:["Last 7 days","Letzte sieben Tage","Последние семь дней","过去七天"],
 month:["Last 30 days","Letzte dreißig Tage","Последние тридцать дней","过去三十天"],
 sale:["Vendors","Händler","Торговцы","商人"],
 auction:["Auctions","Auktionen","Аукционы","拍卖"],
 income:["Confirmed proceeds","Bestätigte Einnahmen","Подтверждённый доход","已确认收入"],
 records:["Sales history","Verkaufshistorie","История продаж","销售记录"],
 wool:["Wool Cloth","Wollstoff","Шерсть","毛料"],
 ore:["Copper Ore","Kupfererz","Медная руда","铜矿石"],
 hide:["Heavy Leather","Schweres Leder","Толстая кожа","重皮"],
 refresh:["Refresh","Aktualisieren","Обновить","刷新"],
 select:["Select history","Verlauf markieren","Выделить историю","选中记录"],
 scope:["This character","Dieser Charakter","Этот персонаж","当前角色"],
 home:["Home","Startseite","Главная","首页"],
 appearance:["Appearance","Erscheinungsbild","Внешний вид","外观"],
 about:["About","Über das Addon","Об аддоне","关于"],
 help:["Show the checklist when you open a route.","Die Prüfliste beim Öffnen einer Reiseroute anzeigen.","Показывать список при открытии маршрута.","打开路线时显示检查清单。"],
 intro:["Opening a route never starts a run.","Das Öffnen einer Route startet keine Prüfung.","Открытие маршрута не запускает проверку.","打开路线不会启动检查。"],
 description:["Choose how much detail to show on each check.","Lege fest, wie viele Informationen bei jeder Prüfung angezeigt werden.","Выберите объём сведений для каждой проверки.","选择每个检查项目显示的信息量。"],
 aboutText:["A travel checklist. Preferences stay on this character.","Eine Prüfliste für Reisen. Die Einstellungen gelten für diesen Charakter.","Список для путешествий. Настройки действуют только для этого персонажа.","旅行检查清单。偏好设置仅对当前角色生效。"],
 off:["Off","Aus","Выкл.","关闭"],
 on:["On","Ein","Вкл.","开启"],
 full:["With details","Mit zusätzlichen Informationen","Подробные сведения","显示详细信息"],
 brief:["Compact","Kompakt","Кратко","紧凑"],
 cancel:["Cancel","Abbrechen","Отмена","取消"],
 save:["Save","Speichern","Сохранить","保存"],
 unchanged:["No changes to save.","Keine Änderungen zum Speichern.","Нет изменений для сохранения.","没有需要保存的更改。"],
 draft:["Unsaved changes","Ungespeicherte Änderungen","Несохранённые изменения","未保存的更改"],
 empty:["No entries yet. Load a sample.","Noch keine Einträge. Beispieldaten laden.","Пока нет записей. Загрузите пример.","暂无记录。请加载示例。"],
 failed:["Load failed. Try again.","Laden fehlgeschlagen. Erneut versuchen.","Не удалось загрузить. Попробуйте ещё раз.","载入失败。请重试。"],
 stale:["Out of date. Refresh before continuing.","Veraltet. Vor dem Fortfahren aktualisieren.","Данные устарели. Обновите их для продолжения.","数据已过期。请先刷新。"],
 pending:["Loading. Wait for the current update.","Wird geladen. Bitte warte auf die Aktualisierung.","Загрузка. Дождитесь текущего обновления.","载入中。请等待更新。"],
 retry:["Retry","Erneut versuchen","Повторить","重试"],
 finish:["Finish sample update","Beispielaktualisierung abschließen","Завершить обновление примера","完成示例更新"],
 sample:["Load sample","Beispiel laden","Загрузить пример","加载示例"],
}
const label=k=>copy[k][$("language").selectedIndex]
const text=s=>'<span class="label">'+s+'</span>'
const mark='<span class="mark" aria-hidden="true">✓</span>'
const choices={check:["route","supplies"],vendor:["today","week","month"],home:["off","on"],appearance:["full","brief"]}
const scenarios={
 check:["Filter a running checklist without confusing the filter with the next step.","Change Categories, pin a check, then collapse and close. Reopen to verify the same run. Reuse row puts a different check in the same button and clears its previous selection."],
 vendor:["Choose a source and read its proceeds while the panel fades away.","Select Auctions, change the period and select the history text. Try Refresh twice. Only the first click starts an update. Totals reflect the records shown, in gold, silver and copper."],
 settings:["Change a character preference without losing track of Save or Cancel.","Open Appearance, change the amount of detail and cancel. Repeat and save. One host write applies all pending edits. Closing discards the draft."],
}
const options={a:"A · Quiet text",b:"B · Recessed",c:"C · Outline"}
let scene="check",option="a",s,menu
const title=()=>s.page==="about"?"home":s.page
function record(message,calls=0,writes=0){
 $("calls").textContent=Number($("calls").textContent)+calls
 $("writes").textContent=Number($("writes").textContent)+writes
 $("status").textContent=message
 const line=document.createElement("li")
 line.textContent=message
 $("log").prepend(line)
 if($("log").children.length>7)$("log").lastChild.remove()
}
function chooseTopic(name){
 scene=name
 s={closed:false,collapsed:false,choice:0,id:"A1",selected:true,pinned:false,step:2,source:"sale",
    page:"home",saved:{home:0,appearance:0},draft:{home:0,appearance:0}}
 $("state").value="normal"
 $("brief").textContent=scenarios[scene][0]
 $("task").textContent=scenarios[scene][1]
 $("log").replaceChildren()
 $("calls").textContent=$("writes").textContent="0"
 all("[data-topic]").forEach(b=>b.setAttribute("aria-current",b.dataset.topic===scene))
 record({check:"Run in progress · Close hides the checklist and keeps the current step.",vendor:"Vendor proceeds selected · Read-only sample. No purchases or sales.",settings:"Field Notes · This character. Save applies the draft once."}[scene])
 render()
}
function icon(name){
 const art={
  check:'<path fill="#39565a" stroke="#c39b59" d="M7 5h26v30H7z"/><path fill="#dbba7e" d="M10 7h20v24H10z"/><path stroke="#765433" d="M13 12h12m-12 5h10m-10 5h9"/><path stroke="#193639" stroke-width="6" d="m18 26 5 5 12-15"/><path stroke="#81e4bb" stroke-width="3" d="m18 26 5 5 12-15"/>',
  vendor:'<path fill="#a87637" stroke="#e2b96e" d="M14 5h12l-3 8q21 21-3 22Q-4 34 17 13z"/><path stroke="#422b1f" stroke-width="3" d="M14 12h13"/><circle cx="21" cy="24" r="8" stroke="#965e23" fill="#fadd89"/><path fill="#b48436" d="m21 19 4 5-4 5-4-5z"/>',
  settings:'<circle cx="20" cy="20" r="15" fill="#243e43" stroke="#d1a565" stroke-width="3"/><path fill="#f3cf85" d="m30 7-6 17-14 9 6-17z"/><path fill="#63c9b6" d="m10 33 6-17 8 8z"/><circle cx="20" cy="20" r="3" fill="#25383a"/>',
  auction:'<path stroke="#eac580" stroke-width="4" d="m10 32 13-18"/><path fill="#a4cdd0" stroke="#c8f0f1" d="M14 6l5-3 16 12-5 7z"/><path stroke="#a67237" stroke-width="5" d="M5 34h26"/>',
 }
 return '<svg class="glyph" aria-hidden="true" viewBox="0 0 40 40"><rect x="1" y="1" width="38" height="38" rx="5" fill="#122126" stroke="#937347"/>'+art[name]+'</svg>'
}
const button=(act,body,style="command",attrs="")=>'<button data-act="'+act+'" class="'+style+'" '+attrs+'>'+body+'</button>'
const command=(act,k,style,attrs)=>button(act,text(label(k)),style,attrs)
const disabled=reason=>reason?'aria-disabled="true" aria-describedby="'+reason+'"':""
const busy=()=>$("state").value!=="normal"
function head(){
 const close=button("close",'<svg viewBox="0 0 20 20" aria-hidden="true"><path stroke="currentColor" stroke-width="2.5" d="m5 5 10 10M5 15 15 5"/></svg><span role="tooltip">'+label("close")+'</span>',"square close",'aria-label="'+label("close")+'"')
 const collapse=scene==="check"?button("collapse",s.collapsed?"+":"−","square command",'aria-label="'+label(s.collapsed?"expand":"collapse")+'" aria-expanded="'+!s.collapsed+'"'):""
 return '<div class="head">'+icon(scene)+'<div class="title"><h2>'+text(label(scene))+'</h2><small>'+text(scene==="settings"?"Field Notes · "+label("scope"):label(scene==="check"?"trip":"income"))+'</small></div><div class="tools-end">'+collapse+close+'</div></div>'
}
function filter(skin){
 const kind=scene==="settings"?title():scene
 const pick=scene==="settings"?s.draft[kind]:s.choice
 const name=scene==="check"?"filter":scene==="vendor"?"period":kind==="home"?"auto":"detail"
 const caption=label(choices[kind][pick])
 const arrow=$("arrow").checked?'<span class="arrow" aria-hidden="true">▾</span>':""
 const trigger=button("menu",text(caption)+arrow,"menu secondary",'aria-controls="menu-'+skin+'" aria-expanded="false" aria-label="'+label(name)+' · '+caption+'"')
 const items=choices[kind].map((key,i)=>button("choice-"+i,text(label(key))+(i===pick?mark:""),"choice",'aria-pressed="'+(i===pick)+'"')).join("")
 return '<div class="band"><strong>'+text(label(name))+'</strong>'+trigger+'</div><div class="popup" role="group" aria-label="'+label(name)+'" id="menu-'+skin+'" hidden>'+items+'</div>'
}
function progress(n,max){
 return '<div><div class="summary"><span>'+text(label(scene==="check"?"active":"pending"))+'</span><strong>'+text(n+" / "+max)+'</strong></div><div class="track" role="progressbar" aria-label="'+label(scene==="check"?"active":"pending")+'" aria-valuenow="'+n+'" aria-valuemax="'+max+'"><div style="width:'+100*n/max+'%"></div></div></div>'
}
function paintRow(row){
 const keys=s.id==="A1"?["quest","goal"]:["ammo","count"]
 row.dataset.id=s.id
 row.setAttribute("aria-pressed",s.selected)
 row.className=s.id==="A1"?"flat task":"flat task alternate"
 row.innerHTML='<span class="label"><b>'+label(keys[0])+'</b><small>'+label(keys[1])+'</small></span>'+(s.selected?mark:"")
}
function checklist(skin){
 return filter(skin)+progress(s.step,6)+button("row","","flat")
}
const receipts={sale:[[5,15],[3,75],[1,365]],auction:[[2,110],[4,20],[1,1460]]}
function money(c,spoken=false){
 const names=["gold silver copper","Gold Silber Kupfer","зол. сер. мед.","金 银 铜"][$("language").selectedIndex].split(" ")
 const units=["gsc","gsk","зсм","金银铜"][$("language").selectedIndex]
 const amounts=[Math.floor(c/10000),Math.floor(c/100)%100,c%100]
 if(spoken)return amounts.map((v,i)=>v+" "+names[i]).join(" ")
 return '<span class="currency">'+amounts.map((n,i)=>'<i>'+text(n+'<u>'+units[i]+'</u>')+'</i>').join("")+'</span>'
}
function vendor(skin){
 const sales=[1,3,9][s.choice]
 const amounts=source=>receipts[source].map(([n,c])=>n*c*sales)
 const tiles=["sale","auction"].map(source=>{
  const selected=s.source===source
  const spark=source==="sale"?"1,22 13,17 26,18 38,7 51,13 62,9 75,11 87,3 99,7":"1,23 13,22 26,12 38,19 51,18 62,13 75,15 87,5 99,2"
  const total=amounts(source).reduce((a,b)=>a+b)
  const body='<span class="summary">'+icon(source==="sale"?"vendor":"auction")+text(label(source))+(selected?mark:"")+'</span>'+money(total)+'<svg class="spark" aria-hidden="true" viewBox="0 0 100 25" preserveAspectRatio="none"><polyline points="'+spark+'" fill="none" stroke="currentColor" stroke-width="2" vector-effect="non-scaling-stroke"/></svg>'
  return button(source,body,"tile",'aria-label="'+label(source)+' · '+money(total,true)+'" aria-pressed="'+selected+'"')
 }).join("")
 const entries=amounts(s.source).map((c,i)=>label(["wool","ore","hide"][i])+" × "+receipts[s.source][i][0]*sales+"   ·   "+money(c,true)).join("\n")
 return filter(skin)+'<div class="pair">'+tiles+'</div><label class="memo">'+text(label("records")+" · "+label(s.source))+'<span class="history"><textarea class="history-text" rows="3" readonly>'+entries+'</textarea></span></label>'
}
function settings(skin){
 const nav=k=>button(k,text(label(k))+(k===s.page?mark:""),"flat",'aria-pressed="'+(k===s.page)+'"')
 const about=s.page==="about"
 const copy=about?"aboutText":s.page==="home"?"help":"description"
 return '<div class="page"><div class="pages">'+nav("home")+nav("appearance")+'<small>'+text("Addon")+'</small>'+nav("about")+'</div><div class="preferences"><h3>'+text(label(s.page))+'</h3><p>'+text(label(copy))+'</p>'+(about?text("Field Notes · 1.0"):filter(skin))+(s.page==="home"?'<small>'+text(label("intro"))+'</small>':"")+'</div></div>'
}
function windowBody(skin){
 const state=$("state").value
 const dirty=["home","appearance"].some(k=>s.saved[k]!==s.draft[k])
 const reason=busy()?"state-"+skin:scene==="settings"&&!dirty?"state-"+skin:null
 const action={check:"next",vendor:"refresh",settings:"save"}[scene]
 let content,secondary
 if(busy()){
  const retry={empty:"sample",failed:"retry",stale:"refresh",pending:"finish"}[state]
  content='<div class="notice '+state+'"><div role="status" id="state-'+skin+'">'+(state==="pending"?progress(3,8):text(label(state)))+'</div>'+command("restore",retry)+'</div>'
  if(state!=="empty")content+={check:checklist,vendor,settings}[scene](skin)
  secondary=""
 }else{
  content={check:checklist,vendor,settings}[scene](skin)
  if(scene==="settings")content+='<small id="state-'+skin+'">'+text(label(dirty?"draft":"unchanged"))+'</small>'
  secondary=command({check:"pin",vendor:"select",settings:"cancel"}[scene],scene==="check"?(s.pinned?"unpin":"pin"):scene==="vendor"?"select":"cancel","secondary",scene==="check"?'aria-pressed="'+s.pinned+'"':"")
 }
 return head()+'<div class="pane" '+(s.collapsed?"hidden":"")+'>'+content+'</div><div class="foot" '+(s.collapsed?"hidden":"")+'>'+secondary+command("next",action,"command primary",disabled(reason))+'</div>'
}
function render(focus,skin){
 menu=null
 const compare=option==="all"
 $("screen").classList.toggle("multi",compare)
 $("screen").innerHTML=(compare?Object.keys(options):[option]).map(k=>{
  const title=compare?'<strong>'+options[k]+'</strong>':""
  const frame=s.closed?command("reopen","reopen"):'<div class="demo" data-owner="'+scene+'" data-skin="'+k+'">'+windowBody(k)+'</div>'
  return '<div class="sample" data-key="'+k+'" lang="'+$("language").value+'">'+title+frame+'</div>'
 }).join("")
 all('[data-act=row]').forEach(paintRow)
 if(busy())all(".pane button:not([data-act=restore])").forEach(b=>{
  b.setAttribute("aria-disabled","true")
  b.setAttribute("aria-describedby","state-"+b.closest(".sample").dataset.key)
 })
 all("[data-option]").forEach(b=>b.setAttribute("aria-pressed",b.dataset.option===option))
 $("compare").setAttribute("aria-pressed",compare)
 $("compare").textContent=compare?"Single view":"Compare all"
 $("recover").disabled=!busy()
 $("rebind").hidden=scene!=="check"
 display()
 if(focus){
  const parent=document.querySelector('[data-key="'+skin+'"]')
  parent?.querySelector('[data-act="'+focus+'"]')?.focus()
 }
}
function dismiss(restore){
 if(!menu)return
 const trigger=menu.closest(".demo").querySelector("[data-act=menu]")
 menu.hidden=true
 menu=null
 trigger.setAttribute("aria-expanded",false)
 if(restore)trigger.focus()
}
function activate(b){
 const act=b.classList.contains("choice")?"choice":b.dataset.act
 if(b.getAttribute("aria-disabled")==="true"){
  $("status").textContent=$(b.getAttribute("aria-describedby")).textContent
  return
 }
 const sample=b.closest(".sample")
 const skin=sample.dataset.key
 if(act==="menu"){
  const target=$(b.getAttribute("aria-controls"))
  const open=menu===target
  dismiss(false)
  if(!open){
   menu=target
   menu.hidden=false
   b.setAttribute("aria-expanded",true)
   menu.querySelector('[aria-pressed=true]').focus()
  }
  return
 }
 let focus=act
 switch(act){
  case "choice":{
   const value=Number(b.dataset.act.split("-")[1])
   if(scene==="settings"){
    s.draft[s.page]=value
    record("Draft changed · Save applies it to this character.")
   }else{
    s.choice=value
    if(scene==="check"){s.id=value?"B2":"A1";s.selected=true}
    record("Filter changed · "+label(choices[scene][value])+".",1)
   }
   focus="menu"
   break
  }
  case "close":
   s.draft={...s.saved}
   s.closed=true
   focus="reopen"
   record("Window closed once · "+{check:"Run still active.",vendor:"History unchanged.",settings:"Draft discarded."}[scene],1)
   break
  case "reopen":s.closed=false;focus="close";record("Window reopened · Same host session.");break
  case "collapse":s.collapsed=!s.collapsed;record(s.collapsed?"Header only · Run still active.":"Checklist expanded.");break
  case "row":s.selected=!s.selected;record("Selection changed · Check "+s.id+".",1);break
  case "pin":s.pinned=!s.pinned;record(s.pinned?"Checklist pinned for this session.":"Checklist unpinned.",1);break
  case "sale":case "auction":s.source=act;record("History for "+label(act)+" selected.",1);break
  case "select":sample.querySelector("textarea").select();record("History selected · Use your usual copy shortcut.");return
  case "home":case "appearance":case "about":s.page=act;record("Page opened · "+label(act)+".");break
  case "cancel":s.draft={...s.saved};record("Draft cancelled · Saved preference unchanged.");break
  case "restore":
   $("state").value="normal"
   record("Sample data restored · Ready.")
   focus=scene==="settings"&&s.page==="about"?"about":"menu"
   break
  case "next":
   if(scene==="check"){
    s.id=s.id==="A1"?"B2":"A1"
    s.choice=Number(s.id==="B2")
    s.step=s.step%6+1
    s.selected=true
    record("Check "+s.step+" of 6 · No verdict recorded.",1)
   }else if(scene==="vendor"){
    $("state").value="pending"
    record("Loading receipts · Refresh disabled until this update finishes.",1)
    focus="restore"
   }else{
    s.saved={...s.draft}
    record("Preferences saved once for this character.",1,1)
    focus="cancel"
   }
   break
 }
 render(focus,skin)
}
$("screen").onclick=e=>{
 const b=e.target.closest("button[data-act]")
 if(b&&!b.disabled)activate(b)
}
$("screen").onkeydown=e=>{
 if(e.key==="Escape"){
  e.preventDefault()
  if(menu)dismiss(true)
  else e.target.closest(".demo")?.querySelector("[data-act=close]").click()
 }else if(menu?.contains(e.target)&&["ArrowUp","ArrowDown","Home","End"].includes(e.key)){
  e.preventDefault()
  const items=[...menu.querySelectorAll("button")]
  const step=e.key==="ArrowDown"?1:-1
  const next=(items.indexOf(e.target)+step+items.length)%items.length
  items[e.key==="Home"?0:e.key==="End"?items.length-1:next].focus()
 }
}
document.addEventListener("focusin",e=>{
 const b=e.target.closest("[data-act]")
 $("focus").textContent=(b?"Sample · ":"Review · ")+(e.target.getAttribute("aria-label")||b?.textContent||e.target.name||e.target.id||e.target.textContent)
 if(menu&&!menu.contains(e.target)&&b?.getAttribute("aria-controls")!==menu.id&&e.target.closest("#screen"))dismiss(false)
})
$("rebind").onclick=()=>{
 dismiss(false)
 s.id=s.id==="A1"?"B2":"A1"
 s.selected=false
 s.choice=Number(s.id==="B2")
 all('[data-act=row]').forEach(row=>{
  paintRow(row)
  const band=row.closest(".pane").querySelector(".band")
  band.nextElementSibling.remove()
  band.outerHTML=filter(row.closest(".demo").dataset.skin)
 })
 record("Same row · New check "+s.id+" with no prior selection.")
}
const channels={bg:"Fill",edge:"Edge",text:"Text",icon:"Icons"}
$("channels").innerHTML=Object.entries(channels).map(([k,name])=>'<fieldset><legend>'+name+'</legend>'+[0,50,100].map(n=>'<label><input name="'+k+'" type="radio" value="'+n+'" '+(n===100?"checked":"")+'><span>'+n+'%</span></label>').join("")+'</fieldset>').join("")
const level=k=>Number(document.querySelector('[name="'+k+'"]:checked').value)
function display(){
 const stage=$("stage")
 stage.className=$("scene").value+($("short").checked?" short":"")
 stage.style.setProperty("--width",$("width").value+"px")
 stage.style.setProperty("--scale",$("scale").value/100)
 stage.dataset.style=$("style").value
 stage.dataset.align=$("align").value
 for(const k in channels)stage.style.setProperty("--"+k,level(k)/100)
 const hide=!level("text")&&option!=="prior"
 $("screen").classList.toggle("narrow",$("width").value!=="940")
 $("screen").classList.toggle("no-icons",!level("icon"))
 $("screen").classList.toggle("low",level("bg")<100)
 $("screen").classList.toggle("hidden-labels",hide)
 $("levels").textContent=option==="prior"?"Minor 16 keeps built-in control defaults. Choose A, B or C to try these levels.":"Choose an edge level to keep it independent of the fill."
 $("channels").hidden=$("edgeLink").hidden=option==="prior"
 $("warning").hidden=option==="prior"
 $("warning").toggleAttribute("data-alert",hide||level("text")===50)
 $("warning").textContent=hide?"Text hidden. Only controls with a visible symbol remain available.":level("text")===50?"Faded text can be hard to read. Use 100% for full contrast.":"Focus, selection, chart lines and the native Close symbol stay visible."
 $("rebind").disabled=hide||s.closed||s.collapsed||busy()
 if(hide)dismiss(false)
}
$("linked").onchange=$("channels").onclick=e=>{
 if(e.target.name==="edge")$("linked").checked=false
 if($("linked").checked)document.querySelector('[name=edge][value="'+level("bg")+'"]').checked=true
 display()
}
for(const id of ["width","scene","short","scale","style","align"])$(id).onchange=display
for(const id of ["arrow","language","state"])$(id).onchange=()=>render()
all("[data-topic]").forEach(b=>b.onclick=()=>chooseTopic(b.dataset.topic))
all("[data-option]").forEach(b=>b.onclick=()=>{option=b.dataset.option;render()})
$("compare").onclick=()=>{option=option==="all"?"a":"all";render()}
$("recover").onclick=()=>{$("state").value="normal";record("Data restored · No change to the host.");render()}
$("reset").onclick=()=>{
 all("select").forEach(e=>e.selectedIndex=0)
 all("input").forEach(e=>e.checked=e.defaultChecked)
 option="a"
 chooseTopic("check")
}
function launch(){
 const [topic,design]=location.hash.slice(1).split("/")
 option=design==="compare"?"all":["a","b","c","prior"].includes(design)?design:"a"
 chooseTopic(["check","vendor","settings"].includes(topic)?topic:"check")
}
window.addEventListener("hashchange",launch)
launch()
