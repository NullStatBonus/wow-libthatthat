// Fictional hosts. A page is mounted once and opens through either launcher.
const $=id=>document.getElementById(id)
const all=(s,root=document)=>[...root.querySelectorAll(s)]
const esc=s=>String(s).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;")
const hosts={
 kt:["KeepThat",["materials","appearance","integrations"],"Choose where bag marks appear. Compare all three layouts, then turn off Icon tint and check the saved choices.","Toggle Auctionator"],
 st:["SellThat",["vendors","auctions","ignored","appearance","integrations"],"Open Vendors and try a new price. Compare it with the saved amount before saving. Visit Integrations to follow a provider link.","Refresh prices"],
 cvn:["Closest Vendor",["restock","navigation","appearance"],"Search for arrows from Home. Results are temporary. Test a category and a slash command without creating a second window.","Refresh vendor list"],
 ddt:["Don’t Do That",["watch","progress","appearance"],"Open Watch, then change the example class. The page updates in place and keeps each class’s choices separate.","Change class"],
 ct:["CheckThat",["plans","appearance"],"Review a run on Home or remove a plan from Plans. Cancel, then retry after changing the target to check stale confirmation handling.","Change selected plan"]
}
const dictionary={
 home:"Home|Startseite|Главная|首页",appearance:"Appearance|Erscheinungsbild|Внешний вид|外观",advanced:"Advanced|Erweitert|Дополнительно|高级",profiles:"Profiles|Profile|Профили|配置文件",about:"About|Über das Addon|Об аддоне|关于",
 materials:"Materials|Materialien|Материалы|材料",integrations:"Integrations|Integrationen|Интеграции|集成",plans:"Plans|Prüfpläne|Планы|计划",vendors:"Vendors|Händler|Торговцы|商人",auctions:"Auction House|Auktionshaus|Аукционный дом|拍卖行",ignored:"Ignored items|Ignorierte Gegenstände|Игнорируемые предметы|已忽略物品",watch:"Watch|Beobachten|Отслеживание|监视",progress:"Progress|Fortschritt|Прогресс|进度",restock:"Restock|Auffüllen|Пополнение|补给",navigation:"Navigation|Navigation|Навигация|导航",
 close:"Close|Schließen|Закрыть|关闭",cancel:"Cancel|Abbrechen|Отмена|取消",save:"Save|Speichern|Сохранить|保存",done:"Done|Fertig|Готово|完成",retry:"Retry|Erneut versuchen|Повторить|重试",back:"Back|Zurück|Назад|返回",open:"Open|Öffnen|Открыть|打开",next:"Page|Seite|Страница|页面",
 tint:"Icon tint|Symbolfärbung|Подсветка значков|图标染色",where:"Show marks in|Markierungen anzeigen in|Где показывать отметки|显示标记的位置",whereHelp:"Mark materials you’re keeping for a profession.|Markiere Materialien, die du für einen Beruf aufbewahrst.|Отмечать материалы, сохранённые для профессии.|标记为专业保留的材料。",
 bags:"Bags|Charaktertaschen|Сумки персонажа|角色背包",bank:"Bank|Bankfächer|Ячейки банка|银行栏位",merchant:"Merchant|Händlerfenster|Окно торговца|商人窗口",edit:"Choose locations|Orte auswählen|Выбрать расположения|选择位置",less:"Hide choices|Auswahl ausblenden|Скрыть варианты|隐藏选项",tintHelp:"Turn on Icon tint to change locations. Your choices are saved.|Aktiviere die Symbolfärbung, um die gespeicherten Orte zu ändern.|Включите подсветку значков, чтобы изменить сохранённые расположения.|启用图标染色可更改已保存的位置。",
 current:"Current Profile|Aktuelles Profil|Текущий профиль|当前配置",switch:"Switch profile|Profil wechseln|Сменить профиль|切换配置",reset:"Reset Profile|Profil zurücksetzen|Сбросить профиль|重置配置",choose:"Choose a profile|Profil auswählen|Выберите профиль|选择配置",new:"New|Neu|Новый|新建",okay:"Okay|Okay|Создать|确定",existing:"Existing Profiles|Vorhandene Profile|Существующие профили|已有配置",manage:"Manage profiles|Profile verwalten|Управление профилями|管理配置",copy:"Copy From|Kopieren von|Копировать из|复制自",delete:"Delete a Profile|Profil löschen|Удалить профиль|删除配置",chooseOne:"Choose profile|Profil wählen|Выбрать профиль|选择配置",
 locked:"End the test session to change profiles.|Beende die Testsitzung, um Profile zu ändern.|Завершите проверку, чтобы менять профили.|结束测试后方可更改配置。",
 switchBody:"Use the selected profile for this character?|Für diesen Charakter zum ausgewählten Profil wechseln?|Использовать выбранный профиль для этого персонажа?|要为这个角色使用所选配置吗？",
 resetBody:"Restore defaults for everyone using this profile?|Standardeinstellungen für alle Benutzer dieses Profils wiederherstellen?|Восстановить настройки по умолчанию для всех, кто использует этот профиль?|为使用此配置的所有角色恢复默认设置吗？",
 copyBody:"Replace the destination settings with a copy of the source?|Die Einstellungen im Zielprofil mit einer Kopie der Quelle ersetzen?|Заменить настройки конечного профиля копией исходных настроек?|用来源配置替换目标配置吗？",
 deleteBody:"Permanently delete this unused profile?|Dieses ungenutzte Profil endgültig löschen?|Навсегда удалить этот неиспользуемый профиль?|永久删除此未使用的配置吗？",
 remove:"Remove plan|Prüfplan entfernen|Удалить план|移除计划",removeBody:"Remove this plan from the library? Saved runs stay available.|Diesen Plan aus der Bibliothek entfernen? Gespeicherte Prüfungen bleiben erhalten.|Удалить этот план из библиотеки? Сохранённые проверки останутся доступны.|从资料库中移除此计划吗？已保存的检查记录将保留。",
 run:"Delete run|Prüfverlauf löschen|Удалить проверку|删除检查记录",runBody:"Permanently delete this saved run? The plan stays available.|Diesen gespeicherten Prüfverlauf löschen? Der Plan bleibt verfügbar.|Удалить эту сохранённую проверку навсегда? План останется доступен.|永久删除此检查记录吗？计划将保留。",
 clear:"Clear debug report|Diagnosebericht leeren|Очистить отчёт|清除调试报告",clearBody:"Remove these entries? Settings and known vendors stay unchanged.|Diese Einträge entfernen? Einstellungen und bekannte Händler bleiben erhalten.|Удалить записи? Настройки и известные торговцы сохранятся.|移除这些记录吗？设置和已知商人将保留。",
 preview:"Preview|Vorschau|Предпросмотр|预览",live:"Saved|Gespeichert|Сохранено|已保存",gold:"Gold|Gold|Золото|金",silver:"Silver|Silber|Серебро|银",copper:"Copper|Kupfer|Медь|铜",
 failed:"This field cannot open. Check its binding and try again.|Dieses Feld ist nicht verfügbar. Prüfe die Zuordnung und versuche es erneut.|Поле недоступно. Проверьте привязку и повторите попытку.|无法打开此项。请检查绑定后重试。",
 bar:"Copper Bar|Kupferbarren|Медный слиток|铜锭",
 stale:"Target changed. Nothing was saved.|Ziel geändert. Nichts gespeichert.|Объект изменён. Изменения не сохранены.|目标已更改。未保存任何更改。",reject:"The addon declined the edit. Check the value and try again.|Das Addon hat die Änderung abgelehnt. Bitte prüfe den Wert.|Изменение отклонено. Проверьте значение и повторите попытку.|插件已拒绝更改。请检查数值后重试。",
 empty:"No data available.|Keine Daten verfügbar.|Нет данных.|暂无数据。",loading:"Waiting for settings…|Einstellungen werden geladen…|Загрузка настроек…|正在加载设置…",
}
const t=k=>dictionary[k]?.split("|")[$("language").selectedIndex]||k
const names={a:"A · Wrap",b:"B · Expand",c:"C · Drawer"}
const base=()=>({tint:true,bags:true,bank:false,merchant:true,estimate:true,compact:false,gold:12,silver:40,copper:0})
function initial(){
 return {active:"Default",profiles:new Map([["Default",base()],["Arin",{...base(),tint:false}],["Travel",{...base(),bank:true}],["Raids",base()]]),
  open:false,page:"home",child:"",offline:new Set(),changed:false,expanded:false,protect:false,plan:"Merchant routes",plans:["Merchant routes","Bag checks"],run:"Stormwind · 04",attempt:0,
  q:"",result:"",draft:{},newName:"",error:"",status:"",log:[],opens:0,calls:0,writes:0,refreshes:0,prompts:0,registered:false,
  fault:"ok",failedPage:"",debugEntries:3}
}
let host,s,stores,way="a",pending
const app=()=>hosts[host][0]
const pref=()=>s.profiles.get(s.active)
const alternate=()=>s.active==="Arin"?"Default":"Arin"
const pages=()=>["home",...hosts[host][1],...({full:["advanced","profiles"],simple:["profiles"],minimal:[]})[$("tail").value],"about"]
const categories=()=>host==="st"?["home"]:pages()
const fault=()=>s.fault==="launcher"||s.fault==="lock"||s.failedPage===target()?s.fault:"ok"
const target=()=>s.child?s.page+"/"+s.child:s.page
const path=()=>"/"+host+" settings "+target()
const routes=()=>pages().flatMap(id=>id==="integrations"?[id,...providers().map(p=>id+"/"+p)]:[id])
function providers(){return host==="kt"?["auctionator"]:["auctionator","keepthat","checkthat","tsm"]}
const title=id=>({auctionator:"Auctionator",keepthat:"KeepThat",checkthat:"CheckThat",tsm:"TradeSkillMaster"}[id]||t(id))
const button=(id,name,skin="command",attrs="")=>'<button class="'+skin+'" data-act="'+id+'" '+attrs+'>'+esc(name)+'</button>'
const input=(id,value,attrs="")=>'<input data-act="'+id+'" value="'+esc(value)+'" '+attrs+'>'
const select=(id,items,selected,disabled=false)=>'<select data-act="'+id+'" aria-label="'+esc(t(id))+'" '+(disabled?"disabled":"")+'>'+items.map(([k,n])=>'<option value="'+esc(k)+'" '+(k===selected?"selected":"")+'>'+esc(n)+'</option>').join("")+'</select>'
const tick=(k,name,locked=false)=>'<label class="tick"><input type="checkbox" data-act="'+k+'" '+(pref()[k]?"checked":"")+' '+(locked?"disabled":"")+'><span>'+esc(name)+'</span></label>'
const field=(name,detail,content,status="")=>'<div class="field '+status+'"><div class="caption"><b>'+esc(name)+'</b>'+(detail?'<small>'+esc(detail)+'</small>':"")+'</div><div class="editor">'+content+'</div></div>'
const note=(content,bad=false)=>'<div class="notice '+(bad?"failed":"")+'">'+esc(content)+'</div>'
const show=k=>document.querySelector('[data-act="'+k+'"]')
const choices=()=>["bags","bank","merchant"]
function trace(message){
 s.status=message
 s.log.unshift(message)
 s.log.length=Math.min(6,s.log.length)
 counters()
}
function counters(){
 for(const k of ["opens","writes","calls","refreshes","prompts"])$(k).textContent=s[k]
 $("status").textContent=s.status
 $("log").innerHTML=s.log.map(entry=>"<li>"+esc(entry)+"</li>").join("")
 $("owner").textContent=app()+" · "+(s.open?target():"closed")+" · "+s.active
}
function register(){
 trace((s.registered?"Already registered · ":"Registered · ")+app()+" · "+categories().length+" launcher(s). One subscriber per open view.")
 s.registered=true
}
function commit(action,update){
 s.calls++
 if(fault()==="reject"){s.error=t("reject");trace(s.error);return false}
 update()
 s.error=""
 s.writes++
 s.refreshes++
 trace(action+" · One write to "+app()+".")
 return true
}
function chooser(){
 const keys=choices()
 return '<div class="choices">'+keys.map(k=>tick(k,t(k),!pref().tint)).join("")+'</div>'
}
function markPreview(){
 const ingot='<svg viewBox="0 0 40 40" aria-hidden="true"><path fill="#843d24" d="M4 23 22 8l10 1 5 9-20 15-13-4z"/><path fill="#f2a474" d="M5 23 22 9l10 1-17 15z"/><path fill="#c87248" d="m16 25 16-15 4 8-19 14z"/><path fill="#ffd597" d="m6 23 15-13-10 12 5 3z"/></svg>'
 const cells=choices().map(key=>{
  const marked=pref().tint&&pref()[key]
  return '<div data-marked="'+marked+'"><span>'+ingot+'<b>'+(marked?"✓":"–")+'</b></span><small>'+t(key)+'</small></div>'
 })
 return '<div class="mark-title">'+t("preview")+" · "+t("bar")+'</div><div class="mark-preview">'+cells.join("")+'</div>'
}
function locations(variant){
 const enabled=choices().filter(k=>pref()[k])
 const summary=enabled.map(t).join(" · ")||"—"
 const count=enabled.length+" / 3"
 const visible=variant==="a"||variant==="prior"||variant==="b"&&s.expanded
 const toggle=variant==="a"||variant==="prior"?"":button("details",t(visible?"less":"edit")+(variant==="c"?" ›":visible?" ▴":" ▾"),"secondary",variant==="b"?'aria-expanded="'+visible+'"':'aria-haspopup="dialog"')
 const section='<div class="line"><b>'+t("where")+'</b><span class="count">'+count+'</span></div><small>'+t("whereHelp")+'</small>'
 return tick("tint",t("tint"))+'<div class="'+(variant==="prior"?"legacy":"section")+'">'+section+
    (!pref().tint?note(t("tintHelp")):"")+(visible?toggle+chooser():'<p>'+esc(summary)+'</p>'+toggle)+'</div>'+markPreview()
}
function profiles(){
 const locked=fault()==="lock"
 const lock=locked?"disabled":""
 const names=[...s.profiles.keys()]
 const row=(name,detail,body)=>field(name,detail,body,"profile-row")
 const list=(key,keys,active="")=>select(key,[...(!active?[["",t("chooseOne")]]:[]),...keys.map(k=>[k,k])],active,locked||!keys.length)
 return (locked?note(t("locked")):"")+'<h4>'+t("current")+'</h4>'+
  row(s.active,"→ "+alternate(),button("switch",t("switch"),"command",lock))+
  row(t("reset"),s.active,button("reset-profile",t("reset"),"command",lock))+
  '<h4>'+t("choose")+'</h4>'+
  row(t("new"),"",input("new",s.newName,'aria-label="'+t("new")+'" '+lock)+button("create",t("okay"),"command",lock))+
  row(t("existing"),"",list("existing",names,s.active))+
  '<h4>'+t("manage")+'</h4>'+
  row(t("copy"),"→ "+s.active,list("copy",names.filter(n=>n!==s.active)))+
  row(t("delete"),"",list("delete",names.filter(n=>!["Default","Arin",s.active].includes(n))))
}
function home(variant){
 if(host==="kt")return locations(variant)
 if(host==="ct")return s.run?field(s.run,"Saved run · 4 checks",button("view-run",s.showRun?"Hide run":"Open run","command",'aria-expanded="'+!!s.showRun+'"'))+
  (s.showRun?'<div class="section run-report"><b>Merchant routes</b><p>3 passed · 1 skipped</p><small>Saved results only. The active checklist is unchanged.</small></div>':"")+
  field(t("run"),s.run,button("delete-run",t("run"),"secondary")):note(t("empty"))
 if(host==="cvn")return '<div class="section"><label>Find supplies'+input("search",s.q,'placeholder="Arrows"')+'</label>'+
  button("find","Search","command primary")+'<small>One lookup. Your route and preferences stay unchanged.</small></div>'+(s.result?note(s.result):"")
 if(host==="ddt")return field("Training reminders",s.changed?"Hunter":"Mage",button("watch",t("watch"),"secondary"))+note("A reminder never buys a spell.")
 return field("Junk protection","Check the saved limit before reviewing items.",button("vendors",t("vendors"),"secondary"))+note("No sales or auctions in this example.")
}
function links(){
 if(!s.child)return providers().map(id=>field(title(id),s.offline.has(id)?"Offline":"Provider settings",button(id,t("open")+" ›","secondary"))).join("")
 const kt=host==="kt"
 const era=kt&&$("client").value==="era"
 const unavailable=era||s.offline.has(s.child)
 const why=era?"Leveling estimates are unavailable on Classic Era.":unavailable?"Enable "+title(s.child)+" to use this option.":"Connected · "+title(s.child)
 return '<div class="section"><div class="line"><b>'+title(s.child)+'</b>'+button("back","‹ "+t("back"),"secondary")+'</div>'+
  tick(kt?"estimate":"provider-"+s.child,kt?"Estimate leveling cost":"Show provider guidance",unavailable)+
  (unavailable?note(why):'<p class="good">'+why+'</p>')+'</div>'
}
const units=["gold","silver","copper"]
function invalidCoin(){
 return units.find(k=>{
  const value=s.draft[k]??pref()[k]
  return !/^[0-9]+$/.test(value)||Number(value)>(k==="gold"?999999:99)
 })
}
function amount(draft){
 if(draft&&invalidCoin())return "—"
 const source=pref()
 return units.map(k=>String((draft?s.draft[k]:null)??source[k])+({gold:"g",silver:"s",copper:"c"}[k])).join(" ")
}
function pricePage(){
 const boxes=units.map((k,i)=>'<label class="coin"><span><i></i>'+t(k)+'</span>'+input(k,s.draft[k]??pref()[k],'type="number" min="0" max="'+(i?99:999999)+'" step="1" required')+'</label>').join("")
 return button("protection","Junk protection "+(s.protect?"▴":"▾"),"secondary",'aria-expanded="'+s.protect+'"')+
  (s.protect?'<div class="section"><p>Keep items worth at least this much. Each coin changes independently.</p><div class="coins">'+boxes+'</div></div>'+
  '<div class="compare-art"><div class="live"><b>'+t("live")+'</b>'+esc(amount(false))+'</div><div class="preview"><b>'+t("preview")+'</b><span>'+esc(amount(true))+'</span></div></div>'+
  '<div class="line">'+button("cancel",t("cancel"),"secondary")+button("save",t("save"),"command primary",Object.keys(s.draft).length?"":"disabled")+'</div>':"")
}
function appearance(){
 return tick("compact","Compact notices")+'<div class="compare-art"><div class="live"><b>'+t("live")+'</b>'+(pref().compact?"Compact":"Full details")+'</div><div class="preview"><b>'+t("preview")+'</b>'+(pref().compact?"Iron Ore × 3":"Iron Ore × 3 · Sample inventory")+'</div></div>'
}
function content(variant){
 if(["empty","loading","missing"].includes(fault())){
  const detail=fault()==="missing"?app()+" / "+target()+" / "+({profiles:"switch",plans:"removePlan",vendors:"limit",home:host==="kt"?"locations":"summary"}[s.page]||"options")+" · ":""
  return note(detail+t(fault()==="missing"?"failed":fault()),fault()==="missing")+button("retry",fault()==="loading"?"Finish sample load":t("retry"))
 }
 switch(s.page){
  case "home":return home(variant)
  case "profiles":return profiles()
  case "integrations":return links()
  case "appearance":return appearance()
  case "plans":return s.plans.length?field("Imported plan","Saved runs remain available.",select("plans",s.plans.map(k=>[k,k]),s.plan))+field(t("remove"),s.plan,button("remove",t("remove"))):note(t("empty"))
  case "vendors":return pricePage()
  case "advanced":return tick("debug","Record debug information")+note("Recording is local to this profile.")+
    (host==="cvn"?field(t("clear"),s.debugEntries+" entries",button("clear-log",t("clear"),"command",s.debugEntries?"":"disabled")):"")
  case "about":return field(app(),"LibThatThat · minor 17 candidate","")+'<p>'+esc("/"+host+" settings home")+'</p>'
  case "watch":return '<div class="section"><b>'+(s.changed?"Hunter":"Mage")+'</b>'+tick(s.changed?"hunter":"mage",s.changed?"Watch Arcane Shot":"Watch Frost Nova")+'</div>'
  case "progress":return field("Training plan",s.changed?"Hunter":"Mage","3 / 8")
  case "materials":return tick("ore","Track Copper Ore")+tick("linen","Track Linen Cloth")
  case "restock":return tick("ammo","Warn when arrows run low")
  case "navigation":return tick("hearth","Use hearthstone location in instances")
  case "auctions":return tick("fees","Include auction fees in estimates")
  case "ignored":return tick("keep","Always keep Linen Cloth")
 }
}
function navigation(){
 const rail=pages().map((k,i)=>(i===hosts[host][1].length+1?"<small>Addon</small>":"")+'<button class="flat" data-page="'+k+'" '+(s.page===k?'aria-current="page"':"")+'>'+t(k)+(k===s.page?'<span class="mark" aria-hidden="true">✓</span>':"")+'</button>').join("")
 return '<div class="rail" role="group" aria-label="'+t("next")+'">'+rail+'</div><label class="compact"><span>'+t("next")+'</span>'+select("next",pages().map(k=>[k,t(k)]),s.page)+'</label>'
}
const emblem='<svg viewBox="0 0 32 32" aria-hidden="true"><path fill="#e3b86f" d="M5 8 16 3l11 5-11 6z"/><path fill="#937448" d="M5 10l10 6v12L5 22z"/><path fill="#72ccba" d="m17 16 10-6v12l-10 6z"/><path stroke="#14282a" stroke-width="2" d="m11 6 11 6v6"/></svg>'
function panel(variant){
 const header='<div class="head"><div class="owner-icon">'+emblem+'</div><div class="title"><h2>'+app()+'</h2><small>'+t("profiles")+" · "+esc(s.active)+'</small></div>'+button("close","×","square close",'aria-label="'+t("close")+'" title="'+t("close")+'"')+'</div>'
 const name=title(s.child||s.page)
 const body='<div class="pane"><h3>'+esc(name)+'</h3>'+(s.error?note(s.error,true):"")+content(variant)+'</div>'
 const draft=(s.page==="profiles"&&s.newName)||(s.page==="vendors"&&s.protect&&Object.keys(s.draft).length)
 const foot='<div class="foot"><small>'+esc(path())+'</small><small>'+esc(variant==="prior"?"16 · Registered group":draft?"Draft":"Arin · "+$("client").selectedOptions[0].textContent)+'</small></div>'
 return '<div class="demo" data-skin="b">'+header+'<div class="shell">'+navigation()+body+'</div>'+foot+'</div>'
}
function display(){
 const stage=$("stage")
 stage.style.setProperty("--width",$("width").value+"px")
 document.documentElement.style.setProperty("--scale",$("scale").value/100)
 stage.className=$("scene").value+($("short").checked?" short":"")+($("clear").checked?" glass":"")
 $("screen").classList.toggle("narrow",$("width").value!=="940")
 $("screen").lang=$("language").value
 $("category").disabled=fault()==="launcher"
}
function launchTools(){
 $("fault").value=fault()
 const options=categories().map(id=>'<option value="'+id+'">'+esc(title(id))+'</option>')
 $("target").innerHTML=options.join("")
 $("target").value=host==="st"?"home":s.page
 $("slash").value=path()
 $("route").textContent=fault()==="launcher"?"Game categories unavailable. The slash command still works.":app()+" · Home is the root. Both paths use the same window."
 $("change").textContent=hosts[host][3]
 if(s.page==="integrations"){
  const id=s.child||"auctionator"
  $("change").textContent=(s.offline.has(id)?"Reconnect ":"Disconnect ")+title(id)
 }
}
function render(focus,variant,keep=false){
 const old=all(".pane").map(n=>n.scrollTop)
 const kt=host==="kt"&&s.page==="home"&&s.open
 const compare=kt&&way==="all"
 $("variants").hidden=!kt
 $("compare").textContent=compare?"Single view":"Compare all"
 $("compare").setAttribute("aria-pressed",compare)
 all("[data-option]").forEach(b=>b.setAttribute("aria-pressed",b.dataset.option===way))
 all("[data-host]").forEach(b=>b.setAttribute("aria-current",b.dataset.host===host))
 $("screen").classList.toggle("multi",compare)
 $("screen").innerHTML=s.open?(compare?["a","b","c"]:[kt?way:"a"]).map(v=>'<div class="sample" data-way="'+v+'">'+(compare?'<strong>'+names[v]+'</strong>':"")+panel(v)+'</div>').join(""):button("reopen",app()+" · "+t("open"))
 if(keep)all(".pane").forEach((n,i)=>n.scrollTop=old[i]||0)
 $("brief").textContent=hosts[host][2]
 launchTools()
 display()
 counters()
 if(!focus)return
 const sample=document.querySelector('[data-way="'+variant+'"]')||$("screen")
 const b=sample.querySelector('[data-act="'+focus+'"]')||sample.querySelector('[data-page="'+focus+'"]')
 const compact=sample.querySelector('[data-act="next"]')
 const fallback=compact?.offsetWidth?compact:sample.querySelector('[data-act="close"]')
 ;(b?.offsetWidth&&!b.disabled?b:fallback)?.focus()
}
function open(id,route){
 if(pending)return
 if(!routes().includes(id)){trace("Unknown page · Try /"+host+" settings home.");return}
 if(!s.open){s.open=true;s.opens++}
 else s.refreshes++
 const [page,child=""]=id.split("/")
 if(page!=="home")s.showRun=false
 s.page=page
 s.child=child
 s.error=""
 trace(route+" → "+app()+" · "+title(child||page)+".")
 render(child?"back":page)
}
function changeHost(id){
 $("outside").hidden=true
 if(s&&s!==stores[id]){s.open=false;s.draft={};s.newName=""}
 host=id
 s=stores[id]
 if(!s.registered)register()
 open("home","Game Settings")
}
function dismiss(){
 s.open=false
 s.showRun=false
 s.newName=""
 s.draft={}
 s.error=""
 trace("Window closed · Unsaved input discarded.")
 render("reopen")
}
function refresh(reason){
 s.attempt++
 if(s.open)s.refreshes++
 trace(s.open?reason+" · View refreshed once.":reason+" · No active subscriber.")
 render(null,null,true)
}
function actionQuestion(op,key,trigger){
 if(pending)return
 const from=s.active,owner=s,token=s.attempt
 const named=["remove","run","clear"].includes(op)
 const subject=app()+" · "+(op==="copy"?key+" → "+from:op==="switch"?from+" → "+key:key)
 const description=t(op+"Body")
 pending={op,trigger,apply(){
  const valid=s===owner&&token===s.attempt&&from===s.active&&
    (named?(op==="run"?s.run===key:op==="clear"?s.debugEntries>0&&s.debugEntries+" entries"===key:s.plan===key&&s.plans.includes(key)):fault()!=="lock"&&s.profiles.has(key))
  if(!valid){s.error=t("stale");trace(s.error);return}
  commit(t(op)+" · "+subject,()=>{
   if(op==="remove"){s.plans=s.plans.filter(k=>k!==key);s.plan=s.plans[0]}
   else if(op==="run"){s.run="";s.showRun=false}
   else if(op==="clear")s.debugEntries=0
   else if(op==="reset")s.profiles.set(from,base())
   else if(op==="switch")s.active=key
   else if(op==="copy")s.profiles.set(from,{...s.profiles.get(key)})
   else if(op==="delete")s.profiles.delete(key)
   if(!named&&op!=="delete"){s.newName="";s.draft={}}
  })
 }}
 s.prompts++
 trace("One confirmation · "+subject+".")
 const dialog=$("prompt")
 dialog.className=""
 dialog.innerHTML='<div class="bar"><h2 id="prompt-title">'+t(op)+'</h2></div><div class="dialog-body"><b class="subject">'+esc(subject)+'</b><p>'+description+'</p></div><div class="simulate">'+button("invalidate","Simulate target change")+'</div><div class="actions">'+button("decline",t("cancel"))+button("accept",t(op))+'</div>'
 dialog.showModal()
 show("decline").focus()
}
function drawer(){
 pending={trigger:"details",variant:"c"}
 const dialog=$("prompt")
 dialog.className="drawer"
 dialog.innerHTML='<div class="bar"><h2 id="prompt-title">'+t("where")+'</h2></div><div class="dialog-body"><p>'+t("whereHelp")+'</p>'+chooser()+'<p role="status">'+(pref().tint?"Each choice is saved immediately.":t("tintHelp"))+'</p></div><div class="actions">'+button("decline",t("done"))+'</div>'
 dialog.showModal()
 show("decline").focus()
}
function finish(apply){
 const request=pending
 if(!request)return
 pending=null
 $("prompt").close()
 $("prompt").replaceChildren()
 if(apply)request.apply()
 else trace(request.op?"Cancelled · No changes.":"Locations closed · Current choices kept.")
 render(request.trigger,request.variant,true)
}
function newProfile(){
 const key=s.newName.trim()
 const duplicate=[...s.profiles.keys()].some(existing=>existing.toLowerCase()===key.toLowerCase())
 if(!key||[...key].length>50||/[\x00-\x1f\x7f|]/.test(key)||duplicate){
  s.error="Use a unique profile name of 1–50 characters without control or pipe characters."
  trace(s.error)
 }else commit("Create "+key,()=>{
  s.profiles.set(key,base())
  s.active=key
  s.newName=""
  s.draft={}
 })
 render("new",null,true)
}
function savePrice(){
 const bad=invalidCoin()
 if(bad){
  s.error="Enter 0–999999 gold and 0–99 silver and copper. Use whole numbers."
  trace(s.error)
  render(bad)
  return
 }
 const values=Object.fromEntries(units.map(k=>[k,Number(s.draft[k]??pref()[k])]))
 commit("Junk protection",()=>{Object.assign(pref(),values);s.draft={}})
 render("gold",null,true)
}
function search(){
 const query=s.q.trim().toLowerCase()
 s.result=query&&"iron arrows".includes(query)?(s.changed?"Borin · 125 yd":"Fenna · 87 yd")+" · Iron arrows":"No match. Try arrows."
 s.calls++
 trace("One sample search · No navigation or writes.")
 render("search")
}
function back(){
 const previous=s.child
 open("integrations","Back")
 show(previous)?.focus()
}
function handle(e){
 if(pending&&!$("prompt").contains(e.target))return
 const control=e.target.closest("button")
 if(!control||control.disabled)return
 if(control.dataset.page){open(control.dataset.page,"Sidebar");return}
 const id=control.dataset.act
 const variant=control.closest(".sample")?.dataset.way
 switch(id){
  case "close":dismiss();return
  case "reopen":open(target(),"Reopen");return
  case "retry":s.fault="ok";s.calls++;refresh("Settings loaded");show("close").focus();return
  case "details":
   if(variant==="c"){drawer();return}
   s.expanded=!s.expanded
   break
  case "switch":actionQuestion("switch",alternate(),id);return
  case "reset-profile":actionQuestion("reset",s.active,id);return
  case "create":newProfile();return
  case "view-run":
   s.showRun=!s.showRun
   if(s.showRun)s.calls++
   trace(s.showRun?"Opened the saved run · Stormwind · 4 checks.":"Saved run hidden.")
   break
  case "delete-run":actionQuestion("run",s.run,id);return
  case "clear-log":actionQuestion("clear",s.debugEntries+" entries",id);return
  case "remove":actionQuestion("remove",s.plan,id);return
  case "accept":finish(true);return
  case "decline":finish(false);return
  case "invalidate":
   s.attempt++
   control.disabled=true
   control.textContent="Target changed"
   show("decline").focus()
   return
  case "find":search();return
  case "protection":s.protect=!s.protect;break
  case "save":savePrice();return
  case "cancel":s.draft={};s.error="";trace("Draft cancelled · Saved amount unchanged.");break
  case "back":back();return
  default:open(providers().includes(id)?"integrations/"+id:id,"Deep link");return
 }
 render(id,variant,true)
}
function edit(e){
 const el=e.target
 const id=el.dataset.act
 if(el.disabled||pending&&!$("prompt").contains(el))return
 const variant=el.closest(".sample")?.dataset.way
 if(el.type==="checkbox"){
  const ok=commit((s.child||s.page)+" / "+id,()=>{pref()[id]=el.checked})
  if(el.closest("dialog")){
   el.checked=pref()[id]
   $("prompt").querySelector('[role="status"]').textContent=ok?s.status:s.error
   s.error=""
   if(ok)render(null,null,true)
  }else render(id,variant,true)
 }else if(id==="next")open(el.value,"Page picker")
 else if(id==="plans"){s.plan=el.value;render(id)}
 else if(["existing","copy","delete"].includes(id)&&el.value){
  const selected=el.value
  el.value=id==="existing"?s.active:""
  actionQuestion(id==="existing"?"switch":id,selected,id)
 }
}
$("screen").oninput=e=>{
 const k=e.target.dataset.act
 if(k==="new")s.newName=e.target.value
 if(k==="search")s.q=e.target.value
 if(units.includes(k)){
  s.draft[k]=e.target.value
  document.querySelector(".preview span").textContent=amount(true)
  show("save").disabled=false
 }
}
$("screen").onkeydown=e=>{
 if(e.key==="Escape"){
  e.preventDefault()
  if(s.showRun){s.showRun=false;render("view-run");return}
  if(s.page==="vendors"&&s.protect&&Object.keys(s.draft).length){s.draft={};s.error="";render("gold");return}
  if(s.page==="profiles"&&s.newName){s.newName="";s.error="";render("new");return}
  if(s.child){back();return}
  dismiss()
 }
 if(e.key!=="Enter")return
 if(e.target.dataset.act==="new")newProfile()
 if(e.target.dataset.act==="search")search()
}
$("screen").onclick=$("prompt").onclick=handle
$("screen").onchange=$("prompt").onchange=edit
$("prompt").oncancel=e=>{e.preventDefault();finish(false)}
$("category").onclick=()=>open($("target").value,"Game Settings")
$("command").onsubmit=e=>{
 e.preventDefault()
 const [prefix,verb,page,child,extra]=$("slash").value.trim().toLowerCase().split(/\s+/)
 if(!["/"+host,"/"+app().toLowerCase().replace(/[^a-z]/g,"")].includes(prefix)||extra){trace("Try /"+host+" settings home.");return}
 if(!verb){
  if(host==="st"||host==="ct"){
   const outside=$("outside")
   outside.hidden=!outside.hidden
   outside.textContent=host==="st"?"SellThat report · Confirmed sales · 12g 40s":"CheckThat card · Merchant routes · 4 checks"
   trace(prefix+" · "+(outside.hidden?"Host view hidden.":"Host view shown.")+" Settings unchanged.")
  }else open("home","Bare command")
  return
 }
 if(verb!=="settings"||child&&host!=="st"){trace("Try /"+host+" settings home.");return}
 open(child?page+"/"+child:page||"home","Slash command")
}
$("register").onclick=register
$("change").onclick=()=>{
 if(s.page==="integrations"||host==="kt"){
  const id=s.child||"auctionator"
  if(s.offline.has(id))s.offline.delete(id);else s.offline.add(id)
 }
 else if(host==="ct")s.plan=s.plans.find(k=>k!==s.plan)||s.plan
 else s.changed=!s.changed
 refresh($("change").textContent)
}
for(const k of ["language","client","fault","tail"])$(k).onchange=()=>{
 if(k==="fault"){s.fault=$("fault").value;s.failedPage=target();s.error=""}
 if(k==="tail"&&!pages().includes(s.page)){s.page="home";s.child="";s.error="";s.newName=""}
 refresh("Example updated")
}
for(const k of ["width","scale","short","scene","clear"])$(k).onchange=display
$("topics").innerHTML=Object.entries(hosts).map(([k,[name]])=>'<button data-host="'+k+'">'+esc(name)+'</button>').join("")
all("[data-host]").forEach(b=>b.onclick=()=>changeHost(b.dataset.host))
all("[data-option]").forEach(b=>b.onclick=()=>{way=b.dataset.option;render()})
$("compare").onclick=()=>{way=way==="all"?"a":"all";render()}
document.addEventListener("focusin",e=>{
 const el=e.target
 $("focus").textContent="Focus · "+(el.getAttribute("aria-label")||el.dataset.act||el.dataset.page||el.id||el.textContent)
})
function launch(hash,reset=false){
 const interrupted=!!pending
 if(interrupted)finish(false)
 if(reset){
  all(".tools select,aside select").forEach(el=>el.selectedIndex=0)
  $("short").checked=$("clear").checked=false
  stores=Object.fromEntries(Object.keys(hosts).map(k=>[k,initial()]))
 }
 const [id,design,child]=hash.split("/")
 way=design==="compare"?"all":["a","b","c","prior"].includes(design)?design:"a"
 changeHost(Object.hasOwn(hosts,id)?id:"kt")
 if(pages().includes(design))open(design+(child?"/"+child:""),"Deep link")
 if(interrupted)trace("Navigation cancelled the active prompt. No action was applied.")
}
$("reset").onclick=()=>launch("",true)
window.addEventListener("hashchange",()=>launch(location.hash.slice(1)))
launch(location.hash.slice(1),true)
