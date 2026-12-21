/* Bootstraps Fengari Lua 5.3 with WoW 5.1 shims and executes real LibStub + LibThatThat-1.0.lua */
(function () {
  "use strict";

  const LUA_BOOTSTRAP = `
LibStub = nil
local js = require("js")
local host = js.global.__WOW_HOST

unpack = table.unpack
tinsert = table.insert
tremove = table.remove
format = string.format
strmatch = string.match
strfind = string.find
strlower = string.lower
strupper = string.upper
strlen = string.len
gsub = string.gsub
date = os.date
time = os.time
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function strtrim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
function strsplit(sep, s)
    local out = {}
    for part in tostring(s or ""):gmatch("([^" .. sep .. "]+)") do out[#out + 1] = part end
    return table.unpack(out)
end

local proxyCache = {}
local function wrapObj(raw)
    if raw == nil or raw == js.null then return nil end
    if proxyCache[raw] then return proxyCache[raw] end
    local proxy = {}
    local mt = {
        __raw = raw,
        __index = function(self, k)
            local v = raw[k]
            if v == nil or v == js.null then return nil end
            if host:IsFn(v) then
                if k == "SetScript" or k == "HookScript" then
                    return function(_, ev, fn)
                        if type(fn) == "function" then
                            local wrapped = function(_, _, ...)
                                return fn(self, ...)
                            end
                            return v(raw, ev, wrapped)
                        end
                        return v(raw, ev, nil)
                    end
                elseif k == "GetCenter" or k == "GetMinMaxValues" or k == "GetPoint" then
                    return function(_, ...)
                        local res = v(raw, ...)
                        if res == nil or res == js.null then return nil end
                        local out = {}
                        for i = 0, (res.length or 0) - 1 do
                            local item = res[i]
                            if (type(item) == "userdata" or type(item) == "table") and item ~= js.null then
                                out[#out + 1] = item._node and wrapObj(item) or item
                            elseif item == js.null then
                                out[#out + 1] = nil
                            else
                                out[#out + 1] = item
                            end
                        end
                        return table.unpack(out)
                    end
                elseif k == "CreateTexture" or k == "CreateFontString" or k == "CreateLine"
                    or k == "GetParent" or k == "GetScrollChild"
                    or k == "SetHighlightTexture" or k == "SetNormalTexture" or k == "SetPushedTexture"
                    or k == "SetThumbTexture" or k == "GetHighlightTexture" or k == "GetPushedTexture"
                    or k == "GetThumbTexture" then
                    return function(_, ...)
                        local n = select("#", ...)
                        local args = {...}
                        for i = 1, n do
                            local m = args[i] ~= nil and getmetatable(args[i])
                            if m and m.__raw then args[i] = m.__raw end
                        end
                        return wrapObj(v(raw, table.unpack(args, 1, n)))
                    end
                else
                    return function(_, ...)
                        local n = select("#", ...)
                        local args = {...}
                        for i = 1, n do
                            local m = args[i] ~= nil and getmetatable(args[i])
                            if m and m.__raw then args[i] = m.__raw end
                        end
                        local res = v(raw, table.unpack(args, 1, n))
                        if res == js.null then return nil end
                        return res
                    end
                end
            elseif type(v) == "userdata" and v ~= js.null and k == "ScrollBar" then
                return wrapObj(v)
            elseif v == js.null then
                return nil
            end
            return v
        end,
    }
    setmetatable(proxy, mt)
    proxyCache[raw] = proxy
    return proxy
end

UIParent = wrapObj(host.UIParent)
GameTooltip = wrapObj(host.GameTooltip)

function CreateFrame(ft, name, parent, template)
    local p = parent
    local m = p and getmetatable(p)
    if m and m.__raw then p = m.__raw end
    local f = wrapObj(host:CreateFrame(ft, name, p, template))
    if name and type(name) == "string" and name ~= "" then _G[name] = f end
    return f
end

function GetTime() return host:GetTime() end
function InCombatLockdown() return host:InCombatLockdown() end
function IsShiftKeyDown() return host:IsShiftKeyDown() end
function GetLocale() return host:GetLocale() end
function PlaySound(id, ch) return host:PlaySound(id, ch) end
function PlaySoundFile(path, ch) return host:PlaySound(path, ch) end
C_Timer = { After = function(sec, fn) host:After(sec, fn) end }
function print(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
    host:Log(table.concat(parts, "\\t"))
end

CLOSE = "Close"
OKAY = "Okay"
CANCEL = "Cancel"
RESET = "Reset"
DEFAULT = "Default"
`;

  let libStubSrc = null;
  let lttSrc = null;
  let runtime = null;
  let activeDemo = window.LTT_DEMOS[0];

  const stageEl = document.getElementById("wow-stage");
  const editorEl = document.getElementById("lua-editor");
  const consoleEl = document.getElementById("console-log");
  const listEl = document.getElementById("demo-list");
  const titleEl = document.getElementById("stage-title");
  const subEl = document.getElementById("stage-sub");
  const widthSel = document.getElementById("stage-width");
  const styleSel = document.getElementById("button-style");
  const workspaceEl = document.querySelector(".workspace");
  const toggleCodeBtn = document.getElementById("toggle-code-btn");
  const toastEl = document.getElementById("event-toast");
  let toastTimer = null;

  function appendLog(msg) {
    const ts = new Date().toTimeString().slice(0, 8);
    consoleEl.textContent += `[${ts}] ${msg}\n`;
    consoleEl.scrollTop = consoleEl.scrollHeight;
    if (toastEl && !workspaceEl.classList.contains("code-open")) {
      toastEl.textContent = msg;
      toastEl.classList.add("show");
      clearTimeout(toastTimer);
      toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2600);
    }
  }

  async function fetchFirst(urls) {
    for (const url of urls) {
      try {
        const res = await fetch(url);
        if (res.ok) return await res.text();
      } catch (_) {}
    }
    throw new Error("Could not load " + urls.join(" or "));
  }

  async function loadSources() {
    if (libStubSrc && lttSrc) return;
    const isRepo = location.pathname.includes("/docs/playground/");
    const stubUrls = isRepo ? ["../../vendor/LibStub.lua", "./vendor/LibStub.lua"] : ["./vendor/LibStub.lua", "../../vendor/LibStub.lua"];
    const lttUrls = isRepo ? ["../../LibThatThat-1.0.lua", "./LibThatThat-1.0.lua"] : ["./LibThatThat-1.0.lua", "../../LibThatThat-1.0.lua"];
    [libStubSrc, lttSrc] = await Promise.all([fetchFirst(stubUrls), fetchFirst(lttUrls)]);
  }

  function runLua(demoCode) {
    if (!libStubSrc || !lttSrc) return;
    consoleEl.textContent = "";
    if (runtime) runtime.destroy();

    const w = Number(widthSel.value) || 760;
    stageEl.style.width = w + "px";
    runtime = new window.WowRuntime(stageEl, appendLog);
    window.__WOW_HOST = runtime.buildLuaHost();

    const fullScript = [
      LUA_BOOTSTRAP,
      `PLAYGROUND_WIDTH = ${w}`,
      `PLAYGROUND_STYLE = "${styleSel.value || "steel"}"`,
      `assert(load([==[${libStubSrc}]==], "LibStub.lua"))()`,
      `assert(load([==[${lttSrc}]==], "LibThatThat-1.0.lua"))()`,
      demoCode,
      `require("js").global.__WOW_HOST:LayoutNow()`,
    ].join("\n");

    try {
      window.fengari.load(fullScript)();
      runtime.layoutAll();
      setTimeout(() => runtime && runtime.layoutAll(), 40);
    } catch (err) {
      appendLog("Error: " + (err && err.message ? err.message : String(err)));
    }
  }

  function selectDemo(demo) {
    activeDemo = demo;
    for (const btn of listEl.querySelectorAll(".demo-btn")) {
      btn.classList.toggle("active", btn.dataset.id === demo.id);
    }
    titleEl.textContent = demo.title;
    subEl.textContent = demo.archetype;
    editorEl.value = demo.lua;
    if (location.hash !== "#" + demo.id) history.replaceState(null, "", "#" + demo.id);
    runLua(demo.lua);
  }

  function buildSidebar() {
    listEl.innerHTML = "";
    for (const demo of window.LTT_DEMOS) {
      const btn = document.createElement("button");
      btn.className = "demo-btn";
      btn.dataset.id = demo.id;
      btn.innerHTML = `<strong>${demo.title}</strong><small>${demo.subtitle}</small>`;
      btn.addEventListener("click", () => selectDemo(demo));
      listEl.appendChild(btn);
    }
  }

  document.getElementById("run-btn").addEventListener("click", () => runLua(editorEl.value));
  document.getElementById("reset-btn").addEventListener("click", () => selectDemo(activeDemo));
  document.getElementById("copy-btn").addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(editorEl.value);
      appendLog("Copied Lua snippet to clipboard.");
    } catch (_) {
      appendLog("Select and copy from the editor.");
    }
  });
  document.getElementById("clear-log").addEventListener("click", () => { consoleEl.textContent = ""; });
  toggleCodeBtn.addEventListener("click", () => {
    const open = workspaceEl.classList.toggle("code-open");
    toggleCodeBtn.textContent = open ? "Hide Lua" : "Show Lua";
  });
  widthSel.addEventListener("change", () => runLua(editorEl.value));
  styleSel.addEventListener("change", () => runLua(editorEl.value));

  buildSidebar();
  appendLog("Loading real LibStub.lua + LibThatThat-1.0.lua...");
  loadSources()
    .then(() => {
      const hashId = location.hash.replace(/^#/, "");
      const initial = window.LTT_DEMOS.find((d) => d.id === hashId) || window.LTT_DEMOS[0];
      selectDemo(initial);
    })
    .catch((err) => appendLog("Failed to load Lua sources: " + err.message));
})();
