/* LibThatThat Live Playground — WoW Frame API -> DOM Engine (powered by Fengari Lua) */
(function (global) {
  "use strict";

  const FONT_STYLES = {
    GameFontNormalLarge: { size: 16, weight: 700, color: "#ffd25a" },
    GameFontHighlightLarge: { size: 15, weight: 700, color: "#f6efe0" },
    GameFontNormal: { size: 13, weight: 600, color: "#ffd25a" },
    GameFontHighlight: { size: 13, weight: 500, color: "#f2ead8" },
    GameFontNormalSmall: { size: 11.5, weight: 600, color: "#e8c468" },
    GameFontHighlightSmall: { size: 11.5, weight: 400, color: "#d8d0c0" },
    GameFontDisableSmall: { size: 11.5, weight: 400, color: "#8a8a92" },
    ChatFontNormal: { size: 12.5, weight: 400, color: "#f0e8d8" },
  };

  const ICON_SVGS = {
    coinGold: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><circle cx="8" cy="8" r="6.5" fill="#f3c64f" stroke="#8a6314" stroke-width="1.3"/><circle cx="6.2" cy="6.2" r="2" fill="#fff2b2" opacity=".7"/></svg>'),
    coinSilver: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><circle cx="8" cy="8" r="6.5" fill="#cfd8e3" stroke="#647080" stroke-width="1.3"/><circle cx="6.2" cy="6.2" r="2" fill="#ffffff" opacity=".7"/></svg>'),
    coinCopper: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><circle cx="8" cy="8" r="6.5" fill="#d9854a" stroke="#783e18" stroke-width="1.3"/><circle cx="6.2" cy="6.2" r="2" fill="#ffd2ad" opacity=".65"/></svg>'),
    sortArrow: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 12 12"><path fill="#e7d6b1" d="M2 4l4 5 4-5z"/></svg>'),
    bar: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#1a2c38"/><path d="M6 21l8-10 12 4-8 10z" fill="#63c7ff" stroke="#c8f0ff" stroke-width="1.5"/></svg>'),
    cloth: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#2c2438"/><rect x="7" y="8" width="18" height="16" rx="3" fill="#d9c6a3" stroke="#8a7450" stroke-width="1.5"/><path d="M11 8v16M21 8v16" stroke="#8a7450" stroke-width="1.2"/></svg>'),
    arrow: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#242e1f"/><path d="M8 24L24 8M16 8h8v8" fill="none" stroke="#9be06c" stroke-width="2.5" stroke-linecap="round"/></svg>'),
    potion: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#321822"/><path d="M13 6h6v4l5 9a5 5 0 0 1-4.3 7.5h-7.4A5 5 0 0 1 8 19l5-9z" fill="#e05668" stroke="#ffb8c0" stroke-width="1.4"/></svg>'),
    gear: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#1e2730"/><circle cx="16" cy="16" r="7" fill="none" stroke="#f0c869" stroke-width="3"/><circle cx="16" cy="16" r="2.5" fill="#f0c869"/></svg>'),
    generic: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="4" fill="#1d2b30"/><path d="M16 6l9 10-9 10-9-10z" fill="#5ed7bb" stroke="#c8fff2" stroke-width="1.2"/></svg>'),
  };

  const MEASURE_CTX = (() => {
    const c = document.createElement("canvas");
    return c.getContext("2d");
  })();

  function measureWowText(text, fontSize, fontWeight) {
    if (!text) return 0;
    let iconW = 0;
    const plain = String(text)
      .replace(/\|T[^:|]+(?::(\d+)(?::(\d+))?)?[^|]*\|t/g, (_, h, w) => {
        iconW += Math.max(10, Math.min(24, Number(w) || Number(h) || 12)) + 4;
        return "";
      })
      .replace(/\|c[0-9a-fA-F]{8}/g, "")
      .replace(/\|r/g, "");
    MEASURE_CTX.font = `${fontWeight || 400} ${fontSize || 13}px system-ui, -apple-system, sans-serif`;
    let maxW = 0;
    for (const line of plain.split("\n")) {
      maxW = Math.max(maxW, MEASURE_CTX.measureText(line).width);
    }
    return Math.ceil(maxW + iconW + 2);
  }

  function resolveIcon(tex) {
    if (tex == null || tex === "") return null;
    const s = String(tex);
    if (s.includes("UI-SortArrow")) return ICON_SVGS.sortArrow;
    if (s.includes("UI-GroupLoot-Coin-Up") || s.includes("UI-GoldIcon")) return ICON_SVGS.coinGold;
    if (s.includes("UI-SilverIcon")) return ICON_SVGS.coinSilver;
    if (s.includes("UI-CopperIcon")) return ICON_SVGS.coinCopper;
    if (s.includes("Trade_Engineering") || s === "136243") return ICON_SVGS.gear;
    if (s === "134459" || s === "132096") return ICON_SVGS.bar;
    if (s === "132889" || s === "132890") return ICON_SVGS.cloth;
    if (s === "132382") return ICON_SVGS.arrow;
    if (s === "134830") return ICON_SVGS.potion;
    if (s.startsWith("data:")) return s;
    return ICON_SVGS.generic;
  }

  function rgba(r, g, b, a) {
    const cr = Math.round(Math.max(0, Math.min(1, Number(r) || 0)) * 255);
    const cg = Math.round(Math.max(0, Math.min(1, Number(g) || 0)) * 255);
    const cb = Math.round(Math.max(0, Math.min(1, Number(b) || 0)) * 255);
    const ca = a === undefined || a === null ? 1 : Math.max(0, Math.min(1, Number(a)));
    return `rgba(${cr},${cg},${cb},${ca})`;
  }

  function pointFrac(point) {
    const p = (point || "CENTER").toUpperCase();
    const x = p.includes("LEFT") ? 0 : p.includes("RIGHT") ? 1 : 0.5;
    const y = p.includes("TOP") ? 0 : p.includes("BOTTOM") ? 1 : 0.5;
    return [x, y];
  }

  const STRATA_Z = {
    BACKGROUND: 10,
    LOW: 20,
    MEDIUM: 30,
    HIGH: 40,
    DIALOG: 60,
    FULLSCREEN: 80,
    FULLSCREEN_DIALOG: 90,
    TOOLTIP: 120,
  };

  class WowRuntime {
    constructor(stageEl, onLog) {
      this.stageEl = stageEl;
      this.onLog = onLog || (() => {});
      this.allNodes = [];
      this.timers = [];
      this.shiftDown = false;
      this.inCombat = false;
      this.focusedEdit = null;
      this.layoutScheduled = false;
      this.startTime = performance.now();
      this._onKeyDown = (e) => this._handleGlobalKey(e, true);
      this._onKeyUp = (e) => this._handleGlobalKey(e, false);
      window.addEventListener("keydown", this._onKeyDown);
      window.addEventListener("keyup", this._onKeyUp);
      this._initRoot();
    }

    destroy() {
      for (const id of this.timers) clearTimeout(id);
      this.timers = [];
      window.removeEventListener("keydown", this._onKeyDown);
      window.removeEventListener("keyup", this._onKeyUp);
      this.stageEl.innerHTML = "";
      this.allNodes = [];
    }

    _initRoot() {
      this.stageEl.innerHTML = "";
      this.uiParent = this._createNode("Frame", "UIParent", null);
      this.uiParent._isRoot = true;
      this.uiParent.el.className = "wow-uiparent";
      this.stageEl.appendChild(this.uiParent.el);
      this.syncStageSize();

      // Floating GameTooltip
      this.tooltipEl = document.createElement("div");
      this.tooltipEl.className = "wow-tooltip";
      this.tooltipEl.style.display = "none";
      this.stageEl.appendChild(this.tooltipEl);
      this.tooltipOwner = null;
      this.tooltipLines = [];
      this.tooltipScripts = {};
      this.gameTooltip = this._makeTooltipApi();
    }

    syncStageSize() {
      const rect = this.stageEl.getBoundingClientRect();
      this.uiParent._w = Math.max(320, Math.round(rect.width || 900));
      this.uiParent._h = Math.max(420, Math.round(rect.height || 580));
      this.uiParent._rect = { left: 0, top: 0, width: this.uiParent._w, height: this.uiParent._h };
      this.scheduleLayout();
    }

    _makeTooltipApi() {
      const rt = this;
      const api = {
        SetOwner(owner, anchor) {
          rt.tooltipOwner = owner;
          rt.tooltipLines = [];
          rt._tooltipAnchor = anchor || "ANCHOR_RIGHT";
        },
        ClearLines() {
          rt.tooltipLines = [];
        },
        SetText(text, r, g, b) {
          rt.tooltipLines = [{ left: String(text ?? ""), r: r ?? 1, g: g ?? 0.85, b: b ?? 0.35, title: true }];
        },
        AddLine(text, r, g, b, wrap) {
          rt.tooltipLines.push({ left: String(text ?? ""), r: r ?? 0.92, g: g ?? 0.89, b: b ?? 0.82, wrap: !!wrap });
        },
        AddDoubleLine(left, right, lr, lg, lb, rr, rg, rb) {
          rt.tooltipLines.push({
            left: String(left ?? ""),
            right: String(right ?? ""),
            r: lr ?? 0.92, g: lg ?? 0.89, b: lb ?? 0.82,
            rr: rr ?? 1, rg: rg ?? 0.85, rb: rb ?? 0.45,
          });
        },
        Show() {
          if (!rt.tooltipLines.length) {
            rt.tooltipEl.style.display = "none";
            return;
          }
          rt.tooltipEl.innerHTML = "";
          for (const line of rt.tooltipLines) {
            const row = document.createElement("div");
            row.className = line.title ? "wow-tip-title" : "wow-tip-row";
            const l = document.createElement("span");
            l.textContent = line.left;
            l.style.color = rgba(line.r, line.g, line.b, 1);
            row.appendChild(l);
            if (line.right !== undefined) {
              const r = document.createElement("span");
              r.className = "wow-tip-right";
              r.textContent = line.right;
              r.style.color = rgba(line.rr, line.rg, line.rb, 1);
              row.appendChild(r);
            }
            rt.tooltipEl.appendChild(row);
          }
          rt.tooltipEl.style.display = "block";
          if (rt.tooltipOwner && rt.tooltipOwner.el) {
            const sr = rt.stageEl.getBoundingClientRect();
            const or = rt.tooltipOwner.el.getBoundingClientRect();
            let x = or.right - sr.left + 8;
            let y = or.top - sr.top;
            const tw = rt.tooltipEl.offsetWidth || 220;
            const th = rt.tooltipEl.offsetHeight || 60;
            if (x + tw > sr.width - 8) x = Math.max(8, or.left - sr.left - tw - 8);
            if (y + th > sr.height - 8) y = Math.max(8, sr.height - th - 8);
            rt.tooltipEl.style.left = Math.round(x) + "px";
            rt.tooltipEl.style.top = Math.round(y) + "px";
          }
        },
        Hide() {
          rt.tooltipEl.style.display = "none";
          rt.tooltipOwner = null;
        },
        IsOwned(owner) {
          return rt.tooltipOwner === owner;
        },
        IsShown() {
          return rt.tooltipEl.style.display !== "none";
        },
        HookScript(ev, fn) {
          rt.tooltipScripts[ev] = rt.tooltipScripts[ev] || [];
          rt.tooltipScripts[ev].push(fn);
        },
        GetScript(ev) {
          return (rt.tooltipScripts[ev] || [])[0] || null;
        },
        IsForbidden() { return false; },
      };
      return api;
    }

    _handleGlobalKey(e, down) {
      if (e.key === "Shift") this.shiftDown = down;
      if (!down) return;
      const activeTag = document.activeElement && document.activeElement.tagName;
      if (activeTag === "TEXTAREA" && document.activeElement.id === "lua-editor") return;

      const keyMap = {
        Escape: "ESCAPE",
        Enter: "ENTER",
        Tab: "TAB",
        " ": "SPACE",
        ArrowUp: "UP",
        ArrowDown: "DOWN",
        ArrowLeft: "LEFT",
        ArrowRight: "RIGHT",
      };
      const wowKey = keyMap[e.key] || (e.key.length === 1 ? e.key.toUpperCase() : null);
      if (!wowKey) return;

      // Dispatch to top-most visible frame with keyboard enabled
      const candidates = this.allNodes
        .filter((n) => n._kind === "frame" && n._keyboardEnabled && n._isEffectivelyVisible() && n._scripts.OnKeyDown)
        .sort((a, b) => (b._zIndex || 0) - (a._zIndex || 0));

      for (const node of candidates) {
        this._fire(node, "OnKeyDown", wowKey);
        if (!node._propagateKey) {
          e.preventDefault();
          break;
        }
      }
    }

    scheduleLayout() {
      if (this.layoutScheduled) return;
      this.layoutScheduled = true;
      requestAnimationFrame(() => {
        this.layoutScheduled = false;
        this.layoutAll();
      });
    }

    layoutAll() {
      // Multi-pass top-down layout so nested anchors settle cleanly
      for (let pass = 0; pass < 3; pass++) {
        this._layoutTree(this.uiParent);
      }
    }

    _layoutTree(node) {
      if (!node._isRoot) {
        this._computeNodeRect(node);
      }
      for (const child of node._children) {
        this._layoutTree(child);
      }
    }

    _computeNodeRect(node) {
      const parent = node._parent || this.uiParent;
      const pr = parent._rect || { left: 0, top: 0, width: parent._w || 0, height: parent._h || 0 };

      if (node._kind === "line") {
        this._layoutLine(node, pr);
        return;
      }

      let left = null, right = null, top = null, bottom = null;
      let centerX = null, centerY = null;

      for (const pt of node._points) {
        const rel = pt.rel || parent;
        const rr = rel === parent
          ? { left: 0, top: 0, width: pr.width, height: pr.height }
          : this._relativeRect(rel, parent);

        const [rx, ry] = pointFrac(pt.relPoint || pt.point);
        const targetX = rr.left + rr.width * rx + (pt.x || 0);
        // WoW Y is positive UP, CSS Y is positive DOWN
        const targetY = rr.top + rr.height * ry - (pt.y || 0);

        const p = (pt.point || "TOPLEFT").toUpperCase();
        if (p.includes("LEFT")) left = targetX;
        else if (p.includes("RIGHT")) right = targetX;
        else centerX = targetX;

        if (p.includes("TOP")) top = targetY;
        else if (p.includes("BOTTOM")) bottom = targetY;
        else centerY = targetY;
      }

      let width = node._w;
      let height = node._h;

      if (left !== null && right !== null) {
        width = Math.max(0, right - left);
      }
      if (top !== null && bottom !== null) {
        height = Math.max(0, bottom - top);
      }

      // Auto-measure fontstrings when width/height is implicit
      if (node._kind === "fontstring") {
        if (width != null && width > 0) {
          node.el.style.width = Math.round(width) + "px";
        } else {
          node.el.style.width = "auto";
        }
        if (width == null || width === 0) {
          width = Math.ceil(node.el.scrollWidth || 0);
        }
        if (height == null || height === 0) {
          height = Math.ceil(node.el.scrollHeight || (node._fontSize * 1.35));
        }
      }

      width = width || 0;
      height = height || 0;

      if (left === null) {
        if (right !== null) left = right - width;
        else if (centerX !== null) left = centerX - width / 2;
        else left = 0;
      }
      if (top === null) {
        if (bottom !== null) top = bottom - height;
        else if (centerY !== null) top = centerY - height / 2;
        else top = 0;
      }

      const prevW = node._rect.width;
      const prevH = node._rect.height;
      node._rect = { left, top, width, height };

      const st = node.el.style;
      st.left = Math.round(left) + "px";
      st.top = Math.round(top) + "px";
      if (node._kind !== "fontstring" || node._w || (left !== null && right !== null)) {
        st.width = Math.max(0, Math.round(width)) + "px";
      }
      if (node._kind !== "fontstring" || node._h || (top !== null && bottom !== null)) {
        st.height = Math.max(0, Math.round(height)) + "px";
      }

      if (node._kind === "frame" && (Math.round(prevW) !== Math.round(width) || Math.round(prevH) !== Math.round(height))) {
        if (node._scripts.OnSizeChanged) {
          this._fire(node, "OnSizeChanged", width, height);
        }
      }
    }

    _layoutLine(node, pr) {
      if (!node._start || !node._end) return;
      const resolvePt = (spec) => {
        const rel = spec.rel || node._parent || this.uiParent;
        const rr = rel === node._parent
          ? { left: 0, top: 0, width: pr.width, height: pr.height }
          : this._relativeRect(rel, node._parent);
        const [rx, ry] = pointFrac(spec.point || "BOTTOMLEFT");
        return [rr.left + rr.width * rx + (spec.x || 0), rr.top + rr.height * ry - (spec.y || 0)];
      };
      const [x1, y1] = resolvePt(node._start);
      const [x2, y2] = resolvePt(node._end);
      const dx = x2 - x1;
      const dy = y2 - y1;
      const len = Math.hypot(dx, dy);
      const angle = Math.atan2(dy, dx) * (180 / Math.PI);
      const thick = Math.max(1, node._thickness || 1.5);
      const st = node.el.style;
      st.left = x1 + "px";
      st.top = (y1 - thick / 2) + "px";
      st.width = len + "px";
      st.height = thick + "px";
      st.transformOrigin = "0 50%";
      st.transform = `rotate(${angle}deg)`;
    }

    _absPos(node) {
      let x = 0, y = 0;
      let cur = node;
      while (cur && !cur._isRoot) {
        x += (cur._rect && cur._rect.left) || 0;
        y += (cur._rect && cur._rect.top) || 0;
        cur = cur._parent;
      }
      return { left: x, top: y, width: (node._rect && node._rect.width) || node._w || 0, height: (node._rect && node._rect.height) || node._h || 0 };
    }

    _relativeRect(rel, parent) {
      const a = this._absPos(rel);
      const b = this._absPos(parent);
      return { left: a.left - b.left, top: a.top - b.top, width: a.width, height: a.height };
    }

    _fire(node, eventName, ...args) {
      const fn = node._scripts[eventName];
      if (typeof fn === "function") {
        try { fn(node._api, ...args); } catch (e) { this.onLog("Lua error in " + eventName + ": " + e); }
      }
      const hooks = node._hooks[eventName];
      if (hooks) {
        for (const h of hooks) {
          try { h(node._api, ...args); } catch (e) { this.onLog("Lua hook error in " + eventName + ": " + e); }
        }
      }
    }

    _createNode(frameType, name, parentNode, template) {
      const rt = this;
      const ft = (frameType || "Frame");
      const parent = parentNode || this.uiParent;
      let el;

      if (ft === "EditBox") {
        el = document.createElement("input");
        el.type = "text";
        el.className = "wow-frame wow-editbox";
      } else if (ft === "Slider") {
        el = document.createElement("div");
        el.className = "wow-frame wow-slider";
      } else if (ft === "ScrollFrame") {
        el = document.createElement("div");
        el.className = "wow-frame wow-scrollframe";
      } else if (ft === "CheckButton") {
        el = document.createElement("div");
        el.className = "wow-frame wow-checkbutton";
      } else if (ft === "Button") {
        el = document.createElement("div");
        el.className = "wow-frame wow-button";
      } else {
        el = document.createElement("div");
        el.className = "wow-frame";
      }

      const node = {
        _kind: "frame",
        _frameType: ft,
        _name: name || null,
        _parent: parentNode === null ? null : parent,
        _children: [],
        _points: [],
        _w: 0,
        _h: 0,
        _rect: { left: 0, top: 0, width: 0, height: 0 },
        _shown: true,
        _alpha: 1,
        _enabled: true,
        _checked: false,
        _scripts: {},
        _hooks: {},
        _strata: "MEDIUM",
        _level: parent ? (parent._level || 1) + 1 : 1,
        _zIndex: 30,
        _keyboardEnabled: false,
        _propagateKey: true,
        _mouseEnabled: ft === "Button" || ft === "CheckButton" || ft === "EditBox" || ft === "Slider",
        _scrollY: 0,
        _scrollChild: null,
        _minVal: 0,
        _maxVal: 100,
        _valStep: 1,
        _val: 0,
        _orientation: "HORIZONTAL",
        _isMultiLine: false,
        _isRoot: false,
        el,
        _isEffectivelyVisible() {
          let c = this;
          while (c) {
            if (!c._shown) return false;
            c = c._parent;
          }
          return true;
        },
      };

      const updateZ = () => {
        node._zIndex = (STRATA_Z[node._strata] || 30) * 100 + (node._level || 0);
        node.el.style.zIndex = String(node._zIndex);
      };
      updateZ();

      if (parentNode !== null) {
        parent._children.push(node);
        parent.el.appendChild(el);
      }
      this.allNodes.push(node);

      // Wire DOM interactions
      if (ft === "Button" || ft === "CheckButton") {
        el.addEventListener("mouseenter", () => {
          if (node._highlightEl) node._highlightEl.style.opacity = "1";
          rt._fire(node, "OnEnter");
        });
        el.addEventListener("mouseleave", () => {
          if (node._highlightEl) node._highlightEl.style.opacity = "0";
          rt._fire(node, "OnLeave");
        });
        el.addEventListener("mousedown", (e) => {
          if (!node._enabled) return;
          const btn = e.button === 2 ? "RightButton" : "LeftButton";
          rt._fire(node, "OnMouseDown", btn);
        });
        el.addEventListener("mouseup", (e) => {
          if (!node._enabled) return;
          const btn = e.button === 2 ? "RightButton" : "LeftButton";
          rt._fire(node, "OnMouseUp", btn);
        });
        el.addEventListener("click", (e) => {
          e.stopPropagation();
          if (!node._enabled) return;
          if (ft === "CheckButton") {
            node._checked = !node._checked;
            node.el.classList.toggle("checked", node._checked);
          }
          rt._fire(node, "OnClick", "LeftButton");
          rt.scheduleLayout();
        });
        el.addEventListener("contextmenu", (e) => {
          e.preventDefault();
          e.stopPropagation();
          if (!node._enabled) return;
          rt._fire(node, "OnClick", "RightButton");
          rt.scheduleLayout();
        });
      } else {
        el.addEventListener("mouseenter", () => {
          if (node._mouseEnabled) rt._fire(node, "OnEnter");
        });
        el.addEventListener("mouseleave", () => {
          if (node._mouseEnabled) rt._fire(node, "OnLeave");
        });
        el.addEventListener("mousedown", (e) => {
          if (!node._mouseEnabled) return;
          if (node._movable && node._scripts.OnDragStart) {
            rt._startDrag(node, e);
          }
          rt._fire(node, "OnMouseDown", e.button === 2 ? "RightButton" : "LeftButton");
        });
        el.addEventListener("mouseup", (e) => {
          if (!node._mouseEnabled) return;
          rt._fire(node, "OnMouseUp", e.button === 2 ? "RightButton" : "LeftButton");
        });
      }

      el.addEventListener("wheel", (e) => {
        if (!node._wheelEnabled && ft !== "ScrollFrame") return;
        const delta = e.deltaY < 0 ? 1 : -1;
        if (node._scripts.OnMouseWheel) {
          e.preventDefault();
          e.stopPropagation();
          rt._fire(node, "OnMouseWheel", delta);
          rt.scheduleLayout();
        } else if (ft === "ScrollFrame") {
          e.preventDefault();
          e.stopPropagation();
          const maxScroll = Math.max(0, ((node._scrollChild && node._scrollChild._h) || 0) - (node._rect.height || 0));
          node._scrollY = Math.max(0, Math.min(maxScroll, node._scrollY - delta * 28));
          if (node._scrollChild) node._scrollChild.el.style.transform = `translateY(${-Math.round(node._scrollY)}px)`;
        }
      }, { passive: false });

      if (ft === "EditBox") {
        const bindEditEvents = (inputEl) => {
          inputEl.addEventListener("input", () => {
            rt._fire(node, "OnTextChanged", true);
          });
          inputEl.addEventListener("focus", () => {
            rt.focusedEdit = node;
            rt._fire(node, "OnEditFocusGained");
          });
          inputEl.addEventListener("blur", () => {
            if (rt.focusedEdit === node) rt.focusedEdit = null;
            rt._fire(node, "OnEditFocusLost");
          });
          inputEl.addEventListener("keydown", (e) => {
            if (e.key === "Enter" && !node._isMultiLine) {
              e.preventDefault();
              rt._fire(node, "OnEnterPressed");
            } else if (e.key === "Escape") {
              e.preventDefault();
              rt._fire(node, "OnEscapePressed");
            } else if (e.key === "Tab") {
              e.preventDefault();
              rt._fire(node, "OnTabPressed");
            }
          });
        };
        bindEditEvents(el);
        node._bindEditEvents = bindEditEvents;
      }

      if (ft === "Slider") {
        const input = document.createElement("input");
        input.type = "range";
        input.className = "wow-slider-input";
        input.min = "0";
        input.max = "100";
        input.step = "1";
        input.value = "0";
        input.addEventListener("input", () => {
          node._val = Number(input.value);
          rt._fire(node, "OnValueChanged", node._val, true);
        });
        el.appendChild(input);
        node._sliderInput = input;

        const vtrack = document.createElement("div");
        vtrack.className = "wow-vscroll-track";
        const vthumb = document.createElement("div");
        vthumb.className = "wow-vscroll-thumb";
        vtrack.appendChild(vthumb);
        el.appendChild(vtrack);
        node._vtrack = vtrack;
        node._vthumb = vthumb;
      }

      if (ft === "CheckButton") {
        const box = document.createElement("span");
        box.className = "wow-checkbox-box";
        el.appendChild(box);
      }

      const api = {
        _node: node,
        GetObjectType() { return ft; },
        GetName() { return node._name; },
        GetParent() { return node._parent ? node._parent._api : undefined; },
        SetParent(p) {
          const pn = (p && p._node) || rt.uiParent;
          if (node._parent) {
            const idx = node._parent._children.indexOf(node);
            if (idx >= 0) node._parent._children.splice(idx, 1);
          }
          node._parent = pn;
          pn._children.push(node);
          pn.el.appendChild(node.el);
          rt.scheduleLayout();
        },
        SetPoint(point, rel, relPoint, x, y) {
          let rNode = null, rp = point, ox = 0, oy = 0;
          if (typeof rel === "number") {
            ox = rel; oy = relPoint || 0; rp = point;
          } else if (rel && rel._node) {
            rNode = rel._node;
            if (typeof relPoint === "string") { rp = relPoint; ox = x || 0; oy = y || 0; }
            else { rp = point; ox = relPoint || 0; oy = x || 0; }
          } else if (typeof rel === "string") {
            rp = rel; ox = relPoint || 0; oy = x || 0;
          }
          node._points.push({ point: point || "TOPLEFT", rel: rNode, relPoint: rp || point || "TOPLEFT", x: Number(ox) || 0, y: Number(oy) || 0 });
          rt.scheduleLayout();
        },
        SetAllPoints(rel) {
          node._points = [];
          const rNode = (rel && rel._node) || null;
          node._points.push({ point: "TOPLEFT", rel: rNode, relPoint: "TOPLEFT", x: 0, y: 0 });
          node._points.push({ point: "BOTTOMRIGHT", rel: rNode, relPoint: "BOTTOMRIGHT", x: 0, y: 0 });
          rt.scheduleLayout();
        },
        ClearAllPoints() {
          node._points = [];
          rt.scheduleLayout();
        },
        GetNumPoints() { return node._points.length; },
        GetPoint(i) {
          const pt = node._points[(i || 1) - 1];
          if (!pt) return null;
          return [pt.point, pt.rel ? pt.rel._api : (node._parent ? node._parent._api : null), pt.relPoint, pt.x, pt.y];
        },
        SetSize(w, h) {
          node._w = Math.max(0, Number(w) || 0);
          node._h = Math.max(0, Number(h) || 0);
          rt.scheduleLayout();
        },
        SetWidth(w) { node._w = Math.max(0, Number(w) || 0); rt.scheduleLayout(); },
        SetHeight(h) { node._h = Math.max(0, Number(h) || 0); rt.scheduleLayout(); },
        GetWidth() { rt.layoutAll(); return node._rect.width || node._w || 0; },
        GetHeight() { rt.layoutAll(); return node._rect.height || node._h || 0; },
        GetLeft() { rt.layoutAll(); return rt._absPos(node).left; },
        GetRight() { rt.layoutAll(); const a = rt._absPos(node); return a.left + a.width; },
        GetTop() { rt.layoutAll(); return rt.uiParent._h - rt._absPos(node).top; },
        GetBottom() { rt.layoutAll(); const a = rt._absPos(node); return rt.uiParent._h - (a.top + a.height); },
        GetCenter() {
          rt.layoutAll();
          const a = rt._absPos(node);
          return [a.left + a.width / 2, rt.uiParent._h - (a.top + a.height / 2)];
        },
        GetEffectiveScale() { return 1; },
        SetScale(s) { node.el.style.transform = s && s !== 1 ? `scale(${s})` : ""; },
        GetScale() { return 1; },
        Show() {
          const was = node._shown;
          node._shown = true;
          node.el.style.display = "";
          if (!was) rt._fire(node, "OnShow");
          rt.scheduleLayout();
        },
        Hide() {
          const was = node._shown;
          node._shown = false;
          node.el.style.display = "none";
          if (was) rt._fire(node, "OnHide");
        },
        SetShown(v) { if (v) api.Show(); else api.Hide(); },
        IsShown() { return !!node._shown; },
        IsVisible() { return node._isEffectivelyVisible(); },
        SetAlpha(a) { node._alpha = Math.max(0, Math.min(1, Number(a) || 0)); node.el.style.opacity = String(node._alpha); },
        GetAlpha() { return node._alpha; },
        SetFrameStrata(s) { node._strata = String(s || "MEDIUM").toUpperCase(); updateZ(); },
        GetFrameStrata() { return node._strata; },
        SetFrameLevel(l) { node._level = Number(l) || 0; updateZ(); },
        GetFrameLevel() { return node._level; },
        Raise() { node._level = (node._level || 1) + 20; updateZ(); },
        SetClipsChildren(c) { node.el.style.overflow = c ? "hidden" : ""; },
        EnableMouse(v) { node._mouseEnabled = !!v; node.el.style.pointerEvents = v ? "auto" : "none"; },
        EnableMouseWheel(v) { node._wheelEnabled = !!v; if (v) node.el.style.pointerEvents = "auto"; },
        EnableKeyboard(v) { node._keyboardEnabled = !!v; },
        SetPropagateKeyboardInput(v) { node._propagateKey = !!v; },
        SetMovable(v) { node._movable = !!v; },
        SetToplevel() {},
        SetResizable() {},
        SetResizeBounds() {},
        StartSizing() {},
        SetFlattensRenderLayers() {},
        SetClampedToScreen() {},
        IsProtected() { return false; },
        IsKeyboardEnabled() { return !!node._keyboardEnabled; },
        IsMouseOver() { return !!node._hovered; },
        HasScript(ev) { return typeof node._scripts[ev] === "function"; },
        SetTextInsets() {},
        GetCursorPosition() { return ft === "EditBox" ? (node.el.selectionStart || 0) : 0; },
        SetFontString() {},
        GetHighlightTexture() { return node._hlTexApi || undefined; },
        GetPushedTexture() { return node._pushedTexApi || undefined; },
        GetThumbTexture() { return node._thumbTexApi || undefined; },
        RegisterForDrag() { node._mouseEnabled = true; node.el.style.pointerEvents = "auto"; },
        RegisterForClicks() {},
        StartMoving() { node._dragging = true; },
        StopMovingOrSizing() { node._dragging = false; },
        SetScript(ev, fn) { node._scripts[ev] = fn || null; },
        GetScript(ev) { return node._scripts[ev] || null; },
        HookScript(ev, fn) {
          node._hooks[ev] = node._hooks[ev] || [];
          node._hooks[ev].push(fn);
        },
        RegisterEvent() {},
        UnregisterEvent() {},
        UnregisterAllEvents() {},
        IsForbidden() { return false; },
        SetEnabled(v) {
          node._enabled = !!v;
          node.el.classList.toggle("disabled", !node._enabled);
          if (node._sliderInput) node._sliderInput.disabled = !node._enabled;
          if (ft === "EditBox") node.el.disabled = !node._enabled;
        },
        IsEnabled() { return !!node._enabled; },
        Enable() { api.SetEnabled(true); },
        Disable() { api.SetEnabled(false); },
        Click(btn) { if (node._enabled) rt._fire(node, "OnClick", btn || "LeftButton"); },
        SetText(t) {
          const s = t == null ? "" : String(t);
          if (ft === "EditBox") {
            node.el.value = s;
            rt._fire(node, "OnTextChanged", false);
          } else {
            if (!node._labelFs) {
              node._labelFs = rt._createFontString(node, null, "OVERLAY", "GameFontHighlight");
              node._labelFs._api.SetAllPoints();
              node._labelFs._api.SetJustifyH("CENTER");
            }
            node._labelFs._api.SetText(s);
          }
        },
        GetText() {
          if (ft === "EditBox") return node.el.value || "";
          return node._labelFs ? node._labelFs._text : "";
        },
        SetFontObject(f) {
          const st = FONT_STYLES[f] || FONT_STYLES.GameFontHighlight;
          node.el.style.fontSize = st.size + "px";
          node.el.style.fontWeight = String(st.weight);
          node.el.style.color = st.color;
        },
        SetTextColor(r, g, b, a) { node.el.style.color = rgba(r, g, b, a); },
        SetJustifyH(j) { node.el.style.textAlign = String(j || "LEFT").toLowerCase(); },
        SetJustifyV() {},
        SetAutoFocus() {},
        SetMultiLine(m) {
          if (ft !== "EditBox" || !!m === node._isMultiLine) return;
          node._isMultiLine = !!m;
          const next = document.createElement(m ? "textarea" : "input");
          if (!m) next.type = "text";
          next.className = "wow-frame wow-editbox" + (m ? " multiline" : "");
          next.value = node.el.value;
          next.style.cssText = node.el.style.cssText;
          node.el.replaceWith(next);
          node.el = next;
          node._bindEditEvents(next);
        },
        SetNumeric(n) { node._numeric = !!n; },
        SetMaxLetters(n) { if (ft === "EditBox" && n > 0) node.el.maxLength = n; },
        SetFocus() { if (ft === "EditBox") { node.el.focus(); rt.focusedEdit = node; } },
        ClearFocus() { if (ft === "EditBox") { node.el.blur(); if (rt.focusedEdit === node) rt.focusedEdit = null; } },
        HasFocus() { return rt.focusedEdit === node || document.activeElement === node.el; },
        HighlightText(s, e) {
          if (ft === "EditBox" && node.el.setSelectionRange) {
            const len = (node.el.value || "").length;
            node.el.setSelectionRange(s || 0, e === undefined ? len : e);
          }
        },
        SetCursorPosition(p) {
          if (ft === "EditBox" && node.el.setSelectionRange) node.el.setSelectionRange(p || 0, p || 0);
        },
        SetChecked(c) {
          node._checked = !!c;
          node.el.classList.toggle("checked", node._checked);
        },
        GetChecked() { return !!node._checked; },
        SetMinMaxValues(mn, mx) {
          node._minVal = Number(mn) || 0;
          node._maxVal = Number(mx) || 0;
          if (node._sliderInput) {
            node._sliderInput.min = String(node._minVal);
            node._sliderInput.max = String(node._maxVal);
          }
          rt._syncVScroll(node);
        },
        GetMinMaxValues() { return [node._minVal, node._maxVal]; },
        SetValueStep(step) {
          node._valStep = Number(step) || 1;
          if (node._sliderInput) node._sliderInput.step = String(node._valStep);
        },
        SetObeyStepOnDrag() {},
        SetOrientation(o) {
          node._orientation = String(o || "HORIZONTAL").toUpperCase();
          node.el.classList.toggle("vertical", node._orientation === "VERTICAL");
          rt._syncVScroll(node);
        },
        SetValue(v) {
          node._val = Number(v) || 0;
          if (node._sliderInput) node._sliderInput.value = String(node._val);
          rt._syncVScroll(node);
          rt._fire(node, "OnValueChanged", node._val, false);
        },
        GetValue() { return node._val; },
        SetThumbTexture() {
          node._thumbTexApi = rt._createTexture(node, null, "OVERLAY")._api;
          return node._thumbTexApi;
        },
        SetScrollChild(child) {
          const cn = child && child._node;
          if (!cn) return;
          node._scrollChild = cn;
          cn._api.SetParent(api);
          node.el.style.overflow = "hidden";
          cn.el.style.left = "0px";
          cn.el.style.top = "0px";
        },
        GetScrollChild() { return node._scrollChild ? node._scrollChild._api : undefined; },
        SetVerticalScroll(y) {
          const maxScroll = Math.max(0, ((node._scrollChild && node._scrollChild._h) || 0) - (node._rect.height || 0));
          node._scrollY = Math.max(0, Math.min(maxScroll, Number(y) || 0));
          if (node._scrollChild) node._scrollChild.el.style.transform = `translateY(${-Math.round(node._scrollY)}px)`;
        },
        GetVerticalScroll() { return node._scrollY || 0; },
        GetVerticalScrollRange() {
          return Math.max(0, ((node._scrollChild && node._scrollChild._h) || 0) - (node._rect.height || 0));
        },
        UpdateScrollChildRect() { rt.scheduleLayout(); },
        CreateTexture(tname, layer, subTemplate, subLevel) {
          return rt._createTexture(node, tname, layer, subLevel)._api;
        },
        CreateFontString(fname, layer, fontObj) {
          return rt._createFontString(node, fname, layer, fontObj)._api;
        },
        CreateLine(lname, layer, subTemplate, subLevel) {
          return rt._createLine(node, lname, layer, subLevel)._api;
        },
        SetHighlightTexture(tex) {
          if (!node._highlightEl) {
            const hl = document.createElement("div");
            hl.className = "wow-highlight";
            node.el.appendChild(hl);
            node._highlightEl = hl;
          }
          node._hlTexApi = rt._createTexture(node, null, "HIGHLIGHT")._api;
          return node._hlTexApi;
        },
        SetNormalTexture() { return rt._createTexture(node, null, "ARTWORK")._api; },
        SetPushedTexture() {
          node._pushedTexApi = rt._createTexture(node, null, "ARTWORK")._api;
          return node._pushedTexApi;
        },
        SetBackdrop() {},
        SetBackdropColor() {},
        SetBackdropBorderColor() {},
      };

      // Support UIPanelScrollFrameTemplate's .ScrollBar child
      if (template && String(template).includes("UIPanelScrollFrameTemplate")) {
        const sb = rt._createNode("Slider", name ? name + "ScrollBar" : null, node);
        sb._api.SetOrientation("VERTICAL");
        sb._api.SetPoint("TOPRIGHT", api, "TOPRIGHT", -2, -16);
        sb._api.SetPoint("BOTTOMRIGHT", api, "BOTTOMRIGHT", -2, 16);
        sb._api.SetWidth(14);
        api.ScrollBar = sb._api;
      }

      node._api = api;
      return node;
    }

    _createTexture(parentNode, name, layer, subLevel) {
      const rt = this;
      const el = document.createElement("div");
      el.className = "wow-texture";
      const layerZ = { BACKGROUND: 1, BORDER: 2, ARTWORK: 3, OVERLAY: 4, HIGHLIGHT: 5 }[(layer || "ARTWORK").toUpperCase()] || 3;
      el.style.zIndex = String(layerZ * 10 + (Number(subLevel) || 0));
      const node = {
        _kind: "texture",
        _parent: parentNode,
        _children: [],
        _points: [],
        _w: 0,
        _h: 0,
        _rect: { left: 0, top: 0, width: 0, height: 0 },
        _shown: true,
        _alpha: 1,
        el,
        _isEffectivelyVisible() { return this._shown && parentNode._isEffectivelyVisible(); },
      };
      parentNode._children.push(node);
      parentNode.el.appendChild(el);
      this.allNodes.push(node);

      const api = {
        _node: node,
        SetPoint: (...a) => rt._setRegionPoint(node, ...a),
        SetAllPoints(rel) {
          node._points = [
            { point: "TOPLEFT", rel: (rel && rel._node) || null, relPoint: "TOPLEFT", x: 0, y: 0 },
            { point: "BOTTOMRIGHT", rel: (rel && rel._node) || null, relPoint: "BOTTOMRIGHT", x: 0, y: 0 },
          ];
          rt.scheduleLayout();
        },
        ClearAllPoints() { node._points = []; rt.scheduleLayout(); },
        SetSize(w, h) { node._w = Number(w) || 0; node._h = Number(h) || 0; rt.scheduleLayout(); },
        SetWidth(w) { node._w = Number(w) || 0; rt.scheduleLayout(); },
        SetHeight(h) { node._h = Number(h) || 0; rt.scheduleLayout(); },
        GetWidth() { rt.layoutAll(); return node._rect.width || node._w || 0; },
        GetHeight() { rt.layoutAll(); return node._rect.height || node._h || 0; },
        SetColorTexture(r, g, b, a) {
          el.style.backgroundImage = "";
          el.style.backgroundColor = rgba(r, g, b, a);
        },
        SetTexture(tex) {
          node._texValue = tex;
          const url = resolveIcon(tex);
          if (!url) {
            el.style.backgroundImage = "";
          } else {
            el.style.backgroundColor = "transparent";
            el.style.backgroundImage = `url("${url}")`;
            el.style.backgroundSize = "contain";
            el.style.backgroundRepeat = "no-repeat";
            el.style.backgroundPosition = "center";
          }
        },
        GetTexture() { return node._texValue || null; },
        GetDrawLayer() { return [layer || "ARTWORK", Number(subLevel) || 0]; },
        SetDrawLayer() {},
        SetGradient() {},
        SetVertexColor(r, g, b, a) {
          if (a !== undefined) el.style.opacity = String(Math.max(0, Math.min(1, Number(a))));
        },
        SetTexCoord() {},
        SetBlendMode(m) {
          if (m === "ADD") el.style.mixBlendMode = "screen";
          else if (m === "MOD") el.style.mixBlendMode = "multiply";
          else el.style.mixBlendMode = "normal";
        },
        Show() { node._shown = true; el.style.display = ""; rt.scheduleLayout(); },
        Hide() { node._shown = false; el.style.display = "none"; },
        SetShown(v) { if (v) api.Show(); else api.Hide(); },
        IsShown() { return !!node._shown; },
        IsVisible() { return node._isEffectivelyVisible(); },
        SetAlpha(a) { node._alpha = Math.max(0, Math.min(1, Number(a) || 0)); el.style.opacity = String(node._alpha); },
        GetAlpha() { return node._alpha; },
      };
      node._api = api;
      return node;
    }

    _createFontString(parentNode, name, layer, fontObj) {
      const rt = this;
      const el = document.createElement("div");
      el.className = "wow-fontstring";
      const st = FONT_STYLES[fontObj] || FONT_STYLES.GameFontHighlight;
      el.style.fontSize = st.size + "px";
      el.style.fontWeight = String(st.weight);
      el.style.color = st.color;
      el.style.zIndex = "40";

      const node = {
        _kind: "fontstring",
        _parent: parentNode,
        _children: [],
        _points: [],
        _w: 0,
        _h: 0,
        _rect: { left: 0, top: 0, width: 0, height: 0 },
        _shown: true,
        _alpha: 1,
        _text: "",
        _fontSize: st.size,
        el,
        _isEffectivelyVisible() { return this._shown && parentNode._isEffectivelyVisible(); },
      };
      parentNode._children.push(node);
      parentNode.el.appendChild(el);
      this.allNodes.push(node);

      const api = {
        _node: node,
        SetPoint: (...a) => rt._setRegionPoint(node, ...a),
        SetAllPoints(rel) {
          node._points = [
            { point: "TOPLEFT", rel: (rel && rel._node) || null, relPoint: "TOPLEFT", x: 0, y: 0 },
            { point: "BOTTOMRIGHT", rel: (rel && rel._node) || null, relPoint: "BOTTOMRIGHT", x: 0, y: 0 },
          ];
          rt.scheduleLayout();
        },
        ClearAllPoints() { node._points = []; rt.scheduleLayout(); },
        SetSize(w, h) { node._w = Number(w) || 0; node._h = Number(h) || 0; rt.scheduleLayout(); },
        SetWidth(w) { node._w = Number(w) || 0; el.style.width = node._w ? Math.round(node._w) + "px" : "auto"; rt.scheduleLayout(); },
        SetHeight(h) { node._h = Number(h) || 0; rt.scheduleLayout(); },
        GetWidth() { rt.layoutAll(); return node._rect.width || el.scrollWidth || 0; },
        GetHeight() { rt.layoutAll(); return node._rect.height || el.scrollHeight || 0; },
        SetText(t) {
          node._text = t == null ? "" : String(t);
          if (node._text.includes("|T") || node._text.includes("|c")) {
            const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
            let html = esc(node._text);
            html = html.replace(/\|T([^:|]+)(?::(\d+)(?::(\d+))?)?[^|]*\|t/g, (_, path, h, w) => {
              const url = resolveIcon(path);
              const size = Math.max(10, Math.min(24, Number(w) || Number(h) || 12));
              return url ? `<img src="${url}" style="width:${size}px;height:${size}px;vertical-align:middle;margin-right:3px;display:inline-block" alt="">` : "";
            });
            html = html.replace(/\|c[0-9a-fA-F]{2}([0-9a-fA-F]{6})([\s\S]*?)\|r/g, '<span style="color:#$1">$2</span>');
            el.innerHTML = html;
          } else {
            el.textContent = node._text;
          }
          rt.scheduleLayout();
        },
        GetText() { return node._text; },
        GetStringWidth() {
          return measureWowText(node._text, node._fontSize, node._fontWeight);
        },
        GetStringHeight() {
          const lineH = Math.ceil((node._fontSize || 13) * 1.32);
          if (!node._text) return lineH;
          const availW = node._w || (node._rect && node._rect.width) || 0;
          if (node._wordWrap === false || availW <= 0) {
            const lines = String(node._text).split("\n").length;
            return Math.max(lineH, lines * lineH);
          }
          const singleW = measureWowText(node._text, node._fontSize, node._fontWeight);
          const estLines = Math.max(1, Math.ceil(singleW / Math.max(40, availW)));
          const domH = el.scrollHeight || 0;
          return Math.max(lineH, domH, estLines * lineH);
        },
        SetFontObject(f) {
          const fs = FONT_STYLES[f] || FONT_STYLES.GameFontHighlight;
          node._fontSize = fs.size;
          node._fontWeight = fs.weight;
          el.style.fontSize = fs.size + "px";
          el.style.fontWeight = String(fs.weight);
          el.style.color = fs.color;
          rt.scheduleLayout();
        },
        SetTextColor(r, g, b, a) {
          node._color = [Number(r) || 1, Number(g) || 1, Number(b) || 1, a === undefined ? 1 : Number(a)];
          el.style.color = rgba(r, g, b, a);
        },
        GetTextColor() { return node._color || [1, 1, 1, 1]; },
        IsTruncated() { return false; },
        SetNonSpaceWrap() {},
        SetJustifyH(j) {
          const v = String(j || "LEFT").toLowerCase();
          el.style.textAlign = v;
          el.style.justifyContent = v === "center" ? "center" : v === "right" ? "flex-end" : "flex-start";
        },
        SetJustifyV(j) {
          const v = String(j || "MIDDLE").toLowerCase();
          el.style.alignItems = v === "top" ? "flex-start" : v === "bottom" ? "flex-end" : "center";
        },
        SetWordWrap(w) {
          node._wordWrap = w !== false;
          el.style.whiteSpace = node._wordWrap ? "pre-wrap" : "nowrap";
          el.style.overflow = node._wordWrap ? "visible" : "hidden";
          el.style.textOverflow = node._wordWrap ? "clip" : "ellipsis";
        },
        SetMaxLines(n) {
          if (n && n > 0) {
            el.style.display = "-webkit-box";
            el.style.webkitLineClamp = String(n);
            el.style.webkitBoxOrient = "vertical";
            el.style.overflow = "hidden";
          } else {
            el.style.display = "";
            el.style.webkitLineClamp = "";
          }
        },
        Show() { node._shown = true; el.style.display = ""; rt.scheduleLayout(); },
        Hide() { node._shown = false; el.style.display = "none"; },
        SetShown(v) { if (v) api.Show(); else api.Hide(); },
        IsShown() { return !!node._shown; },
        IsVisible() { return node._isEffectivelyVisible(); },
        SetAlpha(a) { node._alpha = Math.max(0, Math.min(1, Number(a) || 0)); el.style.opacity = String(node._alpha); },
        GetAlpha() { return node._alpha; },
      };
      node._api = api;
      return node;
    }

    _createLine(parentNode, name, layer, subLevel) {
      const rt = this;
      const el = document.createElement("div");
      el.className = "wow-line";
      el.style.zIndex = String(35 + (Number(subLevel) || 0));
      const node = {
        _kind: "line",
        _parent: parentNode,
        _children: [],
        _points: [],
        _rect: { left: 0, top: 0, width: 0, height: 0 },
        _shown: true,
        _alpha: 1,
        _thickness: 1.5,
        _start: null,
        _end: null,
        el,
      };
      parentNode._children.push(node);
      parentNode.el.appendChild(el);
      this.allNodes.push(node);

      const api = {
        _node: node,
        SetThickness(t) { node._thickness = Number(t) || 1.5; rt.scheduleLayout(); },
        SetColorTexture(r, g, b, a) { el.style.backgroundColor = rgba(r, g, b, a); },
        SetStartPoint(point, rel, x, y) {
          if (typeof rel === "number") node._start = { point, rel: null, x: rel, y: x || 0 };
          else node._start = { point, rel: rel && rel._node, x: x || 0, y: y || 0 };
          rt.scheduleLayout();
        },
        SetEndPoint(point, rel, x, y) {
          if (typeof rel === "number") node._end = { point, rel: null, x: rel, y: x || 0 };
          else node._end = { point, rel: rel && rel._node, x: x || 0, y: y || 0 };
          rt.scheduleLayout();
        },
        Show() { node._shown = true; el.style.display = ""; rt.scheduleLayout(); },
        Hide() { node._shown = false; el.style.display = "none"; },
        SetShown(v) { if (v) api.Show(); else api.Hide(); },
        SetAlpha(a) { node._alpha = Number(a) || 0; el.style.opacity = String(node._alpha); },
      };
      node._api = api;
      return node;
    }

    _setRegionPoint(node, point, rel, relPoint, x, y) {
      let rNode = null, rp = point, ox = 0, oy = 0;
      if (typeof rel === "number") {
        ox = rel; oy = relPoint || 0; rp = point;
      } else if (rel && rel._node) {
        rNode = rel._node;
        if (typeof relPoint === "string") { rp = relPoint; ox = x || 0; oy = y || 0; }
        else { rp = point; ox = relPoint || 0; oy = x || 0; }
      } else if (typeof rel === "string") {
        rp = rel; ox = relPoint || 0; oy = x || 0;
      }
      node._points.push({ point: point || "TOPLEFT", rel: rNode, relPoint: rp || point || "TOPLEFT", x: Number(ox) || 0, y: Number(oy) || 0 });
      this.scheduleLayout();
    }

    _syncVScroll(node) {
      if (!node._vtrack || !node._vthumb) return;
      if (node._orientation !== "VERTICAL") return;
      const range = Math.max(0, (node._maxVal || 0) - (node._minVal || 0));
      if (range <= 0) {
        node._vtrack.style.display = "none";
        return;
      }
      node._vtrack.style.display = "block";
      const frac = Math.max(0, Math.min(1, ((node._val || 0) - (node._minVal || 0)) / range));
      node._vthumb.style.top = Math.round(frac * 72) + "%";
    }

    _startDrag(node, downEvent) {
      const startX = downEvent.clientX;
      const startY = downEvent.clientY;
      const baseLeft = node._rect.left || 0;
      const baseTop = node._rect.top || 0;
      this._fire(node, "OnDragStart");
      const onMove = (e) => {
        if (!node._dragging) return;
        const nx = baseLeft + (e.clientX - startX);
        const ny = baseTop + (e.clientY - startY);
        node._points = [{ point: "TOPLEFT", rel: null, relPoint: "TOPLEFT", x: nx, y: -ny }];
        this.layoutAll();
      };
      const onUp = () => {
        window.removeEventListener("mousemove", onMove);
        window.removeEventListener("mouseup", onUp);
        if (node._dragging) {
          node._dragging = false;
          this._fire(node, "OnDragStop");
        }
      };
      window.addEventListener("mousemove", onMove);
      window.addEventListener("mouseup", onUp);
    }

    buildLuaHost() {
      const rt = this;
      return {
        CreateFrame(ft, name, parent, template) {
          const pNode = (parent && parent._node) || rt.uiParent;
          const node = rt._createNode(ft, name, pNode, template);
          return node._api;
        },
        UIParent: rt.uiParent._api,
        GameTooltip: rt.gameTooltip,
        GetTime() { return (performance.now() - rt.startTime) / 1000; },
        InCombatLockdown() { return rt.inCombat; },
        IsShiftKeyDown() { return rt.shiftDown; },
        GetLocale() { return "enUS"; },
        PlaySound(id, ch) { rt.onLog(`PlaySound(${id}, "${ch || "Master"}")`); return true; },
        After(sec, fn) {
          const tid = setTimeout(() => {
            try { fn(); rt.scheduleLayout(); } catch (e) { rt.onLog("Timer error: " + e); }
          }, Math.max(0, (Number(sec) || 0) * 1000));
          rt.timers.push(tid);
        },
        Log(msg) { rt.onLog(String(msg)); },
        LayoutNow() { rt.layoutAll(); },
        IsFn(v) { return typeof v === "function"; },
      };
    }
  }

  global.WowRuntime = WowRuntime;
})(window);
