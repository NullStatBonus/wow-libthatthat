// Exercise the portable review file without a web server or a game client.
const {chromium} = require("playwright-core")
const assert = require("node:assert/strict")
const {pathToFileURL} = require("node:url")
const {resolve} = require("node:path")

async function run() {
  const browser = await chromium.launch(process.env.CI ? {channel:"chrome"} : {})
  try {
    const page = await browser.newPage({offline:true})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("console", message => { if (message.type() === "error") errors.push(message.text()) })
    page.setDefaultTimeout(3000)
    const file = pathToFileURL(resolve("skills/ltt-addon-quickstart/assets/review.html"))
    const find = selector => page.locator(selector)
    const open = async id => {
      await find('nav a[href="#'+id+'"]').click()
      assert(await find("#"+id).isVisible())
    }
    await page.goto(file.href)
    for (const width of [320,340,580,768,940,1024,1440]) {
      await page.setViewportSize({width,height:width < 600 ? 480 : 800})
      for (const id of ["supplies","days","snapshot","settings","scan"]) {
        await open(id)
        if (id === "settings") await find("#pages button").nth(1).click()
        assert.deepEqual(await page.evaluate(() => {
          const nodes = document.querySelectorAll("html,section,.window,aside,button")
          return [...nodes].filter(n => n.scrollWidth > n.clientWidth+1).map(n => n.tagName)
        }), [], id+" at "+width)
        if (id === "settings") await find("#pages button").first().click()
      }
    }
    await open("supplies")
    await find("#stock button").first().focus()
    await page.keyboard.press("Tab")
    await page.keyboard.press("Enter")
    assert.match(await find("#itemDetail").textContent(), /Healing potion.*4 more/)
    await find("#restock").click()
    assert(await find("#stock").isHidden())
    await find("#restock").click()
    await open("days")
    await find("#bars button").first().click()
    assert.equal(await find("#totals button").first().getAttribute("aria-pressed"), "true")
    await find("#totals button").last().click()
    assert.equal(await find("#bars button").last().getAttribute("aria-pressed"), "true")
    await open("snapshot")
    await find("#append").click()
    await find("#report").click()
    assert.equal(await find("#payload").inputValue(), "TrailKit\nItems checked 32")
    assert(await find("#payload").evaluate(n => n.selectionEnd === n.value.length && n.selectionStart === 0))
    await page.keyboard.press("Escape")
    assert(await find("#copy").isHidden())
    assert(await find("#report").evaluate(n => n === document.activeElement))
    await open("settings")
    await find("#greeting").uncheck()
    const change = async value => {
      await find("#pages button").nth(1).click()
      await find("#profile").selectOption(value)
      await find("#pages button").first().click()
    }
    await change("Raid")
    await find("#greeting").check()
    await change("Default")
    assert(!(await find("#greeting").isChecked()))
    await change("Raid")
    assert(await find("#greeting").isChecked())
    await open("scan")
    await find("#next").click()
    assert(await find("#meter").isHidden())
    await find("#next").click()
    assert.equal(await find("#meter").getAttribute("value"), "17")
    await find("#cancel").click()
    assert(await find("#meter").isHidden())
    for (let i=0; i<4; i++) await find("#next").click()
    assert.match(await find("#scanDetail").textContent(), /Complete/)
    await page.goto(file.href+"#days")
    assert(await find("#days").isVisible())
    assert.deepEqual(errors, [])
    console.log("5 interactive tasks and 35 viewport checks passed")
  } finally { await browser.close() }
}
run().catch(error => { console.error(error); process.exitCode = 1 })
