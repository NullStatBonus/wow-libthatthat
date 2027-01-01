// Browser-only design simulation for LibThatThat issue #161.
// Fictional places and sample data. No external libraries or assets.
(function () {
 "use strict";

 const $ = id => document.getElementById(id);
 const all = (sel, root = document) => [...root.querySelectorAll(sel)];
 const TAU = Math.PI * 2;
 const YARDS_PER_UNIT = 1000;

 // Proposed & reused LTT colors (WoW-safe flat values)
 const C = {
  panelFill: "#0e0f11",
  panelEdge: "#87693d",
  textPrimary: "#fff0cf",
  textAccent: "#f5c263",
  textMuted: "#c2bdb3",
  stripe: "#f2bf59",
  focus: "#a2e2ff",
  arrowFill: "#ffd161",
  arrowHighlight: "#fff2d6",
  arrowArrived: "#82e5ac",
  arrowRim: "#0a0d12",
  routeActive: "#ffd161",
  routeLater: "rgba(217,209,189,0.48)",
  routeFlight: "#7accff",
  routeFlightLater: "rgba(122,204,255,0.45)",
  routeRim: "#0a0d12",
  routeSpark: "#fff2d6",
  stopGoal: "#ffd161",
  playerPin: "#d896ff",
  playerArrow: "#fff5d6",
  areaFill: "rgba(87,184,163,0.16)",
  areaEdge: "rgba(115,209,189,0.72)",
  dangerFill: "rgba(235,122,92,0.15)",
  warningBar: "#ff983e",
  plainMapBg: "#12161b"
 };

 // Believable Attune Endgame map annotations (one calm family under the route line)
 const ATTUNE_ANNOTATIONS = {
  questArea: {
   id: "anno-quest-area",
   name: "Relic Dig",
   detail: "Quest area · Gather 3 vault seals before opening the gate.",
   poly: [[0.71, 0.59], [0.89, 0.57], [0.94, 0.72], [0.84, 0.84], [0.69, 0.76]],
   cx: 0.815,
   cy: 0.705
  },
  dangerCircle: {
   id: "anno-danger-circle",
   name: "Ashfang Patrol",
   detail: "Danger area · Elite pack patrols north of Millbridge; skirt south.",
   cx: 0.21,
   cy: 0.54,
   r: 0.056
  },
  detourLine: {
   id: "anno-detour-line",
   name: "South Bank Detour",
   detail: "Detour road · Safer low trail that avoids Ashfang Patrol.",
   points: [[0.14, 0.76], [0.24, 0.78], [0.34, 0.73], [0.41, 0.62], [0.41, 0.49]],
   cx: 0.34,
   cy: 0.73
  },
  leaderNote: {
   id: "anno-leader-note",
   name: "Low ford",
   detail: "Map note · Shallow river crossing used to skip the ridge patrol.",
   ax: 0.24,
   ay: 0.78
  }
 };

 const DEFAULT_ANNO = {
  area: true,
  numbers: true,
  icons: true,
  notes: true,
  danger: false,
  lines: false
 };

 // Fictional Attune Endgame multi-leg trip: Walk -> Flight -> Walk
 const ATTUNE_ROUTE = [
  { x: 0.14, y: 0.76, label: "Westvale Outpost", legType: "walk", legNum: 1 },
  { x: 0.30, y: 0.67, label: "Millbridge Fork", legType: "walk", legNum: 1 },
  { x: 0.41, y: 0.49, title: "Rookery Flight Master", stop: "flight", labelPos: { dx: 20, dy: 8, align: "left" }, legType: "walk", legNum: 1 },
  { x: 0.51, y: 0.36, label: "Mistwater Bay", legType: "flight", legNum: 2 },
  { x: 0.61, y: 0.32, label: "Mistwater Bay", legType: "flight", legNum: 2 },
  { x: 0.70, y: 0.36, title: "Highcliff Roost", stop: "landing", labelPos: { dx: -12, dy: 24, align: "right" }, legType: "flight", legNum: 2 },
  { x: 0.77, y: 0.49, label: "Cinder Ridge", legType: "walk", legNum: 3 },
  { x: 0.87, y: 0.28, title: "Sunken Vault Gate", stop: "goal", goal: true, labelPos: { dx: -4, dy: -19, align: "center" }, legType: "walk", legNum: 3 }
 ];

 // Sample route if user hands off to Closest Vendor
 const VENDOR_ROUTE = [
  { x: 0.14, y: 0.76, label: "Westvale Outpost", legType: "walk", legNum: 1 },
  { x: 0.26, y: 0.52, label: "Old Mill Road", legType: "walk", legNum: 1 },
  { x: 0.34, y: 0.30, title: "Ironworks Quartermaster", stop: "goal", goal: true, labelPos: { dx: 0, dy: -13, align: "center" }, legType: "walk", legNum: 1 }
 ];

 // Classic Era minimap zoom radius table (yards) vs WoW Forever live view radius
 const ERA_RADII = {
  outdoors: [233, 200, 167, 133, 100, 67],
  indoors: [150, 120, 90, 70, 50, 35]
 };
 const FOREVER_RADII = {
  outdoors: [220, 185, 150, 120, 92, 65],
  indoors: [140, 112, 86, 66, 48, 32]
 };

 const LOOK_NAMES = {
  a: "A · Open Chevron",
  b: "B · Compass Medallion",
  c: "C · Route Strip"
 };

 const BACKDROPS = {
  dusk: { sky: "#243542", farHill: "#1c2c38", nearHill: "#15232b", ground: "#1f2e28", road: "#474133", water: "#1b3a4a" },
  snow: { sky: "#dce5ec", farHill: "#c2ced8", nearHill: "#d2dce4", ground: "#e7edf2", road: "#b8b3a6", water: "#8cb3c9" },
  cave: { sky: "#0d1014", farHill: "#14181e", nearHill: "#101419", ground: "#171a1f", road: "#2a2b30", water: "#111c24" }
 };

 const DEFAULT_ARROW_POS = { x: 38, y: 19 };
 const MIN_OPACITY = 30;
 const osReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

 // Unified simulation state
 const state = {
  client: "era", // "era" | "forever"
  condition: "active", // "active" | "dungeon" | "continent" | "conflict" | "player-wp" | "arrived"
  backdrop: "dusk",
  simReducedMotion: false,
  look: "a",
  // Guiding host & route
  host: "Attune Endgame",
  guiding: true,
  sampleMode: false,
  route: ATTUNE_ROUTE,
  nextIdx: 1,
  // Player world state
  px: ATTUNE_ROUTE[0].x,
  py: ATTUNE_ROUTE[0].y,
  facing: 0.95, // radians: 0 = North, +pi/2 = East
  displayRelAngle: 0,
  walking: false,
  // Minimap
  mmShape: "round",
  mmRotate: false,
  mmZoom: 2,
  mmArea: "outdoors",
  // Forever marker occlusion toggle
  markerOccluded: false,
  // Waypoint slot simulation
  savedPlayerPin: { x: 0.22, y: 0.85, title: "South Pier" },
  savedQuest: "Supply Run",
  playerManualPin: { x: 0.56, y: 0.72, title: "Player pin" },
  slotState: "held", // "held" | "restored" | "player-wins" | "none"
  conflictRequested: false,
  // Settings (SETTINGS-STANDARD)
  providerPref: "auto", // "auto" | "tomtom" | "waypointui" | "game" | "ltt"
  whenGameMarker: "hide", // "hide" | "both" (WoW Forever only)
  hasTomTom: false,
  hasWaypointUI: false,
  showArrow: true,
  worldLines: true,
  minimapLines: true,
  mapNotes: true,
  spark: true,
  takeBackEnabled: false,
  takingBack: false,
  trail: [],
  size: 100,
  opacity: 100,
  locked: true,
  arrowPos: { ...DEFAULT_ARROW_POS },
  arrowCustomPos: false,
  savedArrowPosBeforeMove: null,
  savedArrowCustomBeforeMove: false,
  // Map display & annotations
  lttOnly: false,
  anno: { ...DEFAULT_ANNO },
  activeTooltipId: null,
  tooltipPinned: false,
  lastMarksSig: "",
  hiddenLabelCount: 0,
  // Shared update loop timing
  lastFrame: performance.now(),
  idleAccum: 0,
  stepAccum: 0,
  sparkTime: 0,
  activityBoostUntil: 0,
  pingTimer: 0
 };

 function isReducedMotion() {
  return osReducedMotion.matches || state.simReducedMotion;
 }

 function normAngle(a) {
  let x = a % TAU;
  if (x > Math.PI) x -= TAU;
  if (x < -Math.PI) x += TAU;
  return x;
 }

 function distUnits(ax, ay, bx, by) {
  return Math.hypot(bx - ax, by - ay);
 }

 function bearingTo(ax, ay, bx, by) {
  return Math.atan2(bx - ax, -(by - ay));
 }

 function getViewRadiusYards() {
  const table = state.client === "era" ? ERA_RADII : FOREVER_RADII;
  return table[state.mmArea][state.mmZoom];
 }

 function getCurrentStop() {
  for (let i = state.nextIdx; i < state.route.length; i++) {
   if (state.route[i].stop) return state.route[i];
  }
  return state.route[state.route.length - 1];
 }

 function getCurrentLegType() {
  const pt = state.route[Math.min(state.nextIdx, state.route.length - 1)];
  return pt ? pt.legType || "walk" : "walk";
 }

 function getRemainingYards() {
  if (!state.guiding || state.condition === "arrived" || state.condition === "continent") return 0;
  let total = 0;
  let cx = state.px, cy = state.py;
  for (let i = state.nextIdx; i < state.route.length; i++) {
   total += distUnits(cx, cy, state.route[i].x, state.route[i].y);
   cx = state.route[i].x;
   cy = state.route[i].y;
  }
  return Math.round(total * YARDS_PER_UNIT);
 }

 function getNextPoint() {
  return state.route[Math.min(state.nextIdx, state.route.length - 1)];
 }

 function isRouteActive() {
  return state.guiding && (state.condition === "active" || state.condition === "conflict");
 }

 // Shared waypoint resolution logic (Spec Behavior #1)
 function resolveProvider() {
  const savedName = state.savedPlayerPin.title;
  const savedQuest = state.savedQuest;
  const stopTitle = getCurrentStop().title || "your destination";

  if (!state.guiding) {
   return {
    id: "none",
    label: "None (guidance stopped)",
    showLttArrow: false,
    showGameMarker: false,
    holdsGameSlot: false,
    reason: state.client === "forever"
     ? `Guidance has ended. Your saved waypoint (${savedName}) and tracked quest (${savedQuest}) are back.`
     : "Guidance has ended."
   };
  }
  if (state.condition === "arrived") {
   return {
    id: "arrived",
    label: "None (arrived)",
    showLttArrow: state.showArrow,
    showGameMarker: false,
    holdsGameSlot: false,
    reason: state.client === "forever"
     ? `Guidance has ended at ${stopTitle}. Your saved waypoint (${savedName}) and tracked quest (${savedQuest}) are back.`
     : `Guidance has ended at ${stopTitle}.`
   };
  }
  if (state.condition === "dungeon") {
   return {
    id: "hidden",
    label: "Hidden (no position)",
    showLttArrow: false,
    showGameMarker: false,
    holdsGameSlot: state.client === "forever",
    reason: state.client === "forever"
     ? "Dungeons give no player position. Arrow, world marker, and map lines hide until you leave."
     : "Dungeons give no player position. Arrow and map lines hide until you leave."
   };
  }
  if (state.condition === "continent") {
   return {
    id: "continent",
    label: "None (other continent)",
    showLttArrow: state.showArrow,
    showGameMarker: false,
    holdsGameSlot: false,
    reason: state.client === "forever"
     ? "Destination is on another continent. No direction, distance, or map line can be shown here, and your waypoint slot is untouched."
     : "Destination is on another continent. No direction, distance, or map line can be shown here."
   };
  }
  if (state.condition === "player-wp") {
   const markerShown = state.client === "forever" && !state.markerOccluded;
   return {
    id: "player",
    label: state.client === "forever"
     ? (markerShown ? "Player's own waypoint" : "Player's own waypoint (marker hidden)")
     : "Player waypoint (manual)",
    showLttArrow: false,
    showGameMarker: markerShown,
    holdsGameSlot: false,
    reason: state.client === "forever"
     ? "You set your own waypoint, so it wins. LTT yields the slot and never clears a waypoint it did not set."
     : "You placed your own map pin, so LTT pauses its guide and leaves your pin alone."
   };
  }

  const canGame = state.client === "forever";
  let chosen = state.providerPref;
  let fallbackNote = "";

  if (chosen === "auto") {
   if (state.hasTomTom) chosen = "tomtom";
   else if (state.hasWaypointUI) chosen = "waypointui";
   else if (canGame) chosen = "game";
   else chosen = "ltt";
  } else if (chosen === "tomtom" && !state.hasTomTom) {
   chosen = "ltt";
   fallbackNote = "TomTom is not installed — using LTT arrow.";
  } else if (chosen === "waypointui" && !state.hasWaypointUI) {
   chosen = "ltt";
   fallbackNote = "WaypointUI is not installed — using LTT arrow.";
  } else if (chosen === "game" && !canGame) {
   chosen = "ltt";
   fallbackNote = "Classic Era has no game waypoint — using LTT arrow.";
  }

  const conflictPrefix = state.condition === "conflict"
   ? `Closest Vendor asked to guide, but ${state.host} keeps control until you switch. `
   : "";

  if (chosen === "tomtom") {
   return {
    id: "tomtom",
    label: "TomTom",
    showLttArrow: false,
    showGameMarker: false,
    holdsGameSlot: false,
    reason: conflictPrefix + "TomTom is active and owns the arrow. LTT still draws route lines on both maps."
   };
  }
  if (chosen === "waypointui") {
   return {
    id: "waypointui",
    label: "WaypointUI",
    showLttArrow: false,
    showGameMarker: false,
    holdsGameSlot: false,
    reason: conflictPrefix + "WaypointUI is active and owns the marker. LTT still draws route lines on both maps."
   };
  }
  if (chosen === "game") {
   const markerVisible = !state.markerOccluded;
   const showBoth = state.whenGameMarker === "both";
   const showLtt = state.showArrow && (showBoth || !markerVisible);
   return {
    id: "game",
    label: markerVisible
     ? (showBoth && state.showArrow ? "Game waypoint + LTT arrow" : "Game waypoint (WoW Forever)")
     : (showLtt ? "Game waypoint (marker hidden → LTT arrow)" : "Game waypoint (marker hidden; arrow off)"),
    showLttArrow: showLtt,
    showGameMarker: markerVisible,
    holdsGameSlot: true,
    reason: conflictPrefix + (markerVisible
     ? (showBoth && state.showArrow
      ? `WoW Forever draws the shared world marker alongside the LTT arrow. LTT holds your saved waypoint (${savedName}) until guidance ends.`
      : `WoW Forever draws the shared world marker. LTT holds your saved waypoint (${savedName}) and hides its arrow while the marker can be seen.`)
     : showLtt
      ? `The game marker cannot be seen right now, so LTT shows its arrow automatically. Your saved waypoint (${savedName}) returns when guidance ends.`
      : "The game marker cannot be seen, and Show arrow is turned off in settings.")
   };
  }

  return {
   id: "ltt",
   label: state.showArrow ? "LTT arrow" : "LTT (arrow off; map lines only)",
   showLttArrow: state.showArrow,
   showGameMarker: false,
   holdsGameSlot: false,
   reason: conflictPrefix + (fallbackNote || (!state.showArrow
    ? "Show arrow is turned off in settings. LTT draws route lines only."
    : state.client === "forever"
     ? "LTT draws its own arrow and route lines directly. Your game waypoint slot is untouched."
     : "LTT draws the directional arrow and route lines directly."))
  };
 }

 function directionBucket(relAngle, arrived, continent) {
  if (arrived) return "arrived";
  if (continent) return "continent";
  const deg = Math.abs(relAngle * 180 / Math.PI);
  if (deg <= 35) return "ahead";
  if (deg >= 135) return "behind";
  return "side";
 }

 function bucketColor(bucket) {
  if (bucket === "arrived") return C.arrowArrived;
  if (bucket === "continent") return C.textMuted;
  return C.arrowFill;
 }

 // Draw crisp WoW-renderable arrow shapes (flat fills + 1px/2px dark rims, zero blur/filters)
 function drawArrowGraphic(ctx, w, h, look, relAngle, bucket) {
  ctx.clearRect(0, 0, w, h);
  const cx = w / 2;
  const cy = h / 2;
  const fill = bucketColor(bucket);

  if (look === "b") {
   // Look B: Compass Medallion
   const r = Math.min(w, h) * 0.43;
   ctx.fillStyle = C.panelFill;
   ctx.beginPath();
   ctx.arc(cx, cy, r, 0, TAU);
   ctx.fill();
   ctx.lineWidth = 2;
   ctx.strokeStyle = C.panelEdge;
   ctx.stroke();

   // Inner subtle ring
   ctx.lineWidth = 1;
   ctx.strokeStyle = "#3a4550";
   ctx.beginPath();
   ctx.arc(cx, cy, r - 5, 0, TAU);
   ctx.stroke();

   // Cardinal ticks (N/E/S/W)
   ctx.strokeStyle = C.textMuted;
   ctx.lineWidth = 1.5;
   for (let i = 0; i < 4; i++) {
    const a = i * Math.PI / 2;
    ctx.beginPath();
    ctx.moveTo(cx + Math.cos(a) * (r - 6), cy + Math.sin(a) * (r - 6));
    ctx.lineTo(cx + Math.cos(a) * (r - 1), cy + Math.sin(a) * (r - 1));
    ctx.stroke();
   }

   drawPointerIcon(ctx, cx, cy, r * 0.64, relAngle, bucket, fill, "needle");
   return;
  }

  if (look === "c") {
   // Look C: Arrow inside compact square tile
   const s = Math.min(w, h) - 6;
   ctx.fillStyle = "#161d24";
   ctx.fillRect(cx - s / 2, cy - s / 2, s, s);
   ctx.lineWidth = 1;
   ctx.strokeStyle = C.panelEdge;
   ctx.strokeRect(cx - s / 2 + 0.5, cy - s / 2 + 0.5, s - 1, s - 1);
   drawPointerIcon(ctx, cx, cy, s * 0.36, relAngle, bucket, fill, "chevron");
   return;
  }

  // Look A (Recommended): Open Chevron with crisp dark rim
  drawPointerIcon(ctx, cx, cy, Math.min(w, h) * 0.42, relAngle, bucket, fill, "chevron");
 }

 function drawPointerIcon(ctx, cx, cy, r, relAngle, bucket, fill, style) {
  ctx.save();
  ctx.translate(cx, cy);

  if (bucket === "arrived") {
   // Check diamond (distinct shape for arrival)
   ctx.beginPath();
   ctx.moveTo(0, -r);
   ctx.lineTo(r, 0);
   ctx.lineTo(0, r);
   ctx.lineTo(-r, 0);
   ctx.closePath();
   ctx.fillStyle = C.arrowRim;
   ctx.fill();
   ctx.lineWidth = 2;
   ctx.strokeStyle = fill;
   ctx.stroke();

   // Crisp check mark inside
   ctx.beginPath();
   ctx.moveTo(-r * 0.42, 0);
   ctx.lineTo(-r * 0.1, r * 0.34);
   ctx.lineTo(r * 0.46, -r * 0.34);
   ctx.lineWidth = 3;
   ctx.lineCap = "square";
   ctx.lineJoin = "miter";
   ctx.strokeStyle = fill;
   ctx.stroke();
   ctx.restore();
   return;
  }

  if (bucket === "continent") {
   // Compass cross / no-direction ring
   ctx.beginPath();
   ctx.arc(0, 0, r * 0.72, 0, TAU);
   ctx.fillStyle = C.arrowRim;
   ctx.fill();
   ctx.lineWidth = 2;
   ctx.strokeStyle = fill;
   ctx.stroke();
   ctx.beginPath();
   ctx.moveTo(-r * 0.45, -r * 0.45);
   ctx.lineTo(r * 0.45, r * 0.45);
   ctx.moveTo(r * 0.45, -r * 0.45);
   ctx.lineTo(-r * 0.45, r * 0.45);
   ctx.stroke();
   ctx.restore();
   return;
  }

  ctx.rotate(relAngle);

  if (style === "needle") {
   const behindStroke = Math.max(2, r * 0.14);
   ctx.beginPath();
   ctx.moveTo(0, -r);
   ctx.lineTo(r * 0.62, r * 0.72);
   ctx.lineTo(0, r * 0.34);
   ctx.lineTo(-r * 0.62, r * 0.72);
   ctx.closePath();
   ctx.lineWidth = bucket === "behind" ? behindStroke + 2.8 : 4;
   ctx.strokeStyle = C.arrowRim;
   ctx.lineJoin = "miter";
   ctx.stroke();
   ctx.fillStyle = bucket === "behind" ? C.panelFill : fill;
   ctx.fill();
   if (bucket === "behind") {
    ctx.lineWidth = behindStroke;
    ctx.strokeStyle = fill;
    ctx.stroke();
    ctx.fillStyle = C.arrowRim;
    ctx.fillRect(-r * 0.56, r * 0.80, r * 1.12, 4.5);
    ctx.fillStyle = fill;
    ctx.fillRect(-r * 0.48, r * 0.83, r * 0.96, 2.5);
   } else if (bucket === "ahead") {
    ctx.beginPath();
    ctx.moveTo(0, -r * 0.68);
    ctx.lineTo(0, r * 0.14);
    ctx.lineWidth = 2.2;
    ctx.strokeStyle = C.arrowHighlight;
    ctx.stroke();
   }
  } else {
   // Open Chevron: calm gold throughout; shape carries ahead / side / behind
   const behindStroke = Math.max(2.2, r * 0.14);
   ctx.beginPath();
   ctx.moveTo(0, -r);
   ctx.lineTo(r * 0.82, r * 0.68);
   ctx.lineTo(0, r * 0.24);
   ctx.lineTo(-r * 0.82, r * 0.68);
   ctx.closePath();
   ctx.lineWidth = bucket === "behind" ? behindStroke + 3 : 4.5;
   ctx.strokeStyle = C.arrowRim;
   ctx.lineJoin = "miter";
   ctx.stroke();
   ctx.fillStyle = bucket === "behind" ? C.panelFill : fill;
   ctx.fill();

   if (bucket === "ahead") {
    // Crisp cream forward spine when aligned with the next point
    ctx.beginPath();
    ctx.moveTo(0, -r * 0.72);
    ctx.lineTo(0, r * 0.08);
    ctx.lineWidth = 2.4;
    ctx.strokeStyle = C.arrowHighlight;
    ctx.stroke();
   } else if (bucket === "behind") {
    // Hollow gold chevron + horizontal turn-around bar behind tail (no red error color)
    ctx.lineWidth = behindStroke;
    ctx.strokeStyle = fill;
    ctx.stroke();
    ctx.fillStyle = C.arrowRim;
    ctx.fillRect(-r * 0.68, r * 0.82, r * 1.36, 5);
    ctx.fillStyle = fill;
    ctx.fillRect(-r * 0.58, r * 0.85, r * 1.16, 3);
   }
  }
  ctx.restore();
 }

 // Render static preview canvases for Look A, B, C cards and the 4-angle strip
 function renderDesignPreviews() {
  for (const canvas of all(".look-canvas")) {
   const look = canvas.dataset.previewLook;
   const ctx = canvas.getContext("2d");
   const w = canvas.width, h = canvas.height;
   const pal = BACKDROPS[state.backdrop];

   // Draw simple flat backdrop band matching selected scene
   ctx.fillStyle = pal.sky;
   ctx.fillRect(0, 0, w, h * 0.55);
   ctx.fillStyle = pal.farHill;
   ctx.beginPath();
   ctx.moveTo(0, h * 0.58);
   ctx.lineTo(w * 0.28, h * 0.36);
   ctx.lineTo(w * 0.62, h * 0.50);
   ctx.lineTo(w, h * 0.34);
   ctx.lineTo(w, h);
   ctx.lineTo(0, h);
   ctx.closePath();
   ctx.fill();
   ctx.fillStyle = pal.ground;
   ctx.fillRect(0, h * 0.65, w, h * 0.35);

   if (look === "a") {
    drawArrowGraphic(ctx, w, 64, "a", 0.32, "ahead");
    drawOutlinedText(ctx, "Rookery Flight Master", w / 2, 85, 13, C.textPrimary, true);
    drawOutlinedText(ctx, "Walk · 420 yd", w / 2, 103, 12, C.textAccent, false);
   } else if (look === "b") {
    drawArrowGraphic(ctx, w, 56, "b", 0.32, "ahead");
    ctx.fillStyle = C.panelFill;
    ctx.fillRect(18, 60, w - 36, 36);
    ctx.strokeStyle = C.panelEdge;
    ctx.lineWidth = 1;
    ctx.strokeRect(18.5, 60.5, w - 37, 35);
    drawOutlinedText(ctx, "Rookery Flight Master", w / 2, 75, 11, C.textPrimary, true);
    drawOutlinedText(ctx, "Walk · 420 yd", w / 2, 90, 10.5, C.textAccent, false);
   } else {
    const bx = 10, by = 22, bw = w - 20, bh = 60;
    ctx.fillStyle = C.panelFill;
    ctx.fillRect(bx, by, bw, bh);
    ctx.strokeStyle = C.panelEdge;
    ctx.lineWidth = 1;
    ctx.strokeRect(bx + 0.5, by + 0.5, bw - 1, bh - 1);
    ctx.fillStyle = C.stripe;
    ctx.fillRect(bx, by, 3, bh);
    ctx.save();
    ctx.translate(bx + 8, by + 9);
    drawArrowGraphic(ctx, 42, 42, "c", 0.32, "ahead");
    ctx.restore();
    ctx.textAlign = "left";
    ctx.font = "700 11px -apple-system,BlinkMacSystemFont,sans-serif";
    ctx.fillStyle = C.textPrimary;
    ctx.fillText("Rookery Flight Master", bx + 56, by + 26);
    ctx.font = "600 10.5px -apple-system,BlinkMacSystemFont,sans-serif";
    ctx.fillStyle = C.textAccent;
    ctx.fillText("Walk · 420 yd", bx + 56, by + 43);
    ctx.textAlign = "center";
   }
  }

  // 4 Angle states in currently chosen look
  const specs = {
   ahead: { angle: 0, bucket: "ahead", title: "Rookery Flight Master", meta: "Walk · 280 yd" },
   side: { angle: Math.PI / 2, bucket: "side", title: "Highcliff Roost", meta: "Flight · 520 yd" },
   behind: { angle: Math.PI, bucket: "behind", title: "Turn around", meta: "Walk · 310 yd" },
   arrived: { angle: 0, bucket: "arrived", title: "Sunken Vault Gate", meta: "Arrived" }
  };

  for (const canvas of all(".angle-canvas")) {
   const key = canvas.dataset.previewAngle;
   const info = specs[key];
   const ctx = canvas.getContext("2d");
   const w = canvas.width, h = canvas.height;
   const pal = BACKDROPS[state.backdrop];

   ctx.fillStyle = pal.sky;
   ctx.fillRect(0, 0, w, h * 0.55);
   ctx.fillStyle = pal.nearHill;
   ctx.fillRect(0, h * 0.55, w, h * 0.45);

   if (state.look === "c") {
    const bx = 6, by = 22, bw = w - 12, bh = 58;
    ctx.fillStyle = C.panelFill;
    ctx.fillRect(bx, by, bw, bh);
    ctx.strokeStyle = C.panelEdge;
    ctx.lineWidth = 1;
    ctx.strokeRect(bx + 0.5, by + 0.5, bw - 1, bh - 1);
    ctx.fillStyle = info.bucket === "arrived" ? C.arrowArrived : C.stripe;
    ctx.fillRect(bx, by, 3, bh);
    ctx.save();
    ctx.translate(bx + 6, by + 9);
    drawArrowGraphic(ctx, 40, 40, "c", info.angle, info.bucket);
    ctx.restore();
    ctx.textAlign = "left";
    ctx.font = "700 11px -apple-system,BlinkMacSystemFont,sans-serif";
    ctx.fillStyle = C.textPrimary;
    ctx.fillText(info.title.slice(0, 17), bx + 52, by + 26);
    ctx.font = "600 11px -apple-system,BlinkMacSystemFont,sans-serif";
    ctx.fillStyle = info.bucket === "arrived" ? C.arrowArrived : C.textAccent;
    ctx.fillText(info.meta, bx + 52, by + 44);
    ctx.textAlign = "center";
   } else {
    drawArrowGraphic(ctx, w, 58, state.look, info.angle, info.bucket);
    if (state.look === "b") {
     ctx.fillStyle = C.panelFill;
     ctx.fillRect(10, 62, w - 20, 36);
     ctx.strokeStyle = C.panelEdge;
     ctx.lineWidth = 1;
     ctx.strokeRect(10.5, 62.5, w - 21, 35);
    }
    drawOutlinedText(ctx, info.title, w / 2, 77, 11, C.textPrimary, true);
    drawOutlinedText(ctx, info.meta, w / 2, 92, 11, info.bucket === "arrived" ? C.arrowArrived : C.textAccent, false);
   }
  }
 }

 function drawOutlinedText(ctx, text, x, y, size, color, bold, align = "center") {
  ctx.font = `${bold ? 700 : 600} ${size}px -apple-system,BlinkMacSystemFont,sans-serif`;
  ctx.textAlign = align;
  ctx.textBaseline = "alphabetic";
  ctx.fillStyle = "#000000";
  ctx.fillText(text, x - 1, y);
  ctx.fillText(text, x + 1, y);
  ctx.fillText(text, x, y - 1);
  ctx.fillText(text, x, y + 1);
  ctx.fillStyle = color;
  ctx.fillText(text, x, y);
  ctx.textAlign = "center";
 }

 // Draw simulated 3D game viewport (flat polygons, scrolling horizon as player turns, Forever marker)
 function drawScene(provider) {
  const canvas = $("scene-canvas");
  const ctx = canvas.getContext("2d");
  const w = canvas.width, h = canvas.height;
  const pal = BACKDROPS[state.backdrop];
  const horizon = Math.round(h * 0.48);

  // Sky
  ctx.fillStyle = pal.sky;
  ctx.fillRect(0, 0, w, horizon);

  // Parallax horizon peaks based on facing angle
  const shift = ((state.facing / TAU) * w * 2) % w;
  ctx.fillStyle = pal.farHill;
  drawMountainStrip(ctx, w, horizon, shift, [0, 48, 22, 68, 34, 52, 18, 60, 26]);
  ctx.fillStyle = pal.nearHill;
  drawMountainStrip(ctx, w, horizon + 12, shift * 1.4, [10, 26, 40, 18, 32, 44, 15, 28, 20]);

  // Ground
  ctx.fillStyle = pal.ground;
  ctx.fillRect(0, horizon, w, h - horizon);

  // Simple perspective road / flight bay cue
  const legType = getCurrentLegType();
  if (legType === "flight" && state.condition === "active" && state.guiding) {
   ctx.fillStyle = pal.water;
   ctx.fillRect(0, horizon + 20, w, h - horizon - 20);
   // Crisp cloud bands (flat rectangles)
   ctx.fillStyle = state.backdrop === "cave" ? "#252c36" : "#d8e7f0";
   const cx1 = ((w - shift * 0.8) % (w + 180)) - 90;
   ctx.fillRect(cx1, horizon - 46, 110, 10);
   ctx.fillRect((cx1 + 310) % (w + 160) - 80, horizon - 68, 130, 12);
  } else {
   // Flat road trapezoid pointing forward
   ctx.fillStyle = pal.road;
   ctx.beginPath();
   ctx.moveTo(w * 0.46, horizon);
   ctx.lineTo(w * 0.54, horizon);
   ctx.lineTo(w * 0.66, h);
   ctx.lineTo(w * 0.34, h);
   ctx.closePath();
   ctx.fill();
  }

  // Stylized player silhouette at lower-center
  const px = w * 0.5;
  const py = h * 0.82;
  ctx.fillStyle = "#0b0f14";
  ctx.beginPath();
  ctx.ellipse(px, py + 18, 20, 7, 0, 0, TAU);
  ctx.fill();
  // Cloak + shoulders (flat shapes)
  ctx.fillStyle = legType === "flight" && state.condition === "active" ? "#4e7fa1" : "#3a5b6e";
  ctx.beginPath();
  ctx.moveTo(px - 14, py + 14);
  ctx.lineTo(px - 10, py - 14);
  ctx.lineTo(px + 10, py - 14);
  ctx.lineTo(px + 14, py + 14);
  ctx.closePath();
  ctx.fill();
  ctx.strokeStyle = "#0a0f14";
  ctx.lineWidth = 2;
  ctx.stroke();
  ctx.fillStyle = "#f0d3a1";
  ctx.beginPath();
  ctx.arc(px, py - 21, 7, 0, TAU);
  ctx.fill();
  ctx.stroke();

  // WoW Forever Game World Marker (only when Forever & marker visible)
  if (provider.showGameMarker) {
   const target = state.condition === "player-wp" ? state.playerManualPin : getNextPoint();
   const b = bearingTo(state.px, state.py, target.x, target.y);
   const rel = normAngle(b - state.facing);
   const fov = Math.PI * 0.44;
   const distYd = state.condition === "player-wp"
    ? Math.round(distUnits(state.px, state.py, target.x, target.y) * YARDS_PER_UNIT)
    : getRemainingYards();

   if (Math.abs(rel) <= fov) {
    const mx = w * 0.5 + (rel / fov) * (w * 0.40);
    const my = horizon - 18;
    const isPlayerWp = state.condition === "player-wp";
    const markerColor = isPlayerWp ? C.playerPin : "#ffd86b";

    // Crisp WoW-style diamond world marker (flat polygon + outline)
    ctx.fillStyle = "#0a0f14";
    ctx.beginPath();
    ctx.moveTo(mx, my - 17);
    ctx.lineTo(mx + 14, my);
    ctx.lineTo(mx, my + 17);
    ctx.lineTo(mx - 14, my);
    ctx.closePath();
    ctx.fill();

    ctx.fillStyle = markerColor;
    ctx.beginPath();
    ctx.moveTo(mx, my - 13);
    ctx.lineTo(mx + 10, my);
    ctx.lineTo(mx, my + 13);
    ctx.lineTo(mx - 10, my);
    ctx.closePath();
    ctx.fill();

    ctx.fillStyle = "#0a0f14";
    ctx.fillRect(mx - 2, my - 2, 4, 4);

    drawOutlinedText(ctx, `${distYd} yd`, mx, my + 31, 12, markerColor, true);
    drawOutlinedText(ctx, isPlayerWp ? "Player marker" : "Game marker", mx, my - 22, 11, C.textPrimary, false);
   } else {
    // Edge clamp indicator for Forever marker
    const side = rel > 0 ? 1 : -1;
    const mx = side > 0 ? w - 34 : 34;
    const my = horizon;
    ctx.fillStyle = "#0a0f14";
    ctx.fillRect(mx - 20, my - 14, 40, 28);
    ctx.strokeStyle = "#ffd86b";
    ctx.lineWidth = 2;
    ctx.strokeRect(mx - 20, my - 14, 40, 28);
    drawOutlinedText(ctx, side > 0 ? "▸" : "◂", mx, my + 5, 16, "#ffd86b", true);
   }
  }
 }

 function drawMountainStrip(ctx, w, baseY, shift, heights) {
  const step = w / (heights.length - 1);
  ctx.beginPath();
  ctx.moveTo(0, baseY + 20);
  for (let rep = -1; rep <= 1; rep++) {
   for (let i = 0; i < heights.length; i++) {
    const x = i * step - shift + rep * w;
    const y = baseY - heights[i];
    ctx.lineTo(x, y);
   }
  }
  ctx.lineTo(w, baseY + 20);
  ctx.closePath();
  ctx.fill();
 }

 // Draw original fictional map art (World Map & Minimap share the same terrain shapes)
 function drawTerrain(ctx, project) {
  // Base water
  ctx.fillStyle = "#18303d";
  ctx.fillRect(-2000, -2000, 4000, 4000);

  // Westvale landmass
  drawWorldPoly(ctx, project, [
   [0.02, 0.96], [0.02, 0.08], [0.46, 0.06], [0.50, 0.24],
   [0.44, 0.44], [0.46, 0.62], [0.38, 0.88], [0.22, 0.96]
  ], "#29392f", "#455a4b");

  // Mistwatch eastern landmass
  drawWorldPoly(ctx, project, [
   [0.64, 0.08], [0.97, 0.08], [0.97, 0.92], [0.56, 0.92],
   [0.54, 0.68], [0.64, 0.46], [0.60, 0.26]
  ], "#2e3b32", "#475c4d");

  // Cinder Ridge highlands
  drawWorldPoly(ctx, project, [
   [0.72, 0.42], [0.85, 0.38], [0.88, 0.56], [0.74, 0.58]
  ], "#3c3b36", "#59544b");

  // Westvale meadow road (simple line)
  ctx.strokeStyle = "#5c5340";
  ctx.lineWidth = 3;
  ctx.beginPath();
  const roadPts = [[0.14, 0.76], [0.30, 0.67], [0.41, 0.49], [0.34, 0.30]];
  roadPts.forEach((pt, idx) => {
   const [sx, sy] = project(pt[0], pt[1]);
   if (idx === 0) ctx.moveTo(sx, sy); else ctx.lineTo(sx, sy);
  });
  ctx.stroke();

  // Eastern ridge trail
  ctx.beginPath();
  [[0.70, 0.36], [0.77, 0.49], [0.87, 0.28]].forEach((pt, idx) => {
   const [sx, sy] = project(pt[0], pt[1]);
   if (idx === 0) ctx.moveTo(sx, sy); else ctx.lineTo(sx, sy);
  });
  ctx.stroke();
 }

 function drawWorldPoly(ctx, project, pts, fill, stroke) {
  ctx.beginPath();
  pts.forEach((p, idx) => {
   const [sx, sy] = project(p[0], p[1]);
   if (idx === 0) ctx.moveTo(sx, sy); else ctx.lineTo(sx, sy);
  });
  ctx.closePath();
  ctx.fillStyle = fill;
  ctx.fill();
  ctx.lineWidth = 1.5;
  ctx.strokeStyle = stroke;
  ctx.stroke();
 }

 // Draw evenly spaced dots/flight dashes carrying spacing around bends,
 // keeping clear of stop marks and player arrow.
 function drawRoutePolyline(ctx, screenPts, opts) {
  if (screenPts.length < 2) return;
  const { isFlight, isActive, exclusions, showSpark } = opts;
  const spacing = isFlight ? 16 : (isActive ? 12 : 14);
  const dotR = isActive ? 3.4 : 2.5;
  const fill = isFlight
   ? (isActive ? C.routeFlight : C.routeFlightLater)
   : (isActive ? C.routeActive : C.routeLater);

  let carry = spacing * 0.4;
  let totalLen = 0;
  const segLens = [];

  for (let i = 0; i < screenPts.length - 1; i++) {
   const a = screenPts[i], b = screenPts[i + 1];
   const len = Math.hypot(b[0] - a[0], b[1] - a[1]);
   segLens.push(len);
   totalLen += len;
   if (len < 0.5) continue;

   const ux = (b[0] - a[0]) / len;
   const uy = (b[1] - a[1]) / len;
   const ang = Math.atan2(uy, ux);

   let d = carry;
   while (d <= len) {
    const sx = a[0] + ux * d;
    const sy = a[1] + uy * d;
    if (!inExclusion(sx, sy, exclusions)) {
     if (isFlight) {
      drawFlightDash(ctx, sx, sy, ang, isActive ? 5.5 : 4.2, fill);
     } else {
      ctx.beginPath();
      ctx.arc(sx, sy, dotR + 1.5, 0, TAU);
      ctx.fillStyle = C.routeRim;
      ctx.fill();
      ctx.beginPath();
      ctx.arc(sx, sy, dotR, 0, TAU);
      ctx.fillStyle = fill;
      ctx.fill();
     }
    }
    d += spacing;
   }
   carry = d - len;
  }

  // Optional moving spark along current leg (disabled on reduced motion)
  if (showSpark && totalLen > 24 && !isReducedMotion()) {
   const travel = (state.sparkTime * 68) % totalLen;
   let acc = 0;
   for (let i = 0; i < segLens.length; i++) {
    const len = segLens[i];
    if (acc + len >= travel && len > 0.5) {
     const t = (travel - acc) / len;
     const sx = screenPts[i][0] + (screenPts[i + 1][0] - screenPts[i][0]) * t;
     const sy = screenPts[i][1] + (screenPts[i + 1][1] - screenPts[i][1]) * t;
     if (!inExclusion(sx, sy, exclusions)) {
      ctx.save();
      ctx.translate(sx, sy);
      ctx.rotate(Math.PI / 4);
      ctx.fillStyle = C.routeRim;
      ctx.fillRect(-5.5, -5.5, 11, 11);
      ctx.fillStyle = C.routeSpark;
      ctx.fillRect(-3.5, -3.5, 7, 7);
      ctx.restore();
     }
     break;
    }
    acc += len;
   }
  }
 }

 function drawFlightDash(ctx, x, y, ang, halfLen, fill) {
  ctx.save();
  ctx.translate(x, y);
  ctx.rotate(ang);
  // Crisp chevron-dash so flight legs read by shape as well as color
  ctx.beginPath();
  ctx.moveTo(-halfLen, -2.6);
  ctx.lineTo(halfLen * 0.4, -2.6);
  ctx.lineTo(halfLen, 0);
  ctx.lineTo(halfLen * 0.4, 2.6);
  ctx.lineTo(-halfLen, 2.6);
  ctx.closePath();
  ctx.lineWidth = 2.6;
  ctx.strokeStyle = C.routeRim;
  ctx.stroke();
  ctx.fillStyle = fill;
  ctx.fill();
  ctx.restore();
 }

 function inExclusion(x, y, list) {
  for (const ex of list) {
   if (Math.hypot(x - ex.x, y - ex.y) < ex.r) return true;
  }
  return false;
 }

 // Split route into active leg polyline (from player to current stop) and later leg polylines
 function buildRouteLegs() {
  if (!state.guiding || state.condition === "dungeon" || state.condition === "continent" || state.condition === "arrived" || state.condition === "player-wp") {
   return [];
  }
  const legs = [];
  let legPoints = [{ x: state.px, y: state.py }];
  let currentLegNum = state.route[Math.min(state.nextIdx, state.route.length - 1)].legNum || 1;
  let currentLegType = getCurrentLegType();

  for (let i = state.nextIdx; i < state.route.length; i++) {
   const pt = state.route[i];
   if ((pt.legNum || 1) !== currentLegNum) {
    legs.push({ points: legPoints, isFlight: currentLegType === "flight", isActive: legs.length === 0 });
    const prev = state.route[i - 1];
    legPoints = [{ x: prev.x, y: prev.y }, { x: pt.x, y: pt.y }];
    currentLegNum = pt.legNum || 1;
    currentLegType = pt.legType || "walk";
   } else {
    legPoints.push({ x: pt.x, y: pt.y });
   }
  }
  if (legPoints.length >= 2) {
   legs.push({ points: legPoints, isFlight: currentLegType === "flight", isActive: legs.length === 0 });
  }
  return legs;
 }

 function drawStopMark(ctx, sx, sy, stopType, showFlightIcon) {
  ctx.save();
  ctx.translate(sx, sy);
  if (stopType === "goal") {
   ctx.beginPath();
   ctx.arc(0, 0, 8.5, 0, TAU);
   ctx.fillStyle = C.routeRim;
   ctx.fill();
   ctx.lineWidth = 2.5;
   ctx.strokeStyle = C.stopGoal;
   ctx.stroke();
   ctx.beginPath();
   ctx.arc(0, 0, 3, 0, TAU);
   ctx.fillStyle = C.stopGoal;
   ctx.fill();
  } else if ((stopType === "flight" || stopType === "landing") && showFlightIcon) {
   // Addon Flight master icon mark (flat diamond badge + straight-line wings)
   ctx.beginPath();
   ctx.moveTo(0, -9.5);
   ctx.lineTo(9.5, 0);
   ctx.lineTo(0, 9.5);
   ctx.lineTo(-9.5, 0);
   ctx.closePath();
   ctx.fillStyle = C.panelFill;
   ctx.fill();
   ctx.lineWidth = 3;
   ctx.strokeStyle = C.routeRim;
   ctx.stroke();
   ctx.lineWidth = 1.8;
   ctx.strokeStyle = C.routeFlight;
   ctx.stroke();
   // Stylized flat wing pair (straight segments only)
   ctx.fillStyle = C.routeFlight;
   ctx.beginPath();
   ctx.moveTo(-6, -1);
   ctx.lineTo(-1, -4.5);
   ctx.lineTo(0, -1.5);
   ctx.lineTo(1, -4.5);
   ctx.lineTo(6, -1);
   ctx.lineTo(3.5, 3);
   ctx.lineTo(0, 0.5);
   ctx.lineTo(-3.5, 3);
   ctx.closePath();
   ctx.fill();
   ctx.fillStyle = C.textPrimary;
   ctx.fillRect(-1, -2.5, 2, 5.5);
  } else if (stopType === "flight") {
   // Plain route flight stop ring (when Flight master icons are off)
   ctx.beginPath();
   ctx.arc(0, 0, 7, 0, TAU);
   ctx.fillStyle = C.routeRim;
   ctx.fill();
   ctx.lineWidth = 2;
   ctx.strokeStyle = C.routeFlight;
   ctx.stroke();
   ctx.beginPath();
   ctx.arc(0, 0, 2.5, 0, TAU);
   ctx.fillStyle = C.routeFlight;
   ctx.fill();
  } else {
   // Landing ring
   ctx.beginPath();
   ctx.arc(0, 0, 6.5, 0, TAU);
   ctx.fillStyle = C.routeRim;
   ctx.fill();
   ctx.lineWidth = 2;
   ctx.strokeStyle = C.routeFlight;
   ctx.stroke();
  }
  ctx.restore();
 }

 // WoW-safe straight-segment circle polygon (no Bezier curves)
 function polygonCirclePoints(cx, cy, r, sides = 24) {
  const pts = [];
  for (let i = 0; i < sides; i++) {
   const a = (i / sides) * TAU;
   pts.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]);
  }
  return pts;
 }

 // Flat translucent quest area with outer straight-segment border only (no inner lines)
 function drawShadedArea(ctx, project, poly) {
  const pts = poly.map(p => project(p[0], p[1]));
  ctx.save();
  ctx.beginPath();
  pts.forEach((p, idx) => {
   if (idx === 0) ctx.moveTo(p[0], p[1]); else ctx.lineTo(p[0], p[1]);
  });
  ctx.closePath();
  ctx.fillStyle = C.areaFill;
  ctx.fill();
  ctx.lineWidth = 3;
  ctx.strokeStyle = "rgba(10,13,18,0.55)";
  ctx.stroke();
  ctx.lineWidth = 1.5;
  ctx.strokeStyle = C.areaEdge;
  ctx.stroke();
  ctx.restore();
 }

 // Flat caution triangle + exclamation icon (non-color cue for danger area)
 function drawHazardIcon(ctx, sx, sy, r) {
  ctx.save();
  ctx.translate(sx, sy);
  ctx.beginPath();
  ctx.moveTo(0, -r);
  ctx.lineTo(r * 0.92, r * 0.72);
  ctx.lineTo(-r * 0.92, r * 0.72);
  ctx.closePath();
  ctx.fillStyle = C.panelFill;
  ctx.fill();
  ctx.lineWidth = 3;
  ctx.strokeStyle = C.routeRim;
  ctx.lineJoin = "miter";
  ctx.stroke();
  ctx.lineWidth = 1.6;
  ctx.strokeStyle = C.warningBar;
  ctx.stroke();
  ctx.fillStyle = C.warningBar;
  ctx.fillRect(-1, -r * 0.45, 2, r * 0.62);
  ctx.fillRect(-1, r * 0.30, 2, 2);
  ctx.restore();
 }

 // Danger circle: flat fill + mathematically clipped diagonal hatch + segmented ring + hazard icon
 // On minimap (fillAndHatch = false): outer ring + hazard icon only (no shaded fill)
 function drawDangerCircle(ctx, project, dc, fillAndHatch) {
  const [sx, sy] = project(dc.cx, dc.cy);
  const [ex, ey] = project(dc.cx + dc.r, dc.cy);
  const sr = Math.hypot(ex - sx, ey - sy);
  if (sr < 4) return { sx, sy, sr };
  const pts = polygonCirclePoints(sx, sy, sr, 24);
  const traceCircle = () => {
   ctx.beginPath();
   pts.forEach((p, idx) => {
    if (idx === 0) ctx.moveTo(p[0], p[1]); else ctx.lineTo(p[0], p[1]);
   });
   ctx.closePath();
  };

  ctx.save();
  if (fillAndHatch) {
   traceCircle();
   ctx.fillStyle = C.dangerFill;
   ctx.fill();

   // Diagonal straight-line hatch clipped mathematically to the circle (no canvas clip)
   const r = Math.max(0, sr - 0.8);
   const step = 7;
   const invSqrt2 = Math.SQRT1_2;
   const maxIdx = Math.floor((r - 1.5) / step);
   ctx.strokeStyle = "rgba(255,152,62,0.28)";
   ctx.lineWidth = 1;
   ctx.beginPath();
   for (let i = -maxIdx; i <= maxIdx; i++) {
    const d = i * step;
    const half = Math.sqrt(r * r - d * d);
    const mx = sx + d * invSqrt2;
    const my = sy + d * invSqrt2;
    ctx.moveTo(mx - half * invSqrt2, my + half * invSqrt2);
    ctx.lineTo(mx + half * invSqrt2, my - half * invSqrt2);
   }
   ctx.stroke();
  }

  // Segmented outer ring (retrace circle path after hatch so the dashed ring draws on both maps)
  traceCircle();
  ctx.setLineDash([5, 4]);
  ctx.lineWidth = 2.8;
  ctx.strokeStyle = "rgba(10,13,18,0.68)";
  ctx.stroke();
  ctx.lineWidth = 1.4;
  ctx.strokeStyle = C.warningBar;
  ctx.stroke();
  ctx.setLineDash([]);
  ctx.restore();

  drawHazardIcon(ctx, sx, sy, fillAndHatch ? 8.5 : 7.5);
  return { sx, sy, sr };
 }

 // Extra map line (dotted detour trail) drawn calmly beneath the route line
 function drawExtraDottedLine(ctx, screenPts, exclusions) {
  if (screenPts.length < 2) return;
  const spacing = 11;
  let carry = spacing * 0.45;
  for (let i = 0; i < screenPts.length - 1; i++) {
   const a = screenPts[i], b = screenPts[i + 1];
   const len = Math.hypot(b[0] - a[0], b[1] - a[1]);
   if (len < 0.5) continue;
   const ux = (b[0] - a[0]) / len;
   const uy = (b[1] - a[1]) / len;
   let d = carry;
   while (d <= len) {
    const sx = a[0] + ux * d;
    const sy = a[1] + uy * d;
    if (!inExclusion(sx, sy, exclusions)) {
     ctx.fillStyle = C.routeRim;
     ctx.fillRect(sx - 3, sy - 3, 6, 6);
     ctx.fillStyle = C.areaEdge;
     ctx.fillRect(sx - 1.8, sy - 1.8, 3.6, 3.6);
    }
    d += spacing;
   }
   carry = d - len;
  }
 }

 // Crisp numbered stop chip placed cleanly beside a stop (never covering the route line)
 function getStopBadgeOffset(stopType) {
  if (stopType === "flight") return { dx: -14, dy: -12 };
  if (stopType === "landing") return { dx: 12, dy: -13 };
  return { dx: 14, dy: 9 };
 }

 function drawNumberBadge(ctx, bx, by, num) {
  const s = 15;
  ctx.save();
  ctx.fillStyle = C.routeRim;
  ctx.fillRect(bx - s / 2 - 1, by - s / 2 - 1, s + 2, s + 2);
  ctx.fillStyle = C.panelFill;
  ctx.fillRect(bx - s / 2, by - s / 2, s, s);
  ctx.strokeStyle = C.areaEdge;
  ctx.lineWidth = 1.2;
  ctx.strokeRect(bx - s / 2 + 0.5, by - s / 2 + 0.5, s - 1, s - 1);
  ctx.font = "700 10px -apple-system,BlinkMacSystemFont,sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillStyle = C.textPrimary;
  ctx.fillText(String(num), bx, by + 0.5);
  ctx.restore();
 }

 // Small diamond anchor for the short map note (dot shows on minimap; leader & text stay on world map)
 function drawNoteAnchor(ctx, sx, sy) {
  ctx.save();
  ctx.translate(sx, sy);
  ctx.beginPath();
  ctx.moveTo(0, -5);
  ctx.lineTo(5, 0);
  ctx.lineTo(0, 5);
  ctx.lineTo(-5, 0);
  ctx.closePath();
  ctx.fillStyle = C.panelFill;
  ctx.fill();
  ctx.lineWidth = 2.4;
  ctx.strokeStyle = C.routeRim;
  ctx.stroke();
  ctx.lineWidth = 1.3;
  ctx.strokeStyle = C.areaEdge;
  ctx.stroke();
  ctx.restore();
 }

 // Label collision helpers so labels never overlap route, stops, icons, or each other at any page size
 function rectsOverlap(a, b, pad = 4) {
  return !(a.x2 + pad <= b.x1 || a.x1 - pad >= b.x2 || a.y2 + pad <= b.y1 || a.y1 - pad >= b.y2);
 }

 function rectHitsCircle(rect, cx, cy, r) {
  const nx = Math.max(rect.x1, Math.min(cx, rect.x2));
  const ny = Math.max(rect.y1, Math.min(cy, rect.y2));
  return Math.hypot(cx - nx, cy - ny) < r;
 }

 function makeLabelBox(ctx, text, x, y, fontPx, align, bold) {
  ctx.font = `${bold ? 700 : 600} ${fontPx}px -apple-system,BlinkMacSystemFont,sans-serif`;
  const tw = ctx.measureText(text).width;
  const padX = 3;
  let x1, x2;
  if (align === "left") {
   x1 = x - padX;
   x2 = x + tw + padX;
  } else if (align === "right") {
   x1 = x - tw - padX;
   x2 = x + padX;
  } else {
   x1 = x - tw / 2 - padX;
   x2 = x + tw / 2 + padX;
  }
  const y1 = y - fontPx + 1;
  const y2 = y + 3;
  return { x1, y1, x2, y2 };
 }

 function isLabelBoxClear(box, placedBoxes, pointObstacles, rectObstacles, w, h) {
  if (box.x1 < 6 || box.y1 < 6 || box.x2 > w - 6 || box.y2 > h - 6) return false;
  for (const r of rectObstacles) {
   if (rectsOverlap(box, r, 3)) return false;
  }
  for (const b of placedBoxes) {
   if (rectsOverlap(box, b, 4)) return false;
  }
  for (const pt of pointObstacles) {
   if (rectHitsCircle(box, pt.x, pt.y, pt.r)) return false;
  }
  return true;
 }

 function samplePolylineObstacles(pts, out, step = 8, r = 10) {
  for (let i = 0; i < pts.length - 1; i++) {
   const a = pts[i], b = pts[i + 1];
   const len = Math.hypot(b[0] - a[0], b[1] - a[1]);
   const n = Math.max(1, Math.ceil(len / step));
   for (let k = 0; k <= n; k++) {
    const t = k / n;
    out.push({ x: a[0] + (b[0] - a[0]) * t, y: a[1] + (b[1] - a[1]) * t, r });
   }
  }
 }

 function drawPlayerPin(ctx, sx, sy) {
  ctx.save();
  ctx.translate(sx, sy);
  ctx.beginPath();
  ctx.moveTo(0, -8);
  ctx.lineTo(7, 0);
  ctx.lineTo(0, 8);
  ctx.lineTo(-7, 0);
  ctx.closePath();
  ctx.fillStyle = C.routeRim;
  ctx.fill();
  ctx.lineWidth = 2;
  ctx.strokeStyle = C.playerPin;
  ctx.stroke();
  ctx.fillStyle = C.playerPin;
  ctx.fillRect(-2, -2, 4, 4);
  ctx.restore();
 }

 function drawPlayerArrow(ctx, sx, sy, angleRad) {
  ctx.save();
  ctx.translate(sx, sy);
  ctx.rotate(angleRad);
  ctx.beginPath();
  ctx.moveTo(0, -9);
  ctx.lineTo(6.5, 7);
  ctx.lineTo(0, 3.5);
  ctx.lineTo(-6.5, 7);
  ctx.closePath();
  ctx.lineWidth = 3;
  ctx.strokeStyle = C.routeRim;
  ctx.stroke();
  ctx.fillStyle = C.playerArrow;
  ctx.fill();
  ctx.restore();
 }

 // Draw World Map canvas
 function drawWorldMap(provider) {
  const canvas = $("world-canvas");
  const ctx = canvas.getContext("2d");
  const w = canvas.width, h = canvas.height;
  const project = (wx, wy) => [wx * w, wy * h];
  const notesActive = state.mapNotes && state.condition !== "dungeon";
  const showStops = state.guiding && state.condition !== "dungeon" && state.condition !== "continent";
  const showFlightIcons = notesActive && state.anno.icons;
  const showNumbers = notesActive && state.anno.numbers && showStops;

  ctx.save();
  ctx.beginPath();
  ctx.rect(0, 0, w, h);
  ctx.clip();

  // Game map art vs plain flat background ("Show only what LTT draws")
  const rectObstacles = [];
  if (state.lttOnly) {
   ctx.fillStyle = C.plainMapBg;
   ctx.fillRect(0, 0, w, h);
  } else {
   drawTerrain(ctx, project);
   // Fictional game zone names (part of the game's own map)
   const zones = [
    { text: "WESTVALE", x: w * 0.17, y: h * 0.14, size: 11, color: "#a7bcae" },
    { text: "MISTWATER BAY", x: w * 0.53, y: h * 0.85, size: 10, color: "#8eb9cc" },
    { text: "MISTWATCH COAST", x: w * 0.80, y: h * 0.13, size: 11, color: "#a7bcae" }
   ];
   for (const z of zones) {
    drawOutlinedText(ctx, z.text, z.x, z.y, z.size, z.color, true);
    rectObstacles.push(makeLabelBox(ctx, z.text, z.x, z.y, z.size, "center", true));
   }
  }

  // Exclusions around stop marks and player arrow (also collected for label collision checks)
  const [psx, psy] = project(state.px, state.py);
  const exclusions = [];
  const pointObstacles = [];
  if (state.condition !== "dungeon") {
   exclusions.push({ x: psx, y: psy, r: 15 });
   pointObstacles.push({ x: psx, y: psy, r: 15 });
  }
  const stops = state.route.filter(p => p.stop);
  if (showStops) {
   for (const st of stops) {
    const [sx, sy] = project(st.x, st.y);
    exclusions.push({ x: sx, y: sy, r: 14 });
    pointObstacles.push({ x: sx, y: sy, r: 15 });
    if (showNumbers) {
     const off = getStopBadgeOffset(st.stop);
     pointObstacles.push({ x: sx + off.dx, y: sy + off.dy, r: 11 });
    }
   }
  }

  // 1. Shaded quest area (under route line)
  if (notesActive && state.anno.area) {
   drawShadedArea(ctx, project, ATTUNE_ANNOTATIONS.questArea.poly);
  }

  // 2. Danger circle with hatch pattern & hazard icon (under route line)
  let dangerScreen = null;
  if (notesActive && state.anno.danger) {
   dangerScreen = drawDangerCircle(ctx, project, ATTUNE_ANNOTATIONS.dangerCircle, true);
   pointObstacles.push({ x: dangerScreen.sx, y: dangerScreen.sy, r: 13 });
  }

  // 3. Extra dotted detour road (under route line)
  if (notesActive && state.anno.lines) {
   const detourPts = ATTUNE_ANNOTATIONS.detourLine.points.map(p => project(p[0], p[1]));
   samplePolylineObstacles(detourPts, pointObstacles, 12, 7);
   drawExtraDottedLine(ctx, detourPts, exclusions);
  }

  // Breadcrumb trail if Take me back opt-in has recorded points
  if (state.takeBackEnabled && state.trail.length > 1 && state.condition !== "dungeon") {
   ctx.strokeStyle = "rgba(130,230,173,0.45)";
   ctx.lineWidth = 2;
   ctx.beginPath();
   state.trail.forEach((pt, idx) => {
    const [sx, sy] = project(pt.x, pt.y);
    if (idx === 0) ctx.moveTo(sx, sy); else ctx.lineTo(sx, sy);
   });
   ctx.stroke();
  }

  // 4. LTT Route lines (always on top of addon areas, circles, and extra lines)
  if (state.worldLines) {
   const legs = buildRouteLegs();
   for (let i = legs.length - 1; i >= 0; i--) {
    const leg = legs[i];
    const pts = leg.points.map(p => project(p.x, p.y));
    samplePolylineObstacles(pts, pointObstacles, 8, 10);
    drawRoutePolyline(ctx, pts, {
     isFlight: leg.isFlight,
     isActive: leg.isActive,
     exclusions,
     showSpark: leg.isActive && state.spark
    });
   }
  }

  // 5. Stop marks, Flight master icons, and Numbered stop badges
  if (showStops) {
   stops.forEach((st, idx) => {
    const [sx, sy] = project(st.x, st.y);
    drawStopMark(ctx, sx, sy, st.stop, showFlightIcons);
    if (showNumbers) {
     const off = getStopBadgeOffset(st.stop);
     drawNumberBadge(ctx, sx + off.dx, sy + off.dy, idx + 1);
    }
   });
  }

  // 6. Short note anchor dot
  let noteAnchor = null;
  if (notesActive && state.anno.notes) {
   const [ax, ay] = project(ATTUNE_ANNOTATIONS.leaderNote.ax, ATTUNE_ANNOTATIONS.leaderNote.ay);
   noteAnchor = { x: ax, y: ay };
   drawNoteAnchor(ctx, ax, ay);
   pointObstacles.push({ x: ax, y: ay, r: 9 });
  }

  // 7. Player's own waypoint pin (saved or active)
  let pinLabelTask = null;
  if (state.condition === "player-wp") {
   const [mx, my] = project(state.playerManualPin.x, state.playerManualPin.y);
   drawPlayerPin(ctx, mx, my);
   pointObstacles.push({ x: mx, y: my, r: 12 });
   pinLabelTask = { text: "Player waypoint", x: mx, y: my, color: C.playerPin };
  } else if (state.client === "forever" && state.condition !== "dungeon") {
   const [sx, sy] = project(state.savedPlayerPin.x, state.savedPlayerPin.y);
   const pinLabel = (!state.guiding || state.condition === "arrived")
    ? `Restored: ${state.savedPlayerPin.title}`
    : (state.condition === "continent" || !provider.holdsGameSlot)
     ? `${state.savedPlayerPin.title} (untouched)`
     : `Saved: ${state.savedPlayerPin.title}`;
   drawPlayerPin(ctx, sx, sy);
   pointObstacles.push({ x: sx, y: sy, r: 12 });
   pinLabelTask = { text: pinLabel, x: sx, y: sy, color: C.playerPin };
  }

  if (state.condition === "continent") {
   rectObstacles.push({ x1: 12, y1: h - 56, x2: w - 12, y2: h - 12 });
  }

  // 8. Collision-free labels (never overlap route, stops, badges, or each other at any page width)
  let hiddenLabels = 0;
  if (state.condition !== "dungeon") {
   const cssW = canvas.clientWidth || w;
   const cssScale = Math.max(0.45, Math.min(1.2, cssW / w));
   const fontPx = Math.min(15, Math.max(11, Math.round(11 / Math.max(0.64, cssScale))));
   const placedBoxes = [];

   const tryPlaceLabel = (text, candidates, color, bold) => {
    for (const c of candidates) {
     const box = makeLabelBox(ctx, text, c.x, c.y, fontPx, c.align || "center", bold);
     if (isLabelBoxClear(box, placedBoxes, pointObstacles, rectObstacles, w, h)) {
      if (c.leader) {
       ctx.save();
       ctx.beginPath();
       ctx.moveTo(c.leader.ax, c.leader.ay);
       ctx.lineTo(c.leader.ex, c.leader.ey);
       ctx.lineTo(c.leader.tx, c.leader.ey);
       ctx.lineWidth = 3;
       ctx.strokeStyle = C.routeRim;
       ctx.stroke();
       ctx.lineWidth = 1.4;
       ctx.strokeStyle = C.areaEdge;
       ctx.stroke();
       ctx.restore();
      }
      drawOutlinedText(ctx, text, c.x, c.y, fontPx, color, bold, c.align || "center");
      placedBoxes.push(box);
      return true;
     }
    }
    hiddenLabels++;
    return false;
   };

   // Priority 1: Route stop titles
   if (showStops) {
    // Draw goal first so final destination keeps highest priority at tight widths
    const orderedStops = [...stops].sort((a, b) => (b.goal ? 1 : 0) - (a.goal ? 1 : 0));
    for (const st of orderedStops) {
     if (!st.title) continue;
     const [sx, sy] = project(st.x, st.y);
     const lp = st.labelPos || { dx: 0, dy: -19, align: "center" };
     const cands = [
      { x: sx + lp.dx, y: sy + lp.dy, align: lp.align || "center" },
      { x: sx, y: sy - 20, align: "center" },
      { x: sx + 20, y: sy + 8, align: "left" },
      { x: sx - 20, y: sy - 6, align: "right" },
      { x: sx + 18, y: sy + 22, align: "left" },
      { x: sx - 18, y: sy + 22, align: "right" },
      { x: sx - 28, y: sy - 10, align: "right" },
      { x: sx, y: sy + 28, align: "center" }
     ];
     tryPlaceLabel(st.title, cands, C.textPrimary, false);
    }
   }

   // Priority 2: Short note with leader line
   if (notesActive && state.anno.notes && noteAnchor) {
    const { x: ax, y: ay } = noteAnchor;
    const noteText = ATTUNE_ANNOTATIONS.leaderNote.name;
    const leaderCands = [
     { x: ax + 42, y: ay + 14, align: "left", leader: { ax, ay, ex: ax + 24, ey: ay + 10, tx: ax + 39 } },
     { x: ax + 44, y: ay - 8, align: "left", leader: { ax, ay, ex: ax + 26, ey: ay - 12, tx: ax + 41 } },
     { x: ax + 48, y: ay + 24, align: "left", leader: { ax, ay, ex: ax + 28, ey: ay + 20, tx: ax + 45 } },
     { x: ax - 36, y: ay + 14, align: "right", leader: { ax, ay, ex: ax - 20, ey: ay + 10, tx: ax - 33 } }
    ];
    tryPlaceLabel(noteText, leaderCands, C.textPrimary, true);
   }

   // Priority 3: Annotation text labels (world map only, when Text labels & note is on)
   if (notesActive && state.anno.notes) {
    if (state.anno.area) {
     const [qx, qy] = project(ATTUNE_ANNOTATIONS.questArea.cx, ATTUNE_ANNOTATIONS.questArea.cy);
     tryPlaceLabel(ATTUNE_ANNOTATIONS.questArea.name, [
      { x: qx, y: qy + 4, align: "center" },
      { x: qx, y: qy + 18, align: "center" },
      { x: qx, y: qy - 10, align: "center" }
     ], C.textPrimary, true);
    }
    if (state.anno.danger && dangerScreen) {
     const { sx, sy, sr } = dangerScreen;
     tryPlaceLabel(ATTUNE_ANNOTATIONS.dangerCircle.name, [
      { x: sx, y: sy - sr - 7, align: "center" },
      { x: sx, y: sy + sr + fontPx + 4, align: "center" },
      { x: sx + sr + 8, y: sy + 4, align: "left" },
      { x: sx - sr - 8, y: sy + 4, align: "right" }
     ], C.textPrimary, true);
    }
    if (state.anno.lines) {
     const [dx, dy] = project(ATTUNE_ANNOTATIONS.detourLine.cx, ATTUNE_ANNOTATIONS.detourLine.cy);
     tryPlaceLabel("South detour", [
      { x: dx + 14, y: dy + 14, align: "left" },
      { x: dx + 16, y: dy + 2, align: "left" },
      { x: dx, y: dy + 20, align: "center" }
     ], C.textPrimary, false);
    }
   }

   // Priority 4: Player pin label
   if (pinLabelTask) {
    const { text, x, y, color } = pinLabelTask;
    tryPlaceLabel(text, [
     { x, y: y + 18, align: "center" },
     { x: x + 12, y: y + 4, align: "left" },
     { x: x - 12, y: y + 4, align: "right" },
     { x, y: y - 12, align: "center" }
    ], color, false);
   }
  }

  state.hiddenLabelCount = hiddenLabels;
  const fitNote = $("anno-fit-note");
  if (fitNote) {
   if (hiddenLabels > 0) {
    fitNote.hidden = false;
    fitNote.textContent = hiddenLabels === 1
     ? "1 label hid to stay clear of the route — hover or focus its mark for the tooltip."
     : `${hiddenLabels} labels hid to stay clear of the route — hover or focus marks for tooltips.`;
   } else {
    fitNote.hidden = true;
   }
  }

  // 9. Player arrow (always on top)
  if (state.condition !== "dungeon") {
   drawPlayerArrow(ctx, psx, psy, state.facing);
  } else {
   ctx.fillStyle = "rgba(10,13,18,0.68)";
   ctx.fillRect(0, 0, w, h);
   drawOutlinedText(ctx, "Inside dungeon — no player position", w / 2, h / 2 - 4, 14, C.textPrimary, true);
   drawOutlinedText(ctx, "Route lines and arrow stay hidden until you leave.", w / 2, h / 2 + 16, 12, C.textMuted, false);
  }

  if (state.condition === "continent") {
   ctx.fillStyle = "rgba(10,13,18,0.72)";
   ctx.fillRect(14, h - 54, w - 28, 40);
   ctx.strokeStyle = C.panelEdge;
   ctx.strokeRect(14.5, h - 53.5, w - 29, 39);
   drawOutlinedText(ctx, "Destination is on Eastern Isles — no direction or distance here.", w / 2, h - 29, 12, C.textAccent, true);
  }

  ctx.restore();
 }

 // Interactive world map mark list (for hover + keyboard focus tooltips)
 function getVisibleWorldMarks() {
  if (state.condition === "dungeon") return [];
  const marks = [];
  const notesActive = state.mapNotes;
  const showStops = state.guiding && state.condition !== "continent";

  if (showStops) {
   const stops = state.route.filter(p => p.stop);
   stops.forEach((st, idx) => {
    const num = idx + 1;
    const hasNum = notesActive && state.anno.numbers;
    const hasIcon = notesActive && state.anno.icons && (st.stop === "flight" || st.stop === "landing");
    let name = st.title || `Stop ${num}`;
    let detail = "";
    if (st.stop === "flight") {
     name = hasNum && hasIcon
      ? `Stop ${num} · Flight master`
      : hasIcon
       ? `Flight master · ${st.title}`
       : hasNum
        ? `Stop ${num} · ${st.title}`
        : st.title;
     detail = "Rookery Roost — board flight east across Mistwater Bay.";
    } else if (st.stop === "landing") {
     name = hasNum && hasIcon
      ? `Stop ${num} · Flight master`
      : hasIcon
       ? `Flight master · ${st.title}`
       : hasNum
        ? `Stop ${num} · ${st.title}`
        : st.title;
     detail = "Highcliff Roost — land here and walk south-east over Cinder Ridge.";
    } else {
     name = hasNum ? `Stop ${num} · ${st.title}` : st.title;
     detail = state.host === "Closest Vendor"
      ? "Goal · Repair gear and restock supplies here."
      : state.takingBack
       ? "Goal · Return to where this outdoor trip started."
       : "Final goal · Bring the vault seals to open the gate.";
    }
    marks.push({ id: `stop-${idx}-${st.stop}`, x: st.x, y: st.y, name, detail });
   });
  }

  if (notesActive) {
   if (state.anno.area) {
    const a = ATTUNE_ANNOTATIONS.questArea;
    marks.push({ id: a.id, x: a.cx, y: a.cy, name: a.name, detail: a.detail });
   }
   if (state.anno.danger) {
    const d = ATTUNE_ANNOTATIONS.dangerCircle;
    marks.push({ id: d.id, x: d.cx, y: d.cy, name: d.name, detail: d.detail });
   }
   if (state.anno.lines) {
    const l = ATTUNE_ANNOTATIONS.detourLine;
    marks.push({ id: l.id, x: l.cx, y: l.cy, name: l.name, detail: l.detail });
   }
   if (state.anno.notes) {
    const n = ATTUNE_ANNOTATIONS.leaderNote;
    marks.push({ id: n.id, x: n.ax, y: n.ay, name: n.name, detail: n.detail });
   }
  }
  return marks;
 }

 function showMapTooltip(mark) {
  const stage = $("world-stage");
  const tip = $("map-tooltip");
  if (!stage || !tip || !mark) return;
  $("map-tooltip-name").textContent = mark.name;
  $("map-tooltip-detail").textContent = mark.detail;
  tip.hidden = false;
  state.activeTooltipId = mark.id;

  const sw = stage.clientWidth || 520;
  const sh = stage.clientHeight || 340;
  const tw = tip.offsetWidth || 190;
  const th = tip.offsetHeight || 52;
  const px = mark.x * sw;
  const py = mark.y * sh;

  let left = px + 16;
  if (left + tw > sw - 6) left = px - tw - 16;
  left = Math.max(6, Math.min(sw - tw - 6, left));

  let top = py - th - 12;
  if (top < 6) top = py + 16;
  top = Math.max(6, Math.min(sh - th - 6, top));

  tip.style.left = Math.round(left) + "px";
  tip.style.top = Math.round(top) + "px";
 }

 function hideMapTooltip(force = false) {
  if (!force && state.tooltipPinned) return;
  const tip = $("map-tooltip");
  if (tip) tip.hidden = true;
  state.activeTooltipId = null;
  state.tooltipPinned = false;
 }

 // Reconcile keyboard-focusable mark buttons without dropping active focus during animation frames
 function syncWorldMarkButtons() {
  const wrap = $("world-marks");
  if (!wrap) return;
  const marks = getVisibleWorldMarks();
  const sig = marks.map(m => `${m.id}:${m.x.toFixed(3)}:${m.y.toFixed(3)}:${m.name}:${m.detail}`).join("|");
  if (sig === state.lastMarksSig) return;
  state.lastMarksSig = sig;

  const existing = new Map();
  for (const btn of wrap.querySelectorAll(".map-mark-hit")) {
   existing.set(btn.dataset.markId, btn);
  }
  const keepIds = new Set(marks.map(m => m.id));
  for (const [id, btn] of existing) {
   if (!keepIds.has(id)) btn.remove();
  }

  for (const m of marks) {
   let btn = existing.get(m.id);
   if (!btn) {
    btn = document.createElement("button");
    btn.type = "button";
    btn.className = "map-mark-hit";
    btn.dataset.markId = m.id;
    btn.addEventListener("mouseenter", () => {
     state.tooltipPinned = false;
     showMapTooltip(btn._markData);
    });
    btn.addEventListener("mouseleave", () => {
     if (document.activeElement !== btn) hideMapTooltip(false);
    });
    btn.addEventListener("focus", () => {
     state.tooltipPinned = false;
     showMapTooltip(btn._markData);
    });
    btn.addEventListener("blur", () => hideMapTooltip(true));
    btn.addEventListener("keydown", e => {
     if (e.key === "Escape") {
      hideMapTooltip(true);
      e.preventDefault();
     }
    });
    btn.addEventListener("click", e => {
     e.stopPropagation();
     state.tooltipPinned = true;
     showMapTooltip(btn._markData);
     setStatus(`${btn._markData.name}: ${btn._markData.detail}`);
    });
    wrap.appendChild(btn);
   }
   btn._markData = m;
   btn.style.left = (m.x * 100).toFixed(2) + "%";
   btn.style.top = (m.y * 100).toFixed(2) + "%";
   btn.setAttribute("aria-label", `${m.name}. ${m.detail}`);
  }

  if (state.activeTooltipId) {
   const current = marks.find(m => m.id === state.activeTooltipId);
   if (current) showMapTooltip(current);
   else hideMapTooltip(true);
  }
 }

 // Draw Minimap canvas (round/square clip, rotation on/off, zoom, indoors/outdoors)
 function drawMinimap() {
  const canvas = $("minimap-canvas");
  const ctx = canvas.getContext("2d");
  const size = canvas.width;
  const cx = size / 2, cy = size / 2;
  const radius = size / 2 - 2;
  const viewYards = getViewRadiusYards();
  const pxPerYard = radius / viewYards;

  ctx.clearRect(0, 0, size, size);

  ctx.save();
  ctx.beginPath();
  if (state.mmShape === "round") {
   ctx.arc(cx, cy, radius, 0, TAU);
  } else {
   ctx.rect(2, 2, size - 4, size - 4);
  }
  ctx.clip();

  const cosF = Math.cos(state.facing);
  const sinF = Math.sin(state.facing);
  const project = (wx, wy) => {
   const dxYd = (wx - state.px) * YARDS_PER_UNIT;
   const dyYd = (wy - state.py) * YARDS_PER_UNIT;
   let rx = dxYd, ry = dyYd;
   if (state.mmRotate) {
    rx = dxYd * cosF + dyYd * sinF;
    ry = -dxYd * sinF + dyYd * cosF;
   }
   return [cx + rx * pxPerYard, cy + ry * pxPerYard];
  };

  if (state.condition === "dungeon") {
   ctx.fillStyle = "#12161c";
   ctx.fillRect(0, 0, size, size);
   drawOutlinedText(ctx, "No position", cx, cy + 4, 12, C.textMuted, true);
   ctx.restore();
   return;
  }

  if (state.lttOnly) {
   ctx.fillStyle = C.plainMapBg;
   ctx.fillRect(0, 0, size, size);
  } else {
   drawTerrain(ctx, project);
   // Indoors subtle tint cue
   if (state.mmArea === "indoors") {
    ctx.fillStyle = "rgba(8,12,18,0.34)";
    ctx.fillRect(0, 0, size, size);
   }
  }

  const exclusions = [{ x: cx, y: cy, r: 14 }];
  const stops = state.route.filter(p => p.stop);
  const showStops = state.guiding && state.condition !== "continent";
  if (showStops) {
   for (const st of stops) {
    const [sx, sy] = project(st.x, st.y);
    exclusions.push({ x: sx, y: sy, r: 13 });
   }
  }

  // Minimap annotations: marks and lines clipped at edge; shaded areas & text labels stay on world map
  if (state.mapNotes) {
   if (state.anno.danger) {
    drawDangerCircle(ctx, project, ATTUNE_ANNOTATIONS.dangerCircle, false);
   }
   if (state.anno.lines) {
    const detourPts = ATTUNE_ANNOTATIONS.detourLine.points.map(p => project(p[0], p[1]));
    drawExtraDottedLine(ctx, detourPts, exclusions);
   }
  }

  if (state.minimapLines) {
   const legs = buildRouteLegs();
   for (let i = legs.length - 1; i >= 0; i--) {
    const leg = legs[i];
    const pts = leg.points.map(p => project(p.x, p.y));
    drawRoutePolyline(ctx, pts, {
     isFlight: leg.isFlight,
     isActive: leg.isActive,
     exclusions,
     showSpark: leg.isActive && state.spark
    });
   }
  }

  // Stop marks, Flight master icons, and Numbered stop chips clipped to minimap
  if (showStops) {
   const showFlightIcons = state.mapNotes && state.anno.icons;
   const showNumbers = state.mapNotes && state.anno.numbers;
   stops.forEach((st, idx) => {
    const [sx, sy] = project(st.x, st.y);
    drawStopMark(ctx, sx, sy, st.stop, showFlightIcons);
    if (showNumbers) {
     const off = getStopBadgeOffset(st.stop);
     drawNumberBadge(ctx, sx + off.dx, sy + off.dy, idx + 1);
    }
   });
  }

  // Small note anchor dot on minimap (text label and leader line stay on world map)
  if (state.mapNotes && state.anno.notes) {
   const [ax, ay] = project(ATTUNE_ANNOTATIONS.leaderNote.ax, ATTUNE_ANNOTATIONS.leaderNote.ay);
   drawNoteAnchor(ctx, ax, ay);
  }

  // Player arrow at center
  drawPlayerArrow(ctx, cx, cy, state.mmRotate ? 0 : state.facing);
  ctx.restore();

  // Cardinal North indicator
  const nAngle = state.mmRotate ? -state.facing : 0;
  const nux = Math.sin(nAngle);
  const nuy = -Math.cos(nAngle);
  let nx, ny;
  if (state.mmShape === "round") {
   nx = cx + nux * (radius - 11);
   ny = cy + nuy * (radius - 11);
  } else {
   const nScale = (radius - 11) / Math.max(Math.abs(nux), Math.abs(nuy));
   nx = cx + nux * nScale;
   ny = cy + nuy * nScale;
  }
  ctx.fillStyle = C.panelFill;
  ctx.beginPath();
  ctx.arc(nx, ny, 7.5, 0, TAU);
  ctx.fill();
  ctx.strokeStyle = C.panelEdge;
  ctx.lineWidth = 1;
  ctx.stroke();
  drawOutlinedText(ctx, "N", nx, ny + 3.5, 10, C.textAccent, true);

  // Edge indicator on true bearing of next stop, pointing outward (round & square, rotated or not)
  if (isRouteActive() && state.minimapLines) {
   const next = getCurrentStop();
   const [sx, sy] = project(next.x, next.y);
   const dx = sx - cx, dy = sy - cy;
   const out = state.mmShape === "round"
    ? Math.hypot(dx, dy) > radius - 8
    : (Math.abs(dx) > radius - 8 || Math.abs(dy) > radius - 8);
   if (out) {
    const worldBearing = bearingTo(state.px, state.py, next.x, next.y);
    const screenBearing = state.mmRotate ? normAngle(worldBearing - state.facing) : worldBearing;
    const ux = Math.sin(screenBearing);
    const uy = -Math.cos(screenBearing);
    const edgeR = radius - 10;
    let ex, ey;
    if (state.mmShape === "round") {
     ex = cx + ux * edgeR;
     ey = cy + uy * edgeR;
    } else {
     const scale = edgeR / Math.max(Math.abs(ux), Math.abs(uy));
     ex = cx + ux * scale;
     ey = cy + uy * scale;
    }
    ctx.save();
    ctx.translate(ex, ey);
    ctx.rotate(screenBearing);
    ctx.beginPath();
    ctx.moveTo(0, -6.5);
    ctx.lineTo(5, 4.5);
    ctx.lineTo(0, 2);
    ctx.lineTo(-5, 4.5);
    ctx.closePath();
    ctx.lineWidth = 2.6;
    ctx.strokeStyle = C.routeRim;
    ctx.lineJoin = "miter";
    ctx.stroke();
    ctx.fillStyle = C.routeActive;
    ctx.fill();
    ctx.restore();
   }
  }
 }

 // Compute clean default arrow center inside #scene-wrap (open lane left of minimap on desktop, centered on mobile)
 function getDefaultArrowCenterPx() {
  const sceneRect = $("scene-wrap").getBoundingClientRect();
  const mmRect = $("minimap-dock").getBoundingClientRect();
  const sceneW = sceneRect.width || 640;
  const sceneH = sceneRect.height || 360;
  const mmOverlaid = mmRect.width > 0 && mmRect.top < sceneRect.bottom - 10 && mmRect.bottom > sceneRect.top + 10;
  const clearRight = mmOverlaid ? Math.max(180, mmRect.left - sceneRect.left - 8) : (sceneW - 8);
  const cx = mmOverlaid ? Math.round((8 + clearRight) / 2) : Math.round(sceneW / 2);
  const cy = mmOverlaid ? Math.max(58, Math.round(sceneH * 0.19)) : Math.max(48, Math.round(sceneH * 0.17));
  return { cx, cy, sceneW, sceneH, mmOverlaid, mmRect, sceneRect };
 }

 // Position live arrow and default ghost, guaranteeing >= 8px clearance at 100% size and clamping larger sizes to screen
 function positionLiveArrow() {
  const arrowEl = $("live-arrow");
  const spotEl = $("default-spot");
  const info = getDefaultArrowCenterPx();
  const { cx: defCx, cy: defCy, sceneW, sceneH, mmOverlaid, mmRect, sceneRect } = info;

  spotEl.style.left = defCx + "px";
  spotEl.style.top = defCy + "px";

  if (arrowEl.hidden) return;

  const scale = state.size / 100;
  const baseW = arrowEl.offsetWidth || 180;
  const baseH = arrowEl.offsetHeight || 86;
  const halfW = (baseW * scale) / 2;
  const halfH = (baseH * scale) / 2;

  let x = state.arrowCustomPos ? (state.arrowPos.x / 100) * sceneW : defCx;
  let y = state.arrowCustomPos ? (state.arrowPos.y / 100) * sceneH : defCy;

  const pad = state.size <= 100 ? 8 : 4;

  // At 100% size or smaller, ensure >= 8px gap from minimap and bottom stack (notice + trip box)
  if (!state.arrowCustomPos && state.size <= 100) {
   if (mmOverlaid) {
    const mmLeft = mmRect.left - sceneRect.left;
    const mmBottom = mmRect.bottom - sceneRect.top;
    if (y - halfH < mmBottom + 8 && x + halfW > mmLeft - 8) {
     x = mmLeft - 8 - halfW;
    }
   }
   const stackRect = $("stage-stack").getBoundingClientRect();
   if (stackRect.height > 0) {
    const stackTop = stackRect.top - sceneRect.top;
    const stackRight = stackRect.right - sceneRect.left;
    if (x - halfW < stackRight + 8 && y + halfH > stackTop - 8) {
     y = stackTop - 8 - halfH;
    }
   }
  }

  // Clamp arrow cleanly inside the game scene at every size
  if (halfW * 2 <= sceneW - pad * 2) {
   x = Math.max(pad + halfW, Math.min(sceneW - pad - halfW, x));
  } else {
   x = sceneW / 2;
  }
  if (halfH * 2 <= sceneH - pad * 2) {
   y = Math.max(pad + halfH, Math.min(sceneH - pad - halfH, y));
  } else {
   y = sceneH / 2;
  }

  arrowEl.style.left = Math.round(x) + "px";
  arrowEl.style.top = Math.round(y) + "px";
 }

 // Update Live Arrow DOM + Canvas
 function updateLiveArrow(provider) {
  const arrowEl = $("live-arrow");
  const canvas = $("live-arrow-canvas");
  const ctx = canvas.getContext("2d");

  const alpha = state.opacity / 100;
  const textAlpha = Math.max(0.75, 0.55 + 0.45 * alpha);

  arrowEl.hidden = !provider.showLttArrow;
  arrowEl.dataset.look = state.look;
  arrowEl.dataset.locked = String(state.locked);
  arrowEl.tabIndex = state.locked ? -1 : 0;
  arrowEl.style.setProperty("--arrow-scale", (state.size / 100).toFixed(2));
  arrowEl.style.setProperty("--arrow-alpha", alpha.toFixed(2));
  arrowEl.style.setProperty("--arrow-text-alpha", textAlpha.toFixed(2));
  $("arrow-move-hint").hidden = state.locked;
  $("default-spot").hidden = state.locked;

  if (arrowEl.hidden) {
   positionLiveArrow();
   return;
  }

  const isArrived = state.condition === "arrived";
  const isContinent = state.condition === "continent";
  const bucket = directionBucket(state.displayRelAngle, isArrived, isContinent);
  const stop = getCurrentStop();
  const legType = getCurrentLegType();
  const yards = getRemainingYards();

  // Resize canvas cleanly by look
  const targetW = state.look === "c" ? 44 : 68;
  const targetH = state.look === "c" ? 44 : 58;
  if (canvas.width !== targetW || canvas.height !== targetH) {
   canvas.width = targetW;
   canvas.height = targetH;
  }

  drawArrowGraphic(ctx, targetW, targetH, state.look, state.displayRelAngle, bucket);

  if (isArrived) {
   $("arrow-title").textContent = stop.title || "Destination";
   $("arrow-meta").textContent = "Arrived";
   $("arrow-meta").style.color = C.arrowArrived;
   arrowEl.style.setProperty("--arrow-stripe", `rgba(130,229,172,${alpha.toFixed(2)})`);
  } else if (isContinent) {
   $("arrow-title").textContent = "Eastern Isles";
   $("arrow-meta").textContent = "Other continent · no direction";
   $("arrow-meta").style.color = C.textMuted;
   arrowEl.style.setProperty("--arrow-stripe", `rgba(194,189,179,${alpha.toFixed(2)})`);
  } else {
   const mode = state.takingBack ? "Return" : (legType === "flight" ? "Flight" : "Walk");
   $("arrow-title").textContent = bucket === "behind" ? "Turn around · " + (stop.title || "Next stop") : (stop.title || "Next stop");
   $("arrow-meta").textContent = `${mode} · ${yards} yd`;
   $("arrow-meta").style.color = legType === "flight" ? C.routeFlight : C.textAccent;
   arrowEl.style.setProperty("--arrow-stripe", `rgba(242,191,89,${alpha.toFixed(2)})`);
  }

  positionLiveArrow();
 }

 // Sync all UI readouts, notices, and controls
 function syncUI() {
  // Defensive fallback if Classic Era is active and providerPref was game
  if (state.client === "era" && state.providerPref === "game") {
   state.providerPref = "auto";
  }

  const provider = resolveProvider();
  const reduced = isReducedMotion();

  // Client buttons & caption (no API names)
  for (const b of all("[data-client]")) {
   b.setAttribute("aria-pressed", String(b.dataset.client === state.client));
  }
  $("client-cap").textContent = state.client === "era"
   ? "Classic Era · No game waypoint · Minimap range from zoom table"
   : "WoW Forever · Shared game waypoint · Live minimap range";
  $("marker-occlude-wrap").hidden = state.client !== "forever";
  $("marker-occluded").checked = state.markerOccluded;

  // Game waypoint & marker-rule availability in settings on Classic Era vs WoW Forever
  const gameOpt = $("opt-provider-game");
  const markerRuleSel = $("set-marker-rule");
  const markerRuleRow = $("marker-rule-row");
  if (state.client === "era") {
   gameOpt.disabled = true;
   gameOpt.textContent = "Game waypoint (not on Classic Era)";
   $("provider-help").textContent = "Automatic tries TomTom, WaypointUI, and then the LTT arrow. Game waypoint is unavailable on Classic Era.";
   markerRuleSel.disabled = true;
   markerRuleRow.classList.add("is-disabled");
   $("marker-rule-help").textContent = "Unavailable on Classic Era — Classic Era has no game marker.";
  } else {
   gameOpt.disabled = false;
   gameOpt.textContent = "Game waypoint";
   $("provider-help").textContent = "Automatic tries TomTom, WaypointUI, the game waypoint, and then the LTT arrow.";
   markerRuleSel.disabled = false;
   markerRuleRow.classList.remove("is-disabled");
   $("marker-rule-help").textContent = "Hide the LTT arrow while WoW Forever’s world marker can be seen, or show both together.";
  }
  markerRuleSel.value = state.whenGameMarker;

  // Look cards
  for (const b of all(".look-card")) {
   b.setAttribute("aria-pressed", String(b.dataset.look === state.look));
  }
  $("selected-look-name").textContent = LOOK_NAMES[state.look];

  // Backdrop & minimap shape (plain words, no API names)
  $("game-stage").dataset.backdrop = state.backdrop;
  $("minimap-dock").dataset.shape = state.mmShape;
  for (const b of all("[data-mm-shape]")) {
   b.setAttribute("aria-pressed", String(b.dataset.mmShape === state.mmShape));
  }
  const areaTag = state.mmArea === "indoors" ? "Indoors" : "Outdoors";
  $("minimap-cap").textContent = `${state.mmShape === "round" ? "Round" : "Square"} · ${getViewRadiusYards()} yd · ${areaTag}`;

  // Playback buttons
  $("btn-walk").disabled = state.walking || state.condition === "dungeon" || state.condition === "continent" || state.condition === "arrived" || state.condition === "player-wp" || !state.guiding;
  $("btn-pause").disabled = !state.walking;
  $("btn-toggle-guide").textContent = state.guiding ? "Stop guidance" : "Start guidance";

  // Take me back button visibility
  const backBtn = $("btn-back");
  backBtn.hidden = !state.takeBackEnabled;
  backBtn.disabled = !state.takingBack && state.trail.length < 2;
  backBtn.textContent = state.takingBack
   ? "Back to Attune trip"
   : `Take me back (${state.trail.length} pts)`;

  // Facing readout
  const deg = Math.round(((state.facing * 180 / Math.PI) % 360 + 360) % 360);
  const dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
  const compass = dirs[Math.round(deg / 45) % 8];
  $("facing-readout").textContent = `Facing ${compass} · ${deg}°`;

  // Trip HUD
  $("trip-host").textContent = state.takingBack ? `${state.host} · Take me back` : state.host;
  const stop = getCurrentStop();
  const legNum = state.route[Math.min(state.nextIdx, state.route.length - 1)]?.legNum || 1;
  const maxLeg = state.route[state.route.length - 1]?.legNum || 1;
  const legMode = getCurrentLegType() === "flight" ? "Fly to" : "Walk to";
  $("trip-leg").textContent = !state.guiding
   ? "Guidance stopped"
   : state.condition === "arrived"
    ? `Arrived at ${stop.title}`
    : state.condition === "dungeon"
     ? "Paused in dungeon — waiting for outdoor position"
     : state.condition === "continent"
      ? "Goal on Eastern Isles (another continent)"
      : state.condition === "player-wp"
       ? "Paused — player waypoint is active"
       : state.takingBack
        ? `Return path · ${getRemainingYards()} yd left`
        : `Leg ${legNum} of ${maxLeg} · ${legMode} ${stop.title}`;

  // Stage notice for special conditions
  const notice = $("stage-notice");
  if (state.condition === "dungeon") {
   notice.hidden = false;
   notice.textContent = "Dungeon entered: no player position. Arrow and lines hide at once and resume outside.";
  } else if (state.condition === "continent") {
   notice.hidden = false;
   notice.textContent = "Destination is on another continent. No direction or distance is shown.";
  } else if (state.condition === "conflict") {
   notice.hidden = false;
   notice.textContent = "Closest Vendor asked to guide, but Attune Endgame stays active. No silent takeover.";
  } else if (state.condition === "player-wp") {
   notice.hidden = false;
   notice.textContent = state.client === "forever"
    ? "Player set a manual waypoint. That waypoint wins and LTT will never clear it."
    : "Player set a manual map pin. LTT steps aside and leaves it untouched.";
  } else if (state.condition === "arrived") {
   notice.hidden = false;
   notice.textContent = state.client === "forever"
    ? `Arrived at ${stop.title}. Guidance has ended and your saved waypoint is back.`
    : `Arrived at ${stop.title}. Guidance has ended.`;
  } else {
   notice.hidden = true;
  }

  // Waypoint slot box
  $("slot-host").textContent = !state.guiding
   ? "None"
   : state.condition === "arrived"
    ? `${state.host} (arrived)`
    : state.condition === "dungeon"
     ? `${state.host} (paused in dungeon)`
     : state.condition === "player-wp"
      ? "Paused (player waypoint)"
      : state.condition === "conflict"
       ? `${state.host} (Closest Vendor asking)`
       : state.host;
  $("slot-provider").textContent = provider.label;
  if (state.client === "era") {
   $("slot-saved").textContent = "No game waypoint slot on Classic Era";
  } else if (state.condition === "player-wp") {
   $("slot-saved").textContent = "Player owns slot (manual pin)";
  } else if (!state.guiding || state.condition === "arrived") {
   $("slot-saved").textContent = `Restored: ${state.savedPlayerPin.title} · Quest: ${state.savedQuest}`;
  } else if (state.condition === "continent" || !provider.holdsGameSlot) {
   $("slot-saved").textContent = `Untouched: ${state.savedPlayerPin.title} · Quest: ${state.savedQuest}`;
  } else {
   $("slot-saved").textContent = `Saved: ${state.savedPlayerPin.title} · Quest: ${state.savedQuest}`;
  }
  $("slot-note").textContent = provider.reason;
  $("slot-handoff").hidden = state.condition !== "conflict";

  // Settings form sync
  $("state-select").value = state.condition;
  $("backdrop-select").value = state.backdrop;
  $("sim-reduced-motion").checked = state.simReducedMotion;
  $("set-provider").value = state.providerPref;
  $("sim-tomtom").checked = state.hasTomTom;
  $("sim-waypointui").checked = state.hasWaypointUI;
  $("set-show-arrow").checked = state.showArrow;
  $("set-world-lines").checked = state.worldLines;
  $("set-minimap-lines").checked = state.minimapLines;
  $("set-map-notes").checked = state.mapNotes;
  $("map-ltt-only").checked = state.lttOnly;

  // "What an addon can draw" panel sync
  $("anno-panel").classList.toggle("is-off", !state.mapNotes);
  $("anno-disabled-note").hidden = state.mapNotes;
  for (const key of Object.keys(DEFAULT_ANNO)) {
   const cb = $("anno-" + key);
   if (cb) {
    cb.checked = state.anno[key];
    cb.disabled = !state.mapNotes;
   }
  }
  $("btn-anno-all").disabled = !state.mapNotes;
  $("btn-anno-none").disabled = !state.mapNotes;

  $("set-spark").checked = state.spark && !reduced;
  $("set-spark").disabled = reduced;
  $("spark-help").textContent = reduced
   ? "Forced off while Reduce motion is active."
   : "Move a bright spark along the current leg. Stays off when motion is reduced.";
  $("set-take-back").checked = state.takeBackEnabled;
  $("set-size").value = state.size;
  $("set-size-num").value = state.size;
  $("set-opacity").value = state.opacity;
  $("set-opacity-num").value = state.opacity;
  $("set-locked").checked = state.locked;
  $("set-move").textContent = state.locked ? "Move" : "Done moving";
  $("btn-quick-move").textContent = state.locked ? "Unlock and move arrow" : "Lock arrow";
  $("set-sample").textContent = state.sampleMode ? "Hide sample" : "Show sample";

  // Update-rate pill in plain words (never claims "hidden" while arrow or marker is visible)
  const trackingActive = isRouteActive() && (provider.showLttArrow || provider.showGameMarker || state.worldLines || state.minimapLines);
  const movingNow = state.walking || performance.now() < state.activityBoostUntil;
  let rateText;
  if (trackingActive) {
   if (reduced) {
    rateText = movingNow ? "Updates: stepped while moving" : "Updates: slow while still";
   } else {
    rateText = movingNow ? "Updates: smooth while moving" : "Updates: slow while still";
   }
  } else if (!state.guiding) {
   rateText = "Updates: off (stopped)";
  } else if (state.condition === "arrived") {
   rateText = provider.showLttArrow ? "Updates: paused (arrived)" : "Updates: off (arrived)";
  } else if (state.condition === "continent") {
   rateText = provider.showLttArrow ? "Updates: paused (other continent)" : "Updates: off (other continent)";
  } else if (state.condition === "player-wp") {
   rateText = provider.showGameMarker ? "Updates: paused (player waypoint)" : "Updates: off (paused)";
  } else {
   rateText = "Updates: off (hidden)";
  }
  $("loop-rate").textContent = rateText;

  updateLiveArrow(provider);
  drawScene(provider);
  drawWorldMap(provider);
  syncWorldMarkButtons();
  drawMinimap();
 }

 function setStatus(msg) {
  $("live-status").textContent = msg;
 }

 function pokeMotion() {
  state.activityBoostUntil = performance.now() + 700;
 }

 function recordBreadcrumb() {
  if (!state.takeBackEnabled || state.takingBack || state.condition !== "active") return;
  if (getCurrentLegType() === "flight") return; // outdoor walking path only
  const last = state.trail[state.trail.length - 1];
  if (!last || distUnits(last.x, last.y, state.px, state.py) >= 0.032) {
   state.trail.push({ x: state.px, y: state.py });
   if (state.trail.length > 40) state.trail.shift();
  }
 }

 function advancePlayer(dt) {
  if (!state.walking || !state.guiding || state.condition !== "active") return;
  const target = getNextPoint();
  const d = distUnits(state.px, state.py, target.x, target.y);
  const speed = getCurrentLegType() === "flight" ? 0.14 : 0.085; // world units/sec

  if (d <= 0.024) {
   state.px = target.x;
   state.py = target.y;
   if (state.nextIdx >= state.route.length - 1) {
    state.walking = false;
    state.condition = "arrived";
    state.slotState = "restored";
    setStatus(state.client === "forever"
     ? `Arrived at ${target.title}. Saved player waypoint and tracked quest restored.`
     : `Arrived at ${target.title}.`);
    syncUI();
    return;
   }
   state.nextIdx++;
   const nextLeg = getCurrentLegType();
   if (target.stop === "flight") {
    setStatus("Boarded flight at Rookery Flight Master. Flying across Mistwater Bay.");
   } else if (target.stop === "landing") {
    setStatus("Landed at Highcliff Roost. Walking to Sunken Vault Gate.");
   } else if (nextLeg === "walk") {
    recordBreadcrumb();
   }
   return;
  }

  const b = bearingTo(state.px, state.py, target.x, target.y);
  const turnDiff = normAngle(b - state.facing);
  state.facing = normAngle(state.facing + turnDiff * Math.min(1, dt * 6));
  const step = Math.min(d, speed * dt);
  state.px += Math.sin(b) * step;
  state.py -= Math.cos(b) * step;
  recordBreadcrumb();
 }

 function updateArrowAngle(dt) {
  if (!state.guiding || state.condition === "arrived" || state.condition === "continent") {
   state.displayRelAngle = 0;
   return;
  }
  const target = getNextPoint();
  const b = bearingTo(state.px, state.py, target.x, target.y);
  const desired = normAngle(b - state.facing);
  const diff = normAngle(desired - state.displayRelAngle);
  if (isReducedMotion()) {
   const step = Math.PI / 12; // 15 deg steps
   state.displayRelAngle = Math.round(desired / step) * step;
  } else {
   state.displayRelAngle = normAngle(state.displayRelAngle + diff * Math.min(1, dt * 11));
  }
 }

 // Shared animation loop: smooth while moving/turning or sparking; slow while still; off when hidden
 function tick(now) {
  const dt = Math.min(0.1, (now - state.lastFrame) / 1000);
  state.lastFrame = now;

  const provider = resolveProvider();
  const anythingShown = isRouteActive() && (provider.showLttArrow || provider.showGameMarker || state.worldLines || state.minimapLines);
  const movingNow = state.walking || now < state.activityBoostUntil;
  const reduced = isReducedMotion();

  if (anythingShown) {
   if (reduced) {
    state.stepAccum += dt;
    if (state.stepAccum >= (movingNow ? 0.32 : 1.0)) {
     advancePlayer(state.stepAccum);
     updateArrowAngle(state.stepAccum);
     state.stepAccum = 0;
     syncUI();
    }
   } else if (movingNow || (state.spark && (state.worldLines || state.minimapLines))) {
    advancePlayer(dt);
    updateArrowAngle(dt);
    if (state.spark && (state.worldLines || state.minimapLines)) state.sparkTime += dt;
    syncUI();
   } else {
    state.idleAccum += dt;
    if (state.idleAccum >= 0.5) {
     state.idleAccum = 0;
     updateArrowAngle(0.5);
     syncUI();
    }
   }
  }

  requestAnimationFrame(tick);
 }

 // Restart trip cleanly
 function restartTrip(keepSettings = true) {
  state.host = "Attune Endgame";
  state.route = ATTUNE_ROUTE;
  state.takingBack = false;
  state.trail = [{ x: ATTUNE_ROUTE[0].x, y: ATTUNE_ROUTE[0].y }];
  state.px = ATTUNE_ROUTE[0].x;
  state.py = ATTUNE_ROUTE[0].y;
  state.nextIdx = 1;
  state.facing = bearingTo(state.px, state.py, state.route[1].x, state.route[1].y);
  state.displayRelAngle = 0;
  state.walking = false;
  state.guiding = true;
  state.condition = "active";
  state.slotState = "held";
  state.conflictRequested = false;

  if (!keepSettings) {
   state.client = "era";
   state.backdrop = "dusk";
   state.simReducedMotion = false;
   state.look = "a";
   state.mmShape = "round";
   state.mmRotate = false;
   state.mmZoom = 2;
   state.mmArea = "outdoors";
   state.markerOccluded = false;
   state.providerPref = "auto";
   state.whenGameMarker = "hide";
   state.hasTomTom = false;
   state.hasWaypointUI = false;
   state.showArrow = true;
   state.worldLines = true;
   state.minimapLines = true;
   state.mapNotes = true;
   state.lttOnly = false;
   state.anno = { ...DEFAULT_ANNO };
   hideMapTooltip(true);
   state.spark = true;
   state.takeBackEnabled = false;
   state.size = 100;
   state.opacity = 100;
   state.locked = true;
   state.arrowPos = { ...DEFAULT_ARROW_POS };
   state.arrowCustomPos = false;
   state.sampleMode = false;
   $("mm-rotate").checked = false;
   $("mm-zoom").value = "2";
   $("mm-area").value = "outdoors";
  }
  pokeMotion();
  renderDesignPreviews();
  syncUI();
 }

 function seedArrowPosFromRendered() {
  const sceneRect = $("scene-wrap").getBoundingClientRect();
  const arrowRect = $("live-arrow").getBoundingClientRect();
  if (sceneRect.width > 0 && sceneRect.height > 0 && arrowRect.width > 0) {
   const cx = (arrowRect.left + arrowRect.width / 2) - sceneRect.left;
   const cy = (arrowRect.top + arrowRect.height / 2) - sceneRect.top;
   state.arrowPos.x = Math.round((cx / sceneRect.width) * 100);
   state.arrowPos.y = Math.round((cy / sceneRect.height) * 100);
  }
 }

 function revealArrowOnForever() {
  if (state.client !== "forever") return false;
  if (state.whenGameMarker === "both" && state.showArrow) return false;
  let turnedOn = false;
  if (!state.markerOccluded) {
   state.markerOccluded = true;
   turnedOn = true;
  }
  if (!state.showArrow) {
   state.showArrow = true;
   turnedOn = true;
  }
  return turnedOn;
 }

 function toggleMoveMode() {
  state.locked = !state.locked;
  if (!state.locked) {
   if (!state.arrowCustomPos) seedArrowPosFromRendered();
   state.savedArrowPosBeforeMove = { ...state.arrowPos };
   state.savedArrowCustomBeforeMove = state.arrowCustomPos;
   if (!resolveProvider().showLttArrow) {
    if (state.client === "forever" && (state.providerPref === "auto" || state.providerPref === "game") && !state.hasTomTom && !state.hasWaypointUI) {
     state.markerOccluded = true;
     state.showArrow = true;
     setStatus("Turned on Hide game marker and unlocked the LTT arrow. Drag or use arrow keys to move.");
    } else {
     state.providerPref = "ltt";
     state.showArrow = true;
     setStatus("Switched to LTT arrow and unlocked it. Drag or use arrow keys to move.");
    }
   } else {
    setStatus("Arrow unlocked. Drag it or use arrow keys. Press Enter to lock or Escape to cancel.");
   }
  } else {
   state.savedArrowPosBeforeMove = null;
   setStatus("Arrow locked. Clicks now pass through to the game world.");
  }
  syncUI();
  if (!state.locked) $("live-arrow").focus();
 }

 // Event wiring
 for (const b of all("[data-client]")) {
  b.addEventListener("click", () => {
   state.client = b.dataset.client;
   if (state.client === "era") {
    let msg = "Switched to Classic Era. No game waypoint slot; minimap uses the Era zoom table.";
    if (state.providerPref === "game") {
     state.providerPref = "auto";
     msg = "Switched to Classic Era. Game waypoint is unavailable on Era, so Who shows the way fell back to Automatic.";
    }
    setStatus(msg);
   } else {
    setStatus("Switched to WoW Forever. Game waypoint slot and world marker are available.");
   }
   syncUI();
  });
 }

 $("state-select").addEventListener("change", e => {
  state.condition = e.target.value;
  if (state.condition === "arrived") {
   state.walking = false;
   const last = state.route[state.route.length - 1];
   state.px = last.x;
   state.py = last.y;
   state.nextIdx = state.route.length - 1;
   state.slotState = "restored";
  } else if (state.condition === "active") {
   if (state.nextIdx >= state.route.length - 1 && distUnits(state.px, state.py, state.route[state.route.length - 1].x, state.route[state.route.length - 1].y) < 0.03) {
    restartTrip(true);
    return;
   }
   state.guiding = true;
   state.slotState = "held";
  } else if (state.condition === "player-wp") {
   state.walking = false;
   state.slotState = "player-wins";
  } else if (state.condition === "conflict") {
   state.guiding = true;
  } else {
   state.walking = false;
  }
  pokeMotion();
  syncUI();
 });

 $("backdrop-select").addEventListener("change", e => {
  state.backdrop = e.target.value;
  renderDesignPreviews();
  syncUI();
 });

 $("sim-reduced-motion").addEventListener("change", e => {
  state.simReducedMotion = e.target.checked;
  setStatus(isReducedMotion()
   ? "Reduced motion on: spark stays off and movement steps cleanly."
   : "Reduced motion off: smooth turns and optional spark enabled.");
  syncUI();
 });

 osReducedMotion.addEventListener("change", () => syncUI());

 $("marker-occluded").addEventListener("change", e => {
  state.markerOccluded = e.target.checked;
  setStatus(state.markerOccluded
   ? "Game marker cannot be seen. LTT shows its arrow automatically."
   : state.whenGameMarker === "both"
    ? "Game marker is visible again. Both the game marker and LTT arrow stay shown."
    : "Game marker is visible again. LTT arrow hides while the marker can be seen.");
  syncUI();
 });

 $("reset-all").addEventListener("click", () => {
  restartTrip(false);
  setStatus("Simulation reset to defaults.");
 });

 // Playback & angle controls
 $("btn-walk").addEventListener("click", () => {
  if (!state.guiding || state.condition !== "active") {
   state.guiding = true;
   state.condition = "active";
  }
  state.walking = true;
  pokeMotion();
  setStatus("Walking along the route. Arrow, world map, and minimap update together.");
  syncUI();
 });

 $("btn-pause").addEventListener("click", () => {
  state.walking = false;
  setStatus("Paused. Updates slow down while you stand still.");
  syncUI();
 });

 $("btn-turn-left").addEventListener("click", () => {
  state.facing = normAngle(state.facing - Math.PI / 12);
  pokeMotion();
  syncUI();
 });

 $("btn-turn-right").addEventListener("click", () => {
  state.facing = normAngle(state.facing + Math.PI / 12);
  pokeMotion();
  syncUI();
 });

 $("btn-face").addEventListener("click", () => {
  const next = getNextPoint();
  state.facing = bearingTo(state.px, state.py, next.x, next.y);
  pokeMotion();
  syncUI();
 });

 $("btn-restart").addEventListener("click", () => {
  restartTrip(true);
  setStatus("Restarted the Attune Endgame trip from Westvale Outpost.");
 });

 // Quick angle buttons
 for (const b of all("[data-angle]")) {
  b.addEventListener("click", () => {
   const kind = b.dataset.angle;
   const revealed = revealArrowOnForever();
   const revealNote = revealed ? " Turned on Hide game marker so the LTT arrow is visible on WoW Forever." : "";
   if (kind === "arrived") {
    state.guiding = true;
    state.condition = "arrived";
    state.walking = false;
    const last = state.route[state.route.length - 1];
    state.px = last.x;
    state.py = last.y;
    state.nextIdx = state.route.length - 1;
    state.slotState = "restored";
    setStatus("Showing Arrived state." + revealNote);
   } else {
    if (state.condition === "arrived" || !state.guiding) {
     restartTrip(true);
    } else {
     state.condition = "active";
    }
    const next = getNextPoint();
    const targetB = bearingTo(state.px, state.py, next.x, next.y);
    const offset = kind === "ahead" ? 0 : (kind === "side" ? -Math.PI / 2 : Math.PI);
    state.facing = normAngle(targetB + offset);
    state.displayRelAngle = normAngle(targetB - state.facing);
    pokeMotion();
    setStatus(`Turned character so the next point is ${kind === "side" ? "to the side" : kind}.` + revealNote);
   }
   syncUI();
  });
 }

 // Take me back button
 $("btn-back").addEventListener("click", () => {
  if (state.takingBack) {
   restartTrip(true);
   setStatus("Returned to the Attune Endgame route.");
   return;
  }
  if (state.trail.length < 2) return;
  const rev = [...state.trail].reverse().map((pt, idx, arr) => ({
   x: pt.x,
   y: pt.y,
   legType: "walk",
   legNum: 1,
   title: idx === arr.length - 1 ? "Starting spot" : undefined,
   stop: idx === arr.length - 1 ? "goal" : undefined,
   labelPos: idx === arr.length - 1 ? { dx: 0, dy: 20, align: "center" } : undefined,
   goal: idx === arr.length - 1
  }));
  state.takingBack = true;
  state.route = rev;
  state.nextIdx = 1;
  state.condition = "active";
  state.guiding = true;
  state.walking = false;
  const next = getNextPoint();
  state.facing = bearingTo(state.px, state.py, next.x, next.y);
  pokeMotion();
  setStatus("Take me back started: following your recorded outdoor path in reverse.");
  syncUI();
 });

 // Minimap controls
 for (const b of all("[data-mm-shape]")) {
  b.addEventListener("click", () => {
   state.mmShape = b.dataset.mmShape;
   syncUI();
  });
 }
 $("mm-rotate").addEventListener("change", e => {
  state.mmRotate = e.target.checked;
  syncUI();
 });
 $("mm-zoom").addEventListener("change", e => {
  state.mmZoom = Number(e.target.value);
  syncUI();
 });
 $("mm-area").addEventListener("change", e => {
  state.mmArea = e.target.value;
  syncUI();
 });

 // World map click moves player to clicked coordinates
 $("world-canvas").addEventListener("click", e => {
  hideMapTooltip(true);
  if (state.condition === "dungeon") {
   setStatus("Inside a dungeon — leave the dungeon condition to place the player outdoors.");
   return;
  }
  const rect = e.target.getBoundingClientRect();
  const wx = Math.max(0.05, Math.min(0.95, (e.clientX - rect.left) / rect.width));
  const wy = Math.max(0.05, Math.min(0.95, (e.clientY - rect.top) / rect.height));
  state.px = wx;
  state.py = wy;
  recordBreadcrumb();
  if (state.condition === "arrived") {
   state.condition = "active";
   state.nextIdx = Math.max(1, state.route.length - 1);
  }
  pokeMotion();
  setStatus("Moved player on the world map. Arrow and minimap updated.");
  syncUI();
 });

 // "Show only what LTT draws" checkbox
 $("map-ltt-only").addEventListener("change", e => {
  state.lttOnly = e.target.checked;
  setStatus(state.lttOnly
   ? "Showing only what LTT draws over a plain flat background."
   : "Showing the sample map art with LTT drawings over it.");
  syncUI();
 });

 // "What an addon can draw" panel checkboxes + All / None
 for (const key of Object.keys(DEFAULT_ANNO)) {
  const cb = $("anno-" + key);
  if (cb) {
   cb.addEventListener("change", e => {
    state.anno[key] = e.target.checked;
    syncUI();
   });
  }
 }
 $("btn-anno-all").addEventListener("click", () => {
  for (const key of Object.keys(DEFAULT_ANNO)) state.anno[key] = true;
  setStatus("Showing all six addon map drawing kinds.");
  syncUI();
 });
 $("btn-anno-none").addEventListener("click", () => {
  for (const key of Object.keys(DEFAULT_ANNO)) state.anno[key] = false;
  hideMapTooltip(true);
  setStatus("Hid all addon map drawings. LTT route lines and stops remain.");
  syncUI();
 });

 // Click-through check on simulated game scene
 $("scene-canvas").addEventListener("click", e => {
  const rect = $("scene-wrap").getBoundingClientRect();
  const x = e.clientX - rect.left;
  const y = e.clientY - rect.top;
  const ping = $("click-ping");
  ping.style.left = x + "px";
  ping.style.top = y + "px";
  ping.hidden = false;
  clearTimeout(state.pingTimer);
  state.pingTimer = setTimeout(() => { ping.hidden = true; }, 950);
  setStatus("Click hit the game world (locked arrow lets clicks pass right through).");
 });

 // Map action buttons
 $("btn-player-wp").addEventListener("click", () => {
  state.condition = "player-wp";
  state.walking = false;
  state.slotState = "player-wins";
  setStatus("Player set a manual waypoint. Player waypoint wins; LTT does not clear it.");
  syncUI();
 });

 $("btn-other-addon").addEventListener("click", () => {
  state.condition = "conflict";
  state.guiding = true;
  state.walking = false;
  setStatus("Closest Vendor requested guidance, but Attune Endgame keeps control until you switch.");
  syncUI();
 });

 $("btn-keep-host").addEventListener("click", () => {
  state.condition = "active";
  setStatus("Kept Attune Endgame as the active guide.");
  syncUI();
 });

 $("btn-switch-host").addEventListener("click", () => {
  state.host = "Closest Vendor";
  state.route = VENDOR_ROUTE;
  state.takingBack = false;
  state.px = VENDOR_ROUTE[0].x;
  state.py = VENDOR_ROUTE[0].y;
  state.nextIdx = 1;
  state.condition = "active";
  state.guiding = true;
  state.facing = bearingTo(state.px, state.py, state.route[1].x, state.route[1].y);
  pokeMotion();
  setStatus("Handed off guidance to Closest Vendor.");
  syncUI();
 });

 $("btn-toggle-guide").addEventListener("click", () => {
  state.guiding = !state.guiding;
  state.walking = false;
  if (!state.guiding) {
   state.slotState = "restored";
   setStatus(state.client === "forever"
    ? "Guidance stopped. Restored South Pier and tracked quest Supply Run."
    : "Guidance stopped.");
  } else {
   state.condition = "active";
   state.slotState = "held";
   setStatus("Guidance resumed.");
  }
  syncUI();
 });

 // Arrow Look A / B / C selector
 for (const card of all(".look-card")) {
  card.addEventListener("click", () => {
   state.look = card.dataset.look;
   const revealed = revealArrowOnForever();
   const revealNote = revealed ? " Turned on Hide game marker so the LTT arrow is visible on WoW Forever." : "";
   renderDesignPreviews();
   setStatus(`Switched arrow look to ${LOOK_NAMES[state.look]}.` + revealNote);
   syncUI();
  });
 }

 $("btn-quick-move").addEventListener("click", toggleMoveMode);
 $("btn-quick-reset-pos").addEventListener("click", () => {
  state.arrowPos = { ...DEFAULT_ARROW_POS };
  state.arrowCustomPos = false;
  setStatus("Arrow returned to its default place.");
  syncUI();
 });

 // Arrow dragging (pointer + keyboard) when unlocked
 const arrowEl = $("live-arrow");
 arrowEl.addEventListener("pointerdown", e => {
  if (state.locked || e.button !== 0) return;
  e.preventDefault();
  arrowEl.setPointerCapture(e.pointerId);
  if (!state.arrowCustomPos) seedArrowPosFromRendered();
  state.arrowCustomPos = true;
  const stageRect = $("scene-wrap").getBoundingClientRect();
  const startX = e.clientX, startY = e.clientY;
  const orig = { ...state.arrowPos };

  const onMove = mv => {
   if (!arrowEl.hasPointerCapture(mv.pointerId)) return;
   const dxPct = ((mv.clientX - startX) / stageRect.width) * 100;
   const dyPct = ((mv.clientY - startY) / stageRect.height) * 100;
   state.arrowPos.x = Math.max(8, Math.min(92, Math.round(orig.x + dxPct)));
   state.arrowPos.y = Math.max(10, Math.min(90, Math.round(orig.y + dyPct)));
   positionLiveArrow();
  };
  const onUp = () => {
   arrowEl.removeEventListener("pointermove", onMove);
   arrowEl.removeEventListener("pointerup", onUp);
   setStatus(`Moved arrow to ${state.arrowPos.x}% × ${state.arrowPos.y}%. Lock position when done.`);
  };
  arrowEl.addEventListener("pointermove", onMove);
  arrowEl.addEventListener("pointerup", onUp);
 });

 arrowEl.addEventListener("keydown", e => {
  if (state.locked) return;
  const step = e.shiftKey ? 5 : 2;
  if (e.key === "ArrowLeft" || e.key === "ArrowRight" || e.key === "ArrowUp" || e.key === "ArrowDown") {
   if (!state.arrowCustomPos) seedArrowPosFromRendered();
   state.arrowCustomPos = true;
  }
  if (e.key === "ArrowLeft") { state.arrowPos.x = Math.max(8, state.arrowPos.x - step); e.preventDefault(); }
  else if (e.key === "ArrowRight") { state.arrowPos.x = Math.min(92, state.arrowPos.x + step); e.preventDefault(); }
  else if (e.key === "ArrowUp") { state.arrowPos.y = Math.max(10, state.arrowPos.y - step); e.preventDefault(); }
  else if (e.key === "ArrowDown") { state.arrowPos.y = Math.min(90, state.arrowPos.y + step); e.preventDefault(); }
  else if (e.key === "Enter") { state.locked = true; state.savedArrowPosBeforeMove = null; setStatus("Arrow position saved and locked."); e.preventDefault(); }
  else if (e.key === "Escape") {
   if (state.savedArrowPosBeforeMove) state.arrowPos = { ...state.savedArrowPosBeforeMove };
   state.arrowCustomPos = state.savedArrowCustomBeforeMove;
   state.locked = true;
   setStatus("Move cancelled. Previous arrow position restored.");
   e.preventDefault();
  }
  syncUI();
 });

 // Settings controls (SETTINGS-STANDARD)
 $("set-sample").addEventListener("click", () => {
  state.sampleMode = !state.sampleMode;
  if (state.sampleMode) {
   state.guiding = true;
   state.condition = "active";
   state.providerPref = "ltt";
   state.showArrow = true;
   setStatus("Showing sample arrow and route lines.");
  } else {
   state.providerPref = "auto";
   setStatus("Sample hidden. Returned to Automatic provider.");
  }
  syncUI();
 });

 $("set-provider").addEventListener("change", e => {
  state.providerPref = e.target.value;
  setStatus(`Who shows the way set to: ${e.target.options[e.target.selectedIndex].text}.`);
  syncUI();
 });

 $("set-marker-rule").addEventListener("change", e => {
  state.whenGameMarker = e.target.value;
  setStatus(state.whenGameMarker === "both"
   ? "WoW Forever now shows both the game marker and the LTT arrow together."
   : "WoW Forever now hides the LTT arrow while the game marker can be seen.");
  syncUI();
 });

 $("sim-tomtom").addEventListener("change", e => { state.hasTomTom = e.target.checked; syncUI(); });
 $("sim-waypointui").addEventListener("change", e => { state.hasWaypointUI = e.target.checked; syncUI(); });
 $("set-show-arrow").addEventListener("change", e => { state.showArrow = e.target.checked; syncUI(); });
 $("set-world-lines").addEventListener("change", e => { state.worldLines = e.target.checked; syncUI(); });
 $("set-minimap-lines").addEventListener("change", e => { state.minimapLines = e.target.checked; syncUI(); });
 $("set-map-notes").addEventListener("change", e => {
  state.mapNotes = e.target.checked;
  if (!state.mapNotes) hideMapTooltip(true);
  setStatus(state.mapNotes
   ? "Map notes turned on. Addon drawings are visible again."
   : "Map notes turned off. All addon drawings are hidden on both maps.");
  syncUI();
 });
 $("set-spark").addEventListener("change", e => { state.spark = e.target.checked; syncUI(); });
 $("set-take-back").addEventListener("change", e => {
  state.takeBackEnabled = e.target.checked;
  if (state.takeBackEnabled) {
   state.trail = [{ x: state.px, y: state.py }];
   setStatus("Take me back enabled for this session. Walk outdoors to record a return path.");
  } else {
   state.trail = [];
   if (state.takingBack) restartTrip(true);
   setStatus("Take me back turned off and session path cleared.");
  }
  syncUI();
 });

 function setSize(val) {
  const clamped = Math.max(25, Math.min(250, Math.round(Number(val) / 5) * 5 || 100));
  state.size = clamped;
  syncUI();
 }
 $("set-size").addEventListener("input", e => setSize(e.target.value));
 $("set-size-num").addEventListener("change", e => setSize(e.target.value));

 function setOpacity(val) {
  const n = Number(val);
  const clamped = Number.isFinite(n) ? Math.max(MIN_OPACITY, Math.min(100, Math.round(n / 5) * 5)) : 100;
  state.opacity = clamped;
  syncUI();
 }
 $("set-opacity").addEventListener("input", e => setOpacity(e.target.value));
 $("set-opacity-num").addEventListener("change", e => setOpacity(e.target.value));

 $("set-locked").addEventListener("change", e => {
  state.locked = e.target.checked;
  setStatus(state.locked ? "Arrow locked. Clicks pass through to the game." : "Arrow unlocked for moving.");
  syncUI();
 });

 $("set-move").addEventListener("click", toggleMoveMode);

 $("set-reset-pos").addEventListener("click", () => {
  state.arrowPos = { ...DEFAULT_ARROW_POS };
  state.arrowCustomPos = false;
  setStatus("Arrow position reset to default.");
  syncUI();
 });

 $("set-default-look").addEventListener("click", () => {
  state.size = 100;
  state.opacity = 100;
  state.showArrow = true;
  state.worldLines = true;
  state.minimapLines = true;
  state.mapNotes = true;
  state.spark = true;
  state.locked = true;
  state.providerPref = "auto";
  state.whenGameMarker = "hide";
  setStatus("Guide look and options reset to defaults.");
  syncUI();
 });

 window.addEventListener("resize", () => {
  positionLiveArrow();
  drawWorldMap(resolveProvider());
  if (state.activeTooltipId) {
   const m = getVisibleWorldMarks().find(item => item.id === state.activeTooltipId);
   if (m) showMapTooltip(m);
  }
 });

 // Initialize
 state.trail = [{ x: state.px, y: state.py }];
 state.facing = bearingTo(state.px, state.py, state.route[1].x, state.route[1].y);
 renderDesignPreviews();
 syncUI();
 requestAnimationFrame(tick);
})();
