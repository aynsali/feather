"use strict";
/* Feather Parent Dashboard
 *
 * Agent API contract assumed (see README.md "Assumed agent API"):
 *   GET  /health /status /usage/today /policy
 *   POST /policy/apps /policy/websites /actions/kill-app /actions/lock
 *        /actions/message
 *   Auth: Authorization: Bearer <token>
 * Parsing below is deliberately tolerant (several field-name aliases) so a
 * small naming difference in the agent slice doesn't break the dashboard.
 * When the agent is unreachable or unconfigured, clearly-labelled SAMPLE
 * data is shown and edits stay local to this page (never silently "saved").
 */

const LS = { url: "feather.agentUrl", token: "feather.agentToken", theme: "feather.theme" };
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? "").replace(/[&<>"']/g,
  (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

/* ---------- theme ---------- */
function applyTheme() {
  const saved = localStorage.getItem(LS.theme);
  const dark = saved ? saved === "dark"
    : matchMedia("(prefers-color-scheme: dark)").matches;
  document.documentElement.dataset.theme = dark ? "dark" : "light";
}
$("theme-btn").addEventListener("click", () => {
  const next = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
  localStorage.setItem(LS.theme, next);
  applyTheme();
});
matchMedia("(prefers-color-scheme: dark)").addEventListener("change", applyTheme);
applyTheme();

/* ---------- sample data (preview only) ---------- */
const SAMPLE = {
  status: {
    online: true, hostname: "child-laptop", lastSeen: new Date().toISOString(),
    wifiSsid: "HomeWiFi", batteryPercent: 78, charging: false,
    currentApp: "Firefox", locked: false,
  },
  usage: {
    totalMinutes: 137, limitMinutes: 240,
    hourlyMinutes: [0,0,0,0,0,0,4,9,6,0,12,18,22,14,8,11,16,9,8,0,0,0,0,0],
    apps: [
      { id: "firefox", name: "Firefox", minutes: 52 },
      { id: "scratch", name: "Scratch", minutes: 41 },
      { id: "code", name: "Code", minutes: 28 },
      { id: "mpv", name: "Videos", minutes: 16 },
    ],
    websites: [
      { domain: "khanacademy.org", minutes: 34, visits: 6, allowed: true },
      { domain: "scratch.mit.edu", minutes: 18, visits: 4, allowed: true },
      { domain: "youtube.com", minutes: 0, visits: 3, allowed: false },
      { domain: "wikipedia.org", minutes: 9, visits: 2, allowed: true },
    ],
  },
  policy: {
    apps: [
      { id: "firefox", name: "Firefox", allowed: true,  dailyLimitMinutes: 90,  usedMinutes: 52 },
      { id: "scratch", name: "Scratch", allowed: true,  dailyLimitMinutes: 60,  usedMinutes: 41 },
      { id: "code",    name: "Code",    allowed: true,  dailyLimitMinutes: 0,   usedMinutes: 28 },
      { id: "mpv",     name: "Videos",  allowed: true,  dailyLimitMinutes: 45,  usedMinutes: 16 },
      { id: "libreoffice", name: "LibreOffice Writer", allowed: true, dailyLimitMinutes: 0, usedMinutes: 0 },
      { id: "steam",   name: "Steam",   allowed: false, dailyLimitMinutes: 30,  usedMinutes: 0 },
    ],
    websites: ["khanacademy.org", "scratch.mit.edu", "wikipedia.org", "code.org"],
    codingStage: 1,
    schedule: [
      { id: "weekday", label: "School days", detail: "Mon–Fri · 07:00–20:00",
        enabled: true, days: [0,1,2,3,4], start: "07:00", end: "20:00" },
      { id: "weekend", label: "Weekend", detail: "Sat–Sun · 08:00–21:00",
        enabled: true, days: [5,6], start: "08:00", end: "21:00" },
    ],
  },
};

const dayNames = (days) => {
  const n = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"];
  const d = [...days].sort();
  if (d.length === 7) return "Every day";
  if (JSON.stringify(d) === "[0,1,2,3,4]") return "Mon\u2013Fri";
  if (JSON.stringify(d) === "[5,6]") return "Sat\u2013Sun";
  return d.map((x) => n[x]).join(", ");
};

/* ---------- state ---------- */
let state = structuredClone(SAMPLE);
let live = false; // true only after a successful real fetch

const cfg = () => ({
  url: (localStorage.getItem(LS.url) || "").replace(/\/+$/, ""),
  token: localStorage.getItem(LS.token) || "",
});

/* ---------- formatting ---------- */
const fmtMin = (m) => {
  m = Math.max(0, Math.round(Number(m) || 0));
  if (m < 60) return m + "m";
  const h = Math.floor(m / 60), r = m % 60;
  return r ? h + "h " + r + "m" : h + "h";
};
const fmtClock = (iso) => {
  const d = new Date(iso);
  return isNaN(d) ? "" : d.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" });
};
let toastTimer;
function toast(msg) {
  const t = $("toast");
  t.textContent = msg;
  t.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => t.classList.remove("show"), 3200);
}

/* ---------- icons (inline SVG, squircle tiles) ---------- */
const ICONS = {
  globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.6 3.8 5.7 3.8 9S14.5 18.4 12 21c-2.5-2.6-3.8-5.7-3.8-9S9.5 5.6 12 3Z"/>',
  code: '<path d="m8 8-4 4 4 4M16 8l4 4-4 4"/>',
  play: '<path d="M8 5.5v13l11-6.5Z" fill="currentColor" stroke="none"/>',
  doc: '<path d="M7 3h7l4 4v14H7Z"/><path d="M14 3v4h4M10 12h5M10 16h5"/>',
  game: '<path d="M7 8h10a5 5 0 0 1 5 5c0 2-1.6 3.4-3.4 3.4-1 0-1.9-.5-2.6-1.4H8c-.7.9-1.6 1.4-2.6 1.4C3.6 16.4 2 15 2 13a5 5 0 0 1 5-5Z"/><path d="M7.5 11v3M6 12.5h3"/>',
  blocks: '<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="3.5"/>',
  app: '<rect x="4" y="4" width="16" height="16" rx="5"/><path d="M9 15.5 12 8l3 7.5M10.2 13h3.6"/>',
  wifi: '<path d="M2.5 9a15 15 0 0 1 19 0M5.5 12.5a10 10 0 0 1 13 0M8.6 16a5 5 0 0 1 6.8 0"/><circle cx="12" cy="19.4" r="1.1" fill="currentColor" stroke="none"/>',
  battery: '<rect x="2.5" y="8" width="17" height="8" rx="2.5"/><path d="M22 11v2"/><rect x="4.5" y="10" width="10" height="4" rx="1" fill="currentColor" stroke="none"/>',
  moon: '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3.5 2"/>',
  calendar: '<rect x="3.5" y="5" width="17" height="16" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
};
const svg = (name) =>
  '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" ' +
  'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' +
  (ICONS[name] || ICONS.app) + "</svg>";
const PALETTE = [["#ff9500","#ff5e3a"],["#af52de","#5e5ce6"],["#30b0c7","#007aff"],
  ["#34c759","#30b0c7"],["#ff2d55","#af52de"],["#5856d6","#0a84ff"]];
function appIcon(app, i) {
  const id = String(app.id || app.name || "").toLowerCase();
  const name = /firefox|chrom|browser|web/.test(id) ? "globe"
    : /code|terminal|vscode/.test(id) ? "code"
    : /mpv|video|vlc|media/.test(id) ? "play"
    : /office|writer|doc/.test(id) ? "doc"
    : /steam|game/.test(id) ? "game"
    : /scratch|block/.test(id) ? "blocks" : "app";
  const [c1, c2] = PALETTE[i % PALETTE.length];
  return '<div class="tile" style="--c1:' + c1 + ";--c2:" + c2 + '">' + svg(name) + "</div>";
}
const switchHtml = (on, label, data) =>
  '<button class="switch" role="switch" aria-checked="' + !!on + '" aria-label="' +
  esc(label) + '" ' + data + "></button>";

/* ---------- tolerant normalisation of agent payloads ---------- */
const pick = (o, keys, dflt) => {
  for (const k of keys) if (o && o[k] !== undefined && o[k] !== null) return o[k];
  return dflt;
};
const asArray = (v) => (Array.isArray(v) ? v : v && typeof v === "object" ? Object.values(v) : []);

function normalise(status, usage, policy) {
  const s = status || {}, u = usage || {}, p = policy || {};
  const usageApps = asArray(pick(u, ["apps", "byApp", "appUsage"], []))
    .map((a) => ({ id: pick(a, ["id", "appId", "name"], ""),
                   name: pick(a, ["name", "label", "id"], "App"),
                   minutes: Number(pick(a, ["minutes", "usedMinutes", "durationMinutes"],
                     (Number(a.used_seconds) || 0) / 60)) }))
    .sort((a, b) => b.minutes - a.minutes);
  const usedById = Object.fromEntries(usageApps.map((a) => [a.id, a.minutes]));
  return {
    status: {
      online: pick(s, ["online"], true) !== false,
      hostname: pick(s, ["hostname", "deviceName", "name"], "child-laptop"),
      lastSeen: pick(s, ["lastSeen", "last_seen", "seenAt"], null),
      wifiSsid: pick(s, ["wifiSsid", "ssid", "wifi"], null),
      batteryPercent: pick(s, ["batteryPercent", "battery", "battery_level", "battery_percent"], null),
      charging: !!pick(s, ["charging", "pluggedIn"], false),
      currentApp: pick(s, ["currentApp", "foregroundApp", "activeApp", "focused_app"], null),
      locked: !!pick(s, ["locked", "isLocked"], false),
    },
    usage: {
      totalMinutes: Number(pick(u, ["totalMinutes", "total", "screenTimeMinutes"],
        usageApps.reduce((n, a) => n + a.minutes, 0))),
      limitMinutes: Number(pick(u, ["limitMinutes", "dailyLimitMinutes"], 0)) || 0,
      hourlyMinutes: asArray(pick(u, ["hourlyMinutes", "hourly", "byHour"], []))
        .map(Number).slice(0, 24),
      apps: usageApps,
      websites: asArray(pick(u, ["websites", "byWebsite", "siteUsage", "visits"], []))
        .map((w) => typeof w === "string"
          ? { domain: w, minutes: 0, visits: 0, allowed: true }
          : { domain: pick(w, ["domain", "host", "site", "url"], ""),
              minutes: Number(pick(w, ["minutes", "usedMinutes"],
                                   (Number(w.seconds) || 0) / 60)),
              visits: Number(pick(w, ["visits", "count"], 0)),
              allowed: w.allowed !== undefined ? w.allowed !== false
                : !(Number(w.visits) > Number(w.allowed_visits || 0)) }),
    },
    policy: {
      apps: asArray(pick(p, ["apps", "appAllowlist", "allowlist"], [])).map((a) =>
        typeof a === "string"
          ? { id: a, name: a, allowed: true, dailyLimitMinutes: 0, usedMinutes: usedById[a] || 0 }
          : { id: pick(a, ["id", "appId", "name"], ""),
              name: pick(a, ["name", "label", "id"], "App"),
              allowed: pick(a, ["allowed", "enabled"], true) !== false,
              dailyLimitMinutes: Number(pick(a, ["dailyLimitMinutes", "daily_limit_minutes", "limitMinutes", "limit"], 0)) || 0,
              usedMinutes: Number(pick(a, ["usedMinutes"], usedById[pick(a, ["id", "appId"], "")] || 0)) }),
      websites: asArray(pick(p, ["websites", "websiteAllowlist", "allowedWebsites"], []))
        .map((w) => (typeof w === "string" ? w : pick(w, ["domain", "host", "site"], "")))
        .filter(Boolean),
      codingStage: Number(pick(p, ["codingStage", "coding_stage"], 1)) || 1,
      schedule: asArray((p.schedule && p.schedule.windows) ||
                        pick(p, ["schedules", "downtime"], [])).map((r, i) => ({
        id: pick(r, ["id"], "rule-" + i),
        label: pick(r, ["label", "name"], "Allowed hours"),
        detail: pick(r, ["detail", "description"], "") ||
          ((r.days && r.start) ? dayNames(r.days) + " \u00b7 " + r.start + "\u2013" + r.end : ""),
        enabled: pick(r, ["enabled", "active"], true) !== false,
        days: r.days || [0,1,2,3,4,5,6], start: r.start || "07:00",
        end: r.end || "20:00",
      })),
    },
  };
}

/* ---------- rendering ---------- */
function render() {
  const { status, usage, policy } = state;
  $("sample-banner").classList.toggle("show", !live);
  $("header-sub").textContent = live ? "Connected to " + status.hostname
                                     : "Preview — connect the agent below";
  $("device-name").textContent = status.hostname;
  $("status-dot").className = "pulse" + (status.online ? "" : " off");
  $("status-text").textContent = status.locked ? "Locked"
    : status.online ? "Online" + (status.currentApp ? " · using " + status.currentApp : "")
    : "Offline" + (status.lastSeen ? " · last seen " + fmtClock(status.lastSeen) : "");
  $("device-updated").textContent = status.lastSeen ? "Updated " + fmtClock(status.lastSeen) : "";

  const chips = [];
  if (status.wifiSsid) chips.push(svg("wifi") + esc(status.wifiSsid));
  if (status.batteryPercent !== null && status.batteryPercent !== undefined)
    chips.push(svg("battery") + Math.round(status.batteryPercent) + "%" +
               (status.charging ? " · charging" : ""));
  if (status.currentApp) chips.push(svg("app") + esc(status.currentApp));
  $("device-chips").innerHTML = chips.map((c) => '<span class="chip">' + c + "</span>").join("");

  /* usage */
  $("usage-date").textContent = new Date().toLocaleDateString([], { weekday: "long" });
  $("usage-total").textContent = fmtMin(usage.totalMinutes);
  $("usage-of").textContent = usage.limitMinutes
    ? "of " + fmtMin(usage.limitMinutes) + " daily limit" : "screen time today";
  const hours = usage.hourlyMinutes.length === 24 ? usage.hourlyMinutes
    : Array.from({ length: 24 }, (_, i) => usage.hourlyMinutes[i] || 0);
  const peak = Math.max(...hours, 1);
  $("hour-bars").innerHTML = hours.map((m) =>
    '<i class="' + (m === peak && m > 0 ? "peak" : "") + '" style="height:' +
    Math.max(4, Math.round((m / peak) * 100)) + '%"></i>').join("");
  $("usage-apps").innerHTML = usage.apps.length ? usage.apps.map((a, i) =>
    '<div class="row">' + appIcon(a, i) +
    '<div class="row-main"><div class="row-title">' + esc(a.name) + "</div>" +
    '<div class="meter"><i style="width:' +
    (usage.totalMinutes ? Math.round((a.minutes / usage.totalMinutes) * 100) : 0) +
    '%"></i></div></div><span class="row-value">' + fmtMin(a.minutes) + "</span></div>"
  ).join("") : '<div class="empty">No app usage recorded today yet.</div>';

  /* apps */
  $("app-list").innerHTML = policy.apps.length ? policy.apps.map((a, i) => {
    const pct = a.dailyLimitMinutes
      ? Math.min(100, Math.round((a.usedMinutes / a.dailyLimitMinutes) * 100)) : 0;
    const meterCls = pct >= 100 ? "over" : pct >= 75 ? "warn" : "";
    return '<div class="row">' + appIcon(a, i) +
      '<div class="row-main"><div class="row-title">' + esc(a.name) +
      (status.currentApp === a.name ? ' <span class="badge now">Now</span>' : "") + "</div>" +
      '<div class="row-sub">' + (a.allowed
        ? fmtMin(a.usedMinutes) + " used" +
          (a.dailyLimitMinutes ? " of " + fmtMin(a.dailyLimitMinutes) : " · no limit")
        : "Not allowed") + "</div>" +
      (a.allowed && a.dailyLimitMinutes
        ? '<div class="meter"><i class="' + meterCls + '" style="width:' + pct + '%"></i></div>' : "") +
      '</div>' +
      '<div class="stepper" role="group" aria-label="Daily limit for ' + esc(a.name) + '">' +
      '<button data-step="-15" data-app="' + esc(a.id) + '" aria-label="Decrease limit"' +
      (a.dailyLimitMinutes <= 0 ? " disabled" : "") + ">−</button>" +
      "<output>" + (a.dailyLimitMinutes ? fmtMin(a.dailyLimitMinutes) : "Off") + "</output>" +
      '<button data-step="15" data-app="' + esc(a.id) + '" aria-label="Increase limit">+</button></div>' +
      '<button class="mini-btn" data-kill="' + esc(a.id) + '">Switch off</button>' +
      switchHtml(a.allowed, "Allow " + a.name, 'data-toggle-app="' + esc(a.id) + '"') +
      "</div>";
  }).join("") : '<div class="empty">No apps in the policy yet.</div>';

  /* websites allowlist */
  $("website-list").innerHTML = policy.websites.length ? policy.websites.map((d) =>
    '<div class="row"><div class="tile" style="--c1:#30b0c7;--c2:#007aff">' + svg("globe") + "</div>" +
    '<div class="row-main"><div class="row-title">' + esc(d) + "</div>" +
    '<div class="row-sub">Allowed, including subdomains</div></div>' +
    '<button class="mini-btn" data-remove-site="' + esc(d) + '">Remove</button></div>'
  ).join("") : '<div class="empty">No websites allowed yet. Add the first one below.</div>';

  /* visits */
  $("visit-list").innerHTML = usage.websites.length ? usage.websites.map((w) =>
    '<div class="row no-icon"><div class="row-main"><div class="row-title">' + esc(w.domain) + "</div>" +
    '<div class="row-sub">' + (w.visits ? w.visits + (w.visits === 1 ? " visit" : " visits") : "") +
    (w.minutes ? (w.visits ? " · " : "") + fmtMin(w.minutes) : "") + "</div></div>" +
    '<span class="badge ' + (w.allowed ? "ok" : "blocked") + '">' +
    (w.allowed ? "Allowed" : "Blocked") + "</span></div>"
  ).join("") : '<div class="empty">No website visits recorded today.</div>';

  /* schedule */
  const schedIcons = ["calendar", "moon", "clock"];
  $("schedule-list").innerHTML = policy.schedule.length ? policy.schedule.map((r, i) =>
    '<div class="row"><div class="tile" style="--c1:#5856d6;--c2:#af52de">' +
    svg(schedIcons[i % schedIcons.length]) + "</div>" +
    '<div class="row-main"><div class="row-title">' + esc(r.label) + "</div>" +
    '<div class="row-sub">' + esc(r.detail) + "</div></div>" +
    switchHtml(r.enabled, r.label, 'data-toggle-schedule="' + esc(r.id) + '"') + "</div>"
  ).join("") : '<div class="empty">No allowed-hours schedule set.</div>';

  /* coding stage */
  const stages = ["1 · Python", "2 · Linux", "3 · Arduino", "4 · Projects"];
  $("coding-stage").innerHTML =
    '<div class="row"><div class="tile" style="--c1:#34c759;--c2:#30b0c7">' +
    svg("code") + "</div>" +
    '<div class="row-main"><div class="row-title">Stage ' +
    policy.codingStage + " — " + stages[policy.codingStage - 1].split("· ")[1] +
    '</div><div class="row-sub">Sandboxed Code app only, no network</div></div></div>' +
    '<div class="stage-row">' + stages.map((label, i) =>
      '<button class="btn ' + (policy.codingStage === i + 1 ? "btn-filled" : "btn-tonal") +
      '" data-coding-stage="' + (i + 1) + '">' + label + "</button>").join("") +
    "</div>";
}

/* ---------- agent API ---------- */
async function api(path, options) {
  const { url, token } = cfg();
  if (!url) throw new Error("not configured");
  const res = await fetch(url + path, {
    ...options,
    headers: { "Content-Type": "application/json",
               ...(token ? { Authorization: "Bearer " + token } : {}),
               ...(options && options.headers) },
    signal: AbortSignal.timeout(6000),
  });
  if (!res.ok) throw new Error("Agent replied " + res.status);
  const text = await res.text();
  return text ? JSON.parse(text) : {};
}
const post = (path, body) => api(path, { method: "POST", body: JSON.stringify(body) });

async function refresh(announce) {
  const { url } = cfg();
  if (!url) { live = false; state = structuredClone(SAMPLE); render(); return; }
  try {
    await api("/health");
    const [status, usage, policy] = await Promise.all([
      api("/status"), api("/usage/today"), api("/policy"),
    ]);
    state = normalise(status, usage, policy);
    live = true;
    render();
    if (announce) toast("Connected to " + state.status.hostname);
  } catch (err) {
    live = false;
    state = structuredClone(SAMPLE);
    $("banner-detail").textContent =
      "Couldn't reach the agent at " + url + " (" + err.message +
      "). Showing sample data — check Tailscale, then refresh.";
    render();
    if (announce) toast("Agent unreachable — showing sample data");
  }
}

/* Edits: apply optimistically; if live, POST and roll back on failure.
   In sample mode, say so plainly instead of pretending it saved. */
async function mutate(apply, request, doneMsg) {
  const before = structuredClone(state);
  apply(state);
  render();
  if (!live) { toast("Sample data — connect the agent to make this real"); return; }
  try { await request(); if (doneMsg) toast(doneMsg); }
  catch (err) { state = before; render(); toast("Couldn't save: " + err.message); }
}

/* ---------- events (delegated) ---------- */
document.addEventListener("click", (e) => {
  const t = e.target.closest("[data-toggle-app],[data-step],[data-kill]," +
                             "[data-remove-site],[data-toggle-schedule]," +
                             "[data-coding-stage]");
  if (!t) return;
  const apps = () => state.policy.apps;
  if (t.dataset.toggleApp) {
    const app = apps().find((a) => a.id === t.dataset.toggleApp);
    if (app) { const next = !app.allowed;
      mutate((s) => { s.policy.apps.find((a) => a.id === app.id).allowed = next; },
        () => post("/policy/apps", { id: app.id, enabled: next }),
        app.name + (next ? " allowed" : " blocked")); }
  } else if (t.dataset.step) {
    const app = apps().find((a) => a.id === t.dataset.app);
    if (!app) return;
    const next = Math.max(0, Math.min(600, app.dailyLimitMinutes + Number(t.dataset.step)));
    mutate((s) => { s.policy.apps.find((a) => a.id === app.id).dailyLimitMinutes = next; },
      () => post("/policy/apps", { id: app.id,
        daily_limit_minutes: next === 0 ? null : next }),
      app.name + " limit: " + (next ? fmtMin(next) : "off"));
  } else if (t.dataset.kill) {
    const app = apps().find((a) => a.id === t.dataset.kill);
    mutate((s) => { if (s.status.currentApp === (app && app.name)) s.status.currentApp = null; },
      () => post("/actions/kill-app", { app_id: t.dataset.kill }),
      (app ? app.name : "App") + " switched off");
  } else if (t.dataset.removeSite) {
    const domain = t.dataset.removeSite;
    mutate((s) => { s.policy.websites = s.policy.websites.filter((d) => d !== domain); },
      () => post("/policy/websites", { action: "remove", domain }),
      domain + " removed");
  } else if (t.dataset.codingStage) {
    const stage = Number(t.dataset.codingStage);
    mutate((s) => { s.policy.codingStage = stage; },
      () => post("/policy/coding-stage", { stage }),
      "Coding stage " + stage + " unlocked");
  } else if (t.dataset.toggleSchedule) {
    const rule = state.policy.schedule.find((r) => r.id === t.dataset.toggleSchedule);
    if (rule) { const next = !rule.enabled; mutate(
      (s) => { s.policy.schedule.find((r) => r.id === rule.id).enabled = next; },
      () => post("/policy/schedule", { windows: state.policy.schedule.map(
        (r) => ({ id: r.id, label: r.label, enabled: r.id === rule.id ? next : r.enabled,
                  days: r.days, start: r.start, end: r.end })) }),
      rule.label + (next ? " on" : " off")); }
  }
});

$("website-form").addEventListener("submit", (e) => {
  e.preventDefault();
  const raw = $("website-input").value.trim().toLowerCase()
    .replace(/^https?:\/\//, "").replace(/^www\./, "").split(/[/?#]/)[0];
  if (!/^[a-z0-9-]+(\.[a-z0-9-]+)+$/.test(raw)) { toast("Enter a domain like khanacademy.org"); return; }
  if (state.policy.websites.includes(raw)) { toast(raw + " is already allowed"); return; }
  $("website-input").value = "";
  mutate((s) => { s.policy.websites.push(raw); s.policy.websites.sort(); },
    () => post("/policy/websites", { action: "add", domain: raw }),
    raw + " allowed");
});

$("lock-btn").addEventListener("click", () =>
  mutate((s) => { s.status.locked = true; },
    () => post("/actions/lock", {}), "Laptop locked"));

const dialog = $("message-dialog");
$("message-btn").addEventListener("click", () => { dialog.showModal(); $("message-text").focus(); });
$("message-cancel").addEventListener("click", () => dialog.close());
$("message-send").addEventListener("click", () => {
  const text = $("message-text").value.trim();
  if (!text) { toast("Write a message first"); return; }
  dialog.close();
  $("message-text").value = "";
  mutate(() => {}, () => post("/actions/message", { message: text, text }),
    "Message sent to the laptop");
});

$("connect-btn").addEventListener("click", () => {
  const url = $("agent-url").value.trim().replace(/\/+$/, "");
  if (url && !/^https?:\/\//.test(url)) { toast("URL should start with http://"); return; }
  localStorage.setItem(LS.url, url);
  localStorage.setItem(LS.token, $("agent-token").value.trim());
  refresh(true);
});
$("disconnect-btn").addEventListener("click", () => {
  localStorage.removeItem(LS.url);
  localStorage.removeItem(LS.token);
  $("agent-url").value = ""; $("agent-token").value = "";
  $("banner-detail").textContent =
    "Agent not connected — showing a preview. Nothing here is real or saved.";
  refresh(false);
  toast("Showing sample data");
});
$("banner-connect").addEventListener("click", () => {
  $("h-conn").scrollIntoView({ behavior: "smooth" });
  $("agent-url").focus({ preventScroll: true });
});
$("refresh-btn").addEventListener("click", () => refresh(true));

/* ---------- init ---------- */
$("agent-url").value = cfg().url;
$("agent-token").value = cfg().token;
render();
refresh(false);
setInterval(() => { if (live && !document.hidden) refresh(false); }, 30000);
