// Playwright drives the static reference only. No game files or network are needed.
const {chromium}=require("playwright-core")
const assert=require("node:assert/strict")
const {pathToFileURL}=require("node:url")
const {resolve}=require("node:path")

async function audit(page){
  const problems=await page.evaluate(()=>{
    const doc=document.documentElement, panel=document.querySelector(".panel")
    const problems=[], box=panel.getBoundingClientRect(), footer=panel.querySelector("footer").getBoundingClientRect()
    for(const id of ["title","amount"]){
      const r=document.getElementById(id).getBoundingClientRect()
      if(r.top<0||r.bottom>Math.min(footer.top,innerHeight))problems.push("hidden "+id)
    }
    if(doc.scrollWidth>innerWidth || box.height>innerHeight || box.bottom>innerHeight+1 || footer.bottom>box.bottom+1)
      problems.push("panel bounds")
    for(const node of panel.querySelectorAll("button,h2,p,header,footer,.content")){
      if(!node.clientHeight)continue
      if(node.scrollWidth>node.clientWidth+1 || (!node.matches(".content")&&node.scrollHeight>node.clientHeight+1))
        problems.push("clipped "+(node.id||node.tagName))
    }
    // Compare text and actions with the least favorable stop of each scene.
    const scene=panel.closest(".scene")
    const rgb=s=>s.match(/[\d.]+/g).slice(0,3).map(Number)
    function luminance(channels){
      const weights=[.2126,.7152,.0722]
      const mix=c=>c.reduce((sum,v,i)=>sum+v*weights[i],0)
      if(scene.classList.contains("gray"))channels=channels.map(()=>mix(channels))
      return mix(channels.map(v=>v/255).map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4))
    }
    const gradient=getComputedStyle(scene).backgroundImage.match(/rgb\([^)]+\)/g)
    const backgrounds=panel.classList.contains("clear")?gradient:[getComputedStyle(panel).backgroundColor]
    for(const id of ["host","sample","amount","title","reason","exit","more","once","allow"]){
      const node=document.getElementById(id)
      if(!node?.clientHeight||node.disabled)continue
      const style=getComputedStyle(node)
      const fg=luminance(rgb(style.color))
      for(const base of node.tagName==="BUTTON"?[style.backgroundColor]:backgrounds){
        const bg=luminance(rgb(base))
        if((Math.max(fg,bg)+.05)/(Math.min(fg,bg)+.05)<4.5)problems.push("contrast "+id)
      }
    }
    const exit=document.getElementById("exit"), r=exit.getBoundingClientRect()
    if(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)!==exit)problems.push("exit covered")
    if(document.activeElement!==exit||getComputedStyle(exit).outlineStyle==="none")problems.push("exit focus")
    if(panel.querySelector(".content").getBoundingClientRect().bottom>footer.top+.5)problems.push("content over exit")
    return problems
  })
  return problems
}
async function run(){
  const browser=await chromium.launch(process.env.CI?{channel:"chrome"}:{})
  try{
    const page=await browser.newPage({reducedMotion:"reduce"})
    page.setDefaultTimeout(5000)
    const errors=[]
    page.on("pageerror",e=>errors.push(e.message))
    page.on("console",m=>{if(["error","warning"].includes(m.type()))errors.push(m.text())})
    page.on("request",r=>{if(!r.url().startsWith("file:"))errors.push(r.url())})
    await page.goto(pathToFileURL(resolve("docs/ux-review.html")).href)
    const el=s=>page.locator(s)
    assert.match(await el("main").ariaSnapshot(),/button "Buy once"/)
    const active=async s=>assert(await el(s).evaluate(n=>n===document.activeElement),s)
    const escape=()=>page.keyboard.press("Escape")
    async function checkQuote(target){
      await active(target)
      await page.waitForFunction(()=>["amount","exit"].every(id=>{
        const r=document.getElementById(id).getBoundingClientRect()
        return r.top>=0 && r.bottom<=innerHeight
      }))
    }
    let checks=0
    for(const [width,height] of [[340,340],[580,400],[940,640]]){
      await page.setViewportSize({width,height})
      for(const lang of ["en","de","ru","zh"]){
        await el("#locale").selectOption(lang)
        for(const task of ["buy","sale","stock","ammo"]){
          const scene=checks+Math.floor(checks/4)
          for(const key of ["light","gray","clear"])await el("#"+key).setChecked(
            key==="clear"?scene%2===0:key==="gray"?checks%3!==1:scene%4<2)
          await el('[data-id="'+task+'"]').focus()
          await page.keyboard.press("Enter")
          assert.deepEqual(await audit(page),[],[width,height,lang,task].join("/"))
          if(task==="stock"){
            for(const count of ["0","1","8"]){
              await el("#count").selectOption(count)
              assert((await el("#amount").innerText()).includes(count))
            }
          }
          if(task==="buy"||task==="sale"){
            const cost=(await el("#amount").innerText()).replace(/\D/g,"")
            assert(cost.endsWith(task==="buy"?"500":"4200"))
          }
          await el("#exit").focus()
          if(task==="buy"){
            await page.keyboard.press("Shift+Tab")
            await checkQuote("#allow")
            await page.keyboard.press("Tab")
          }
          if(task==="buy"||task==="sale"){
            await page.keyboard.press("Tab")
            await checkQuote("#once")
            await page.keyboard.press("Shift+Tab")
          }
          if(task==="buy")await page.keyboard.press("Shift+Tab")
          await page.keyboard.press("Shift+Tab")
          await active("#more")
          await page.waitForFunction(()=>document.getElementById("exit").getBoundingClientRect().bottom<=innerHeight)
          await page.keyboard.press("Enter")
          await active("#back")
          await el("#value").fill("121")
          await page.keyboard.press("Enter")
          await active("#value")
          assert(await el("#error").isVisible())
          await escape()
          await page.waitForFunction(()=>document.activeElement.id==="more")
          assert(await el(".panel").isVisible())
          await escape()
          await active("#again")
          await page.keyboard.press("Enter")
          await active("#exit")
          assert.deepEqual(await audit(page),[],[width,height,lang,task,"replay"].join("/"))
          if(process.env.UX_SHOTS && lang==="en" && width===940)
            await page.screenshot({path:resolve(process.env.UX_SHOTS,task+".png"),fullPage:true})
          checks++
        }
      }
    }
    await page.setViewportSize({width:340,height:340})
    await el("#locale").selectOption("ru")
    await el('[data-id="buy"]').focus()
    await page.keyboard.press("Enter")
    await el("#more").click()
    await el("#value").fill("120")
    await page.keyboard.press("Enter")
    await active("#more")
    await page.keyboard.press("Shift+Tab")
    await active(".content")
    await page.keyboard.press("End")
    await page.waitForFunction(()=>{
      const node=document.querySelector(".content")
      return node.scrollTop>0 && node.scrollTop+node.clientHeight>=node.scrollHeight-1
    })
    assert(await el(".content").evaluate(node=>node.style.fontSize==="120%"))
    await page.keyboard.press("Escape")
    await active("#again")
    await page.keyboard.press("Enter")
    await active("#exit")
    assert.deepEqual(await audit(page),[],"Russian 120% replay")
    // Make sure clipped amounts, blocked dismissal and missing focus cannot go green.
    await el('[data-id="buy"]').focus()
    await page.keyboard.press("Enter")
    await page.addStyleTag({content:"#amount{height:1px;overflow:hidden}#exit{pointer-events:none;outline:none;color:#182834;background:#182834}"})
    const negative=await audit(page)
    for(const failure of ["clipped amount","exit covered","exit focus","contrast exit"])assert(negative.includes(failure),failure)
    assert.deepEqual(errors,[])
    console.log(checks+" browser tasks passed, 4 injected failures detected")
  }finally{await browser.close()}
}
run().catch(error=>{console.error(error);process.exitCode=1})
