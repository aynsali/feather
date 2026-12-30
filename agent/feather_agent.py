#!/usr/bin/env python3
"""Feather enforcement agent — runs ON the child laptop.

Python 3 stdlib only. Responsibilities:
  * load + validate the parent-owned policy JSON (app/website allowlists,
    daily limits, schedule windows),
  * track per-app *focused* seconds per day in SQLite (idle excluded),
    fed by Sway IPC window-focus events plus an idle flag,
  * watchdog: scan /proc and kill child processes whose executable is
    neither allowlisted nor on the system/session whitelist
    (dry-run by default in the example policy),
  * quota / schedule enforcement hooks (lock command configurable,
    notify-only by default),
  * a small token-authenticated local HTTP API the parent dashboard
    talks to over Tailscale (binds 127.0.0.1 unless configured otherwise).

The dashboard is only a control plane: if it (or the network) is down,
this agent keeps enforcing the last policy it loaded.

Safety invariants for the watchdog:
  * never kill PID 1, kernel threads, root-owned processes, or ourselves;
  * only consider processes owned by the child uid (when configured);
  * dry-run mode only logs what *would* be killed.
"""
from __future__ import annotations

import argparse
import datetime as _dt
import hashlib
import hmac
import json
import logging
import os
import re
import shlex
import signal
import socket
import sqlite3
import struct
import subprocess
import threading
import time
from dataclasses import dataclass, field
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable, Optional
from urllib.parse import urlparse

log = logging.getLogger("feather.agent")

# --------------------------------------------------------------------------
# Policy: load / validate / normalise
# --------------------------------------------------------------------------

class PolicyError(ValueError):
    """Raised when a policy document is invalid."""


_DOMAIN_RE = re.compile(
    r"^(?=.{1,253}$)([a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$")
_TIME_RE = re.compile(r"^([01]\d|2[0-3]):([0-5]\d)$")

DEFAULT_SYSTEM_WHITELIST = [
    # Session / compositor plumbing. Deliberately NO shells or interpreters
    # (bash, sh, python3, ...) — whitelisting those would let the child run
    # anything. Tune per-machine in dry-run mode before enforcing.
    "sway", "swaybar", "swaylock", "swayidle", "swaymsg",
    "dbus-daemon", "dbus-broker", "dbus-run-session",
    "pipewire", "pipewire-pulse", "wireplumber", "pulseaudio",
    "xdg-desktop-portal", "xdg-desktop-portal-wlr", "xdg-desktop-portal-gtk",
    "gnome-keyring-daemon", "gpg-agent", "ssh-agent",
    "polkitd", "at-spi-bus-launcher", "at-spi2-registryd",
    "Xwayland", "seatd", "elogind", "udevd",
    "wpa_supplicant", "dhcpcd", "NetworkManager", "iwd",
    "tailscaled", "feather_agent.py", "feather_proxy.py",
]


def _is_int(v: Any) -> bool:
    return isinstance(v, int) and not isinstance(v, bool)


def _check_limit(value: Any, where: str) -> Optional[int]:
    if value is None:
        return None  # unlimited
    if not _is_int(value) or value < 0 or value > 24 * 60:
        raise PolicyError(f"{where}: daily_limit_minutes must be null or 0..1440")
    return value


def normalise_domain(raw: Any, where: str = "domain") -> str:
    if not isinstance(raw, str):
        raise PolicyError(f"{where}: domain must be a string")
    d = raw.strip().lower().rstrip(".")
    d = re.sub(r"^https?://", "", d).split("/")[0].split(":")[0]
    if d.startswith("*."):
        d = d[2:]
    if not _DOMAIN_RE.match(d):
        raise PolicyError(f"{where}: invalid domain {raw!r}")
    return d


def validate_policy(data: Any) -> dict:
    """Validate `data` and return a normalised policy dict (defaults filled).

    Raises PolicyError with a human-readable reason on any problem.
    Unknown top-level keys are rejected so typos don't silently disable
    a control the parent thinks they set.
    """
    if not isinstance(data, dict):
        raise PolicyError("policy must be a JSON object")
    allowed_keys = {"version", "child_user", "child_uid", "apps", "websites",
                    "schedule", "enforcement", "system_whitelist", "api",
                    "coding_stage"}
    unknown = set(data) - allowed_keys
    if unknown:
        raise PolicyError(f"unknown policy keys: {sorted(unknown)}")
    if data.get("version", 1) != 1:
        raise PolicyError("only policy version 1 is supported")

    child_user = data.get("child_user", "child")
    if not isinstance(child_user, str) or not child_user:
        raise PolicyError("child_user must be a non-empty string")
    child_uid = data.get("child_uid")
    if child_uid is not None and (not _is_int(child_uid) or child_uid <= 0):
        raise PolicyError("child_uid must be a positive integer or null")

    # --- apps -------------------------------------------------------------
    apps_in = data.get("apps", [])
    if not isinstance(apps_in, list):
        raise PolicyError("apps must be a list")
    apps, seen_ids = [], set()
    for i, a in enumerate(apps_in):
        where = f"apps[{i}]"
        if not isinstance(a, dict):
            raise PolicyError(f"{where}: must be an object")
        app_id = a.get("id")
        if not isinstance(app_id, str) or not app_id.strip():
            raise PolicyError(f"{where}: id (Sway app_id) is required")
        app_id = app_id.strip()
        if app_id in seen_ids:
            raise PolicyError(f"{where}: duplicate app id {app_id!r}")
        seen_ids.add(app_id)
        exe = a.get("exe", "")
        if not isinstance(exe, str):
            raise PolicyError(f"{where}: exe must be a string")
        enabled = a.get("enabled", True)
        if not isinstance(enabled, bool):
            raise PolicyError(f"{where}: enabled must be true/false")
        apps.append({
            "id": app_id,
            "name": str(a.get("name") or app_id),
            "exe": exe.strip(),
            "enabled": enabled,
            "daily_limit_minutes": _check_limit(
                a.get("daily_limit_minutes"), where),
        })

    # --- websites ---------------------------------------------------------
    sites_in = data.get("websites", [])
    if not isinstance(sites_in, list):
        raise PolicyError("websites must be a list")
    websites, seen_domains = [], set()
    for i, w in enumerate(sites_in):
        where = f"websites[{i}]"
        if isinstance(w, str):
            w = {"domain": w}
        if not isinstance(w, dict):
            raise PolicyError(f"{where}: must be an object or domain string")
        domain = normalise_domain(w.get("domain"), where)
        if domain in seen_domains:
            raise PolicyError(f"{where}: duplicate domain {domain!r}")
        seen_domains.add(domain)
        enabled = w.get("enabled", True)
        if not isinstance(enabled, bool):
            raise PolicyError(f"{where}: enabled must be true/false")
        websites.append({
            "domain": domain,
            "enabled": enabled,
            "daily_limit_minutes": _check_limit(
                w.get("daily_limit_minutes"), where),
        })

    # --- schedule ---------------------------------------------------------
    sched_in = data.get("schedule") or {}
    if not isinstance(sched_in, dict):
        raise PolicyError("schedule must be an object")
    windows = []
    for i, win in enumerate(sched_in.get("windows", [])):
        where = f"schedule.windows[{i}]"
        if not isinstance(win, dict):
            raise PolicyError(f"{where}: must be an object")
        days = win.get("days", list(range(7)))
        if (not isinstance(days, list) or not days
                or any(not _is_int(d) or d < 0 or d > 6 for d in days)):
            raise PolicyError(f"{where}: days must be a non-empty list of 0..6 (Mon=0)")
        for key in ("start", "end"):
            if not isinstance(win.get(key), str) or not _TIME_RE.match(win[key]):
                raise PolicyError(f"{where}: {key} must be HH:MM (24h)")
        if win["start"] >= win["end"]:
            raise PolicyError(f"{where}: start must be before end "
                              "(overnight windows are not supported)")
        enabled = win.get("enabled", True)
        if not isinstance(enabled, bool):
            raise PolicyError(f"{where}: enabled must be true/false")
        windows.append({"id": str(win.get("id") or f"window-{i}"),
                        "label": str(win.get("label") or "Allowed hours"),
                        "enabled": enabled,
                        "days": sorted(set(days)),
                        "start": win["start"], "end": win["end"]})

    # --- enforcement / api ------------------------------------------------
    enf_in = data.get("enforcement") or {}
    if not isinstance(enf_in, dict):
        raise PolicyError("enforcement must be an object")
    lock_mode = enf_in.get("lock_mode", "notify")
    if lock_mode not in ("notify", "command", "off"):
        raise PolicyError("enforcement.lock_mode must be notify|command|off")
    interval = enf_in.get("check_interval_seconds", 5)
    if not _is_int(interval) or not (1 <= interval <= 300):
        raise PolicyError("enforcement.check_interval_seconds must be 1..300")
    enforcement = {
        # SAFE DEFAULT: dry-run ON unless the parent explicitly turns it off.
        "watchdog_dry_run": bool(enf_in.get("watchdog_dry_run", True)),
        "watchdog_enabled": bool(enf_in.get("watchdog_enabled", True)),
        "check_interval_seconds": interval,
        "lock_mode": lock_mode,
        "lock_command": str(enf_in.get("lock_command") or ""),
        "notify_command": str(enf_in.get("notify_command") or ""),
    }
    if lock_mode == "command" and not enforcement["lock_command"]:
        raise PolicyError("lock_mode=command requires lock_command")

    whitelist = data.get("system_whitelist", DEFAULT_SYSTEM_WHITELIST)
    if (not isinstance(whitelist, list)
            or any(not isinstance(x, str) or not x for x in whitelist)):
        raise PolicyError("system_whitelist must be a list of exe names/paths")

    api_in = data.get("api") or {}
    if not isinstance(api_in, dict):
        raise PolicyError("api must be an object")
    port = api_in.get("port", 8765)
    if not _is_int(port) or not (1 <= port <= 65535):
        raise PolicyError("api.port must be 1..65535")
    bind = api_in.get("bind", "127.0.0.1")
    if not isinstance(bind, str) or not bind:
        raise PolicyError("api.bind must be a non-empty string")
    token = api_in.get("token", "")
    if not isinstance(token, str):
        raise PolicyError("api.token must be a string")

    coding_stage = data.get("coding_stage", 1)
    if not _is_int(coding_stage) or not (1 <= coding_stage <= 4):
        raise PolicyError("coding_stage must be an integer 1..4 "
                          "(1 Python, 2 Linux, 3 Arduino, 4 projects)")

    return {
        "version": 1,
        "coding_stage": coding_stage,
        "child_user": child_user,
        "child_uid": child_uid,
        "apps": apps,
        "websites": websites,
        "schedule": {"windows": windows},
        "enforcement": enforcement,
        "system_whitelist": list(whitelist),
        "api": {"bind": bind, "port": port, "token": token},
    }


def load_policy(path: str | Path) -> dict:
    with open(path, "r", encoding="utf-8") as fh:
        return validate_policy(json.load(fh))


def save_policy(path: str | Path, policy: dict) -> None:
    """Atomically persist a (re-validated) policy."""
    policy = validate_policy(policy)
    p = Path(path)
    tmp = p.with_suffix(p.suffix + ".tmp")
    tmp.write_text(json.dumps(policy, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, p)


def app_by_id(policy: dict, app_id: str) -> Optional[dict]:
    for a in policy["apps"]:
        if a["id"] == app_id:
            return a
    return None


def schedule_allows(policy: dict, when: _dt.datetime) -> bool:
    """True if `when` (local time) is inside any allowed window.

    No windows configured = always allowed (parent hasn't set a schedule).
    """
    windows = [w for w in policy["schedule"]["windows"]
               if w.get("enabled", True)]
    if not windows:
        return True
    hhmm = when.strftime("%H:%M")
    return any(when.weekday() in w["days"] and w["start"] <= hhmm < w["end"]
               for w in windows)


def quota_status(policy: dict, usage_seconds: dict[str, float]) -> list[dict]:
    """Per-app quota view: used/limit/remaining/exceeded for today."""
    out = []
    for a in policy["apps"]:
        used = float(usage_seconds.get(a["id"], 0.0))
        limit_min = a["daily_limit_minutes"]
        limit_s = None if limit_min is None else limit_min * 60
        out.append({
            "id": a["id"], "name": a["name"], "enabled": a["enabled"],
            "used_seconds": round(used, 1),
            "limit_minutes": limit_min,
            "remaining_seconds": (None if limit_s is None
                                  else max(0.0, round(limit_s - used, 1))),
            "exceeded": bool(limit_s is not None and used >= limit_s),
        })
    return out


def exceeded_apps(policy: dict, usage_seconds: dict[str, float]) -> list[str]:
    return [q["id"] for q in quota_status(policy, usage_seconds)
            if q["exceeded"] and q["enabled"]]


# --------------------------------------------------------------------------
# Usage accounting (SQLite)
# --------------------------------------------------------------------------

class UsageDB:
    """Per-app focused seconds by local day + website visit events."""

    def __init__(self, path: str | Path):
        self.path = str(path)
        self._lock = threading.Lock()
        self._conn = sqlite3.connect(self.path, check_same_thread=False)
        self._conn.execute("PRAGMA journal_mode=WAL")
        self._conn.executescript("""
            CREATE TABLE IF NOT EXISTS app_usage (
                day TEXT NOT NULL, app_id TEXT NOT NULL,
                seconds REAL NOT NULL DEFAULT 0,
                PRIMARY KEY (day, app_id));
            CREATE TABLE IF NOT EXISTS website_events (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                ts REAL NOT NULL, day TEXT NOT NULL, domain TEXT NOT NULL,
                seconds REAL NOT NULL DEFAULT 0,
                bytes INTEGER NOT NULL DEFAULT 0,
                allowed INTEGER NOT NULL DEFAULT 1);
            CREATE INDEX IF NOT EXISTS idx_web_day ON website_events(day);
        """)
        self._conn.commit()

    @staticmethod
    def today(when: Optional[_dt.datetime] = None) -> str:
        return (when or _dt.datetime.now()).strftime("%Y-%m-%d")

    def add_focus_seconds(self, app_id: str, seconds: float,
                          day: Optional[str] = None) -> None:
        if not app_id or seconds <= 0:
            return
        day = day or self.today()
        with self._lock:
            self._conn.execute(
                "INSERT INTO app_usage(day, app_id, seconds) VALUES(?,?,?) "
                "ON CONFLICT(day, app_id) DO UPDATE SET "
                "seconds = seconds + excluded.seconds",
                (day, app_id, float(seconds)))
            self._conn.commit()

    def usage_for_day(self, day: Optional[str] = None) -> dict[str, float]:
        day = day or self.today()
        with self._lock:
            rows = self._conn.execute(
                "SELECT app_id, seconds FROM app_usage WHERE day=?",
                (day,)).fetchall()
        return {r[0]: float(r[1]) for r in rows}

    def record_website(self, domain: str, seconds: float = 0.0,
                       nbytes: int = 0, allowed: bool = True,
                       ts: Optional[float] = None) -> None:
        ts = time.time() if ts is None else ts
        day = _dt.datetime.fromtimestamp(ts).strftime("%Y-%m-%d")
        with self._lock:
            self._conn.execute(
                "INSERT INTO website_events(ts, day, domain, seconds, bytes,"
                " allowed) VALUES(?,?,?,?,?,?)",
                (ts, day, domain.lower(), float(seconds), int(nbytes),
                 1 if allowed else 0))
            self._conn.commit()

    def website_usage_for_day(self, day: Optional[str] = None) -> list[dict]:
        day = day or self.today()
        with self._lock:
            rows = self._conn.execute(
                "SELECT domain, SUM(seconds), SUM(bytes), COUNT(*), "
                "SUM(allowed) FROM website_events WHERE day=? "
                "GROUP BY domain ORDER BY SUM(seconds) DESC", (day,)).fetchall()
        return [{"domain": r[0], "seconds": round(float(r[1] or 0), 1),
                 "bytes": int(r[2] or 0), "visits": int(r[3]),
                 "allowed_visits": int(r[4] or 0)} for r in rows]

    def close(self) -> None:
        with self._lock:
            self._conn.close()


# --------------------------------------------------------------------------
# Focus tracking (idle excluded)
# --------------------------------------------------------------------------

class FocusTracker:
    """Credits elapsed wall time to the focused app, excluding idle spans.

    Fed by Sway window-focus events (`on_focus`) and an idle flag
    (`set_idle`, e.g. from swayidle via the API or a helper). The clock is
    injectable so accounting is unit-testable without sleeping. A periodic
    `tick()` flushes the current app so a crash loses at most one interval,
    and caps any single credit (suspend/resume, clock jumps) at max_credit.
    """

    def __init__(self, credit: Callable[[str, float], None],
                 clock: Callable[[], float] = time.monotonic,
                 max_credit_seconds: float = 120.0):
        self._credit = credit
        self._clock = clock
        self._max_credit = max_credit_seconds
        self.current_app: Optional[str] = None
        self.idle = False
        self._since: Optional[float] = None
        self._lock = threading.Lock()

    def _flush_locked(self, now: float) -> None:
        if self.current_app and not self.idle and self._since is not None:
            elapsed = now - self._since
            if elapsed > 0:
                self._credit(self.current_app,
                             min(elapsed, self._max_credit))
        self._since = now

    def on_focus(self, app_id: Optional[str],
                 now: Optional[float] = None) -> None:
        now = self._clock() if now is None else now
        with self._lock:
            self._flush_locked(now)
            self.current_app = app_id or None
            self._since = now

    def set_idle(self, idle: bool, now: Optional[float] = None) -> None:
        now = self._clock() if now is None else now
        with self._lock:
            self._flush_locked(now)   # credit up to the idle transition
            self.idle = bool(idle)
            self._since = now

    def tick(self, now: Optional[float] = None) -> None:
        now = self._clock() if now is None else now
        with self._lock:
            self._flush_locked(now)


# --------------------------------------------------------------------------
# Sway IPC (i3-ipc protocol over $SWAYSOCK) — degrades gracefully
# --------------------------------------------------------------------------

_IPC_MAGIC = b"i3-ipc"
_IPC_SUBSCRIBE = 2
_IPC_EVENT_WINDOW = (1 << 31) | 3


def parse_window_event(payload: dict) -> Optional[tuple[Optional[str], Optional[int]]]:
    """Extract (app_id, pid) from a Sway window event, or None if the
    event is not a focus change. XWayland windows have no app_id; fall
    back to window_properties.class/instance so they are still tracked
    (and still subject to policy by that id)."""
    if not isinstance(payload, dict) or payload.get("change") != "focus":
        return None
    container = payload.get("container") or {}
    app_id = container.get("app_id")
    if not app_id:
        props = container.get("window_properties") or {}
        app_id = props.get("class") or props.get("instance")
    pid = container.get("pid")
    return (app_id, pid if _is_int(pid) else None)


class SwayIPC:
    """Subscribe to Sway window events. If Sway / $SWAYSOCK is absent the
    agent keeps running (watchdog + API still enforce); focus accounting
    simply has no input until Sway appears, and we retry with backoff."""

    def __init__(self, on_focus: Callable[[Optional[str], Optional[int]], None],
                 socket_path: Optional[str] = None):
        self.on_focus = on_focus
        self.socket_path = socket_path or os.environ.get("SWAYSOCK")
        self.connected = False
        self._stop = threading.Event()

    def stop(self) -> None:
        self._stop.set()

    @staticmethod
    def _send(sock: socket.socket, msg_type: int, payload: bytes) -> None:
        sock.sendall(_IPC_MAGIC + struct.pack("<II", len(payload), msg_type)
                     + payload)

    @staticmethod
    def _recv_exact(sock: socket.socket, n: int) -> bytes:
        buf = b""
        while len(buf) < n:
            chunk = sock.recv(n - len(buf))
            if not chunk:
                raise ConnectionError("sway IPC closed")
            buf += chunk
        return buf

    def _run_once(self) -> None:
        assert self.socket_path
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
            sock.settimeout(5.0)
            sock.connect(self.socket_path)
            self._send(sock, _IPC_SUBSCRIBE, b'["window"]')
            sock.settimeout(None)
            self.connected = True
            log.info("connected to sway IPC at %s", self.socket_path)
            while not self._stop.is_set():
                header = self._recv_exact(sock, len(_IPC_MAGIC) + 8)
                if not header.startswith(_IPC_MAGIC):
                    raise ConnectionError("bad sway IPC magic")
                length, msg_type = struct.unpack(
                    "<II", header[len(_IPC_MAGIC):])
                payload = self._recv_exact(sock, length) if length else b""
                if msg_type != _IPC_EVENT_WINDOW:
                    continue  # subscribe ack etc.
                try:
                    parsed = parse_window_event(json.loads(payload))
                except (ValueError, UnicodeDecodeError):
                    continue
                if parsed is not None:
                    self.on_focus(parsed[0], parsed[1])

    def run_forever(self) -> None:
        backoff = 1.0
        while not self._stop.is_set():
            # Re-read env each round: Sway may start after the agent.
            self.socket_path = self.socket_path or os.environ.get("SWAYSOCK")
            if not self.socket_path or not os.path.exists(self.socket_path):
                self.connected = False
                log.warning("no sway socket (%r); focus tracking idle, "
                            "watchdog/API still enforcing", self.socket_path)
                self._stop.wait(10.0)
                self.socket_path = os.environ.get("SWAYSOCK")
                continue
            try:
                self._run_once()
                backoff = 1.0
            except (OSError, ConnectionError) as exc:
                self.connected = False
                log.warning("sway IPC unavailable (%s); retry in %.0fs",
                            exc, backoff)
                self._stop.wait(backoff)
                backoff = min(backoff * 2, 30.0)


# --------------------------------------------------------------------------
# Process watchdog
# --------------------------------------------------------------------------

@dataclass
class ProcInfo:
    pid: int
    ppid: int = 0
    uid: Optional[int] = None
    exe: str = ""                 # resolved /proc/<pid>/exe ("" if none)
    cmdline: list[str] = field(default_factory=list)

    @property
    def exe_name(self) -> str:
        return os.path.basename(self.exe.rstrip(" (deleted)")) if self.exe else ""


def scan_proc(proc_root: str = "/proc") -> list[ProcInfo]:
    procs: list[ProcInfo] = []
    try:
        entries = os.listdir(proc_root)
    except OSError:
        return procs
    for name in entries:
        if not name.isdigit():
            continue
        pid = int(name)
        base = os.path.join(proc_root, name)
        try:
            with open(os.path.join(base, "status"), encoding="utf-8",
                      errors="replace") as fh:
                ppid, uid = 0, None
                for line in fh:
                    if line.startswith("PPid:"):
                        ppid = int(line.split()[1])
                    elif line.startswith("Uid:"):
                        uid = int(line.split()[1])  # real uid
            try:
                exe = os.readlink(os.path.join(base, "exe"))
            except OSError:
                exe = ""
            try:
                with open(os.path.join(base, "cmdline"), "rb") as fh:
                    raw = fh.read()
                cmdline = [p.decode("utf-8", "replace")
                           for p in raw.split(b"\0") if p]
            except OSError:
                cmdline = []
        except (OSError, ValueError, IndexError):
            continue  # process exited mid-scan; next pass will see reality
        procs.append(ProcInfo(pid=pid, ppid=ppid, uid=uid, exe=exe,
                              cmdline=cmdline))
    return procs


def _exe_matches(proc: ProcInfo, entries: list[str]) -> bool:
    """Match by full path if the entry contains '/', else by basename.
    Also matches argv[0] basename for scripts whose exe is an interpreter
    (e.g. feather_agent.py running under python3) — only for whitelist /
    allowlist entries that name the script itself."""
    argv0 = os.path.basename(proc.cmdline[0]) if proc.cmdline else ""
    for entry in entries:
        if "/" in entry:
            if proc.exe == entry:
                return True
        elif entry and (proc.exe_name == entry or argv0 == entry):
            return True
    return False


def watchdog_decision(proc: ProcInfo, policy: dict,
                      own_pid: Optional[int] = None) -> tuple[bool, str]:
    """Return (should_kill, reason). Pure function — unit-tested directly.

    An app counts as allowed only if it is enabled AND (when a quota is
    set) the caller has not already disabled it; quota kill is handled
    separately by app id. Here: enabled allowlist exes + system whitelist.
    """
    own_pid = os.getpid() if own_pid is None else own_pid
    if proc.pid <= 1:
        return False, "pid<=1"
    if proc.pid == own_pid:
        return False, "own process"
    if not proc.exe and not proc.cmdline:
        return False, "kernel thread / no exe"
    if proc.uid == 0:
        return False, "root-owned"
    child_uid = policy.get("child_uid")
    if child_uid is not None and proc.uid != child_uid:
        return False, "not child uid"
    if _exe_matches(proc, policy["system_whitelist"]):
        return False, "system whitelist"
    allowed_exes = [a["exe"] for a in policy["apps"]
                    if a["enabled"] and a["exe"]]
    if _exe_matches(proc, allowed_exes):
        return False, "allowlisted app"
    # Disabled / unknown app: not allowed to run.
    return True, f"exe {proc.exe or proc.cmdline[:1]} not allowlisted"


def kill_pid(pid: int, grace_seconds: float = 3.0) -> bool:
    """SIGTERM, then SIGKILL after grace. Never signals pid<=1/ourselves."""
    if pid <= 1 or pid == os.getpid():
        return False
    try:
        os.kill(pid, signal.SIGTERM)
    except (ProcessLookupError, PermissionError):
        return False
    deadline = time.monotonic() + grace_seconds
    while time.monotonic() < deadline:
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            return True
        except PermissionError:
            return True
        time.sleep(0.1)
    try:
        os.kill(pid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass
    return True


# --------------------------------------------------------------------------
# Agent state + enforcement hooks
# --------------------------------------------------------------------------

def _battery_percent() -> Optional[int]:
    """Best-effort battery % from /sys (None on desktops/VMs)."""
    try:
        base = Path("/sys/class/power_supply")
        for entry in sorted(base.iterdir()):
            cap = entry / "capacity"
            if cap.is_file():
                return max(0, min(100, int(cap.read_text().strip())))
    except (OSError, ValueError):
        pass
    return None


class Agent:
    def __init__(self, policy: dict, db: UsageDB,
                 policy_path: Optional[str | Path] = None):
        self.policy = validate_policy(policy)
        self.db = db
        self.policy_path = policy_path
        self._lock = threading.Lock()
        self.focus = FocusTracker(
            credit=lambda app_id, secs: self.db.add_focus_seconds(app_id, secs))
        self.sway: Optional[SwayIPC] = None
        self.last_message: Optional[dict] = None
        self.locked = False
        self.started_at = time.time()
        self.watchdog_log: list[dict] = []   # recent would-kill/killed, capped

    # -- policy mutation (persisted atomically when a path is known) -----
    def update_policy(self, mutate: Callable[[dict], None]) -> dict:
        with self._lock:
            candidate = json.loads(json.dumps(self.policy))  # deep copy
            mutate(candidate)
            self.policy = validate_policy(candidate)
            if self.policy_path:
                save_policy(self.policy_path, self.policy)
            return self.policy

    # -- notifications / lock ---------------------------------------------
    def _run_hook(self, command: str, env_extra: dict[str, str]) -> bool:
        if not command:
            return False
        env = dict(os.environ, **env_extra)
        try:
            # No shell: lock_command is parent-configured argv, e.g.
            # "swaylock -f -c 000000". Message text travels via env, never
            # interpolated into a command line.
            subprocess.Popen(shlex.split(command), env=env,
                             stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL)
            return True
        except (OSError, ValueError) as exc:
            log.warning("hook command failed (%r): %s", command, exc)
            return False

    def notify(self, text: str) -> None:
        self.last_message = {"text": text, "ts": time.time()}
        log.info("message for child: %s", text)
        self._run_hook(self.policy["enforcement"]["notify_command"],
                       {"FEATHER_MESSAGE": text})

    def lock(self, reason: str) -> dict:
        mode = self.policy["enforcement"]["lock_mode"]
        self.locked = True
        if mode == "command":
            ran = self._run_hook(
                self.policy["enforcement"]["lock_command"],
                {"FEATHER_LOCK_REASON": reason})
            return {"locked": True, "mode": mode, "command_ran": ran,
                    "reason": reason}
        if mode == "notify":
            self.notify(f"Time to stop: {reason}")
        return {"locked": True, "mode": mode, "command_ran": False,
                "reason": reason}

    # -- watchdog pass ------------------------------------------------------
    def watchdog_pass(self, procs: Optional[list[ProcInfo]] = None) -> list[dict]:
        """One scan. Returns actions taken/would-take. Honours dry-run."""
        enf = self.policy["enforcement"]
        if not enf["watchdog_enabled"]:
            return []
        dry = enf["watchdog_dry_run"]
        actions = []
        for proc in (scan_proc() if procs is None else procs):
            should, reason = watchdog_decision(proc, self.policy)
            if not should:
                continue
            action = {"pid": proc.pid, "exe": proc.exe,
                      "cmdline": proc.cmdline[:3], "reason": reason,
                      "dry_run": dry, "ts": time.time()}
            if dry:
                log.info("[dry-run] would kill pid=%s exe=%s (%s)",
                         proc.pid, proc.exe, reason)
            else:
                action["killed"] = kill_pid(proc.pid)
                log.warning("killed pid=%s exe=%s (%s)",
                            proc.pid, proc.exe, reason)
            actions.append(action)
        with self._lock:
            self.watchdog_log = (self.watchdog_log + actions)[-100:]
        return actions

    def kill_app(self, app_id: str) -> dict:
        """Parent-requested kill of one allowlisted app (by exe). Explicit
        parent action, so dry-run does not block it — safety checks do."""
        app = app_by_id(self.policy, app_id)
        if app is None:
            raise PolicyError(f"unknown app id {app_id!r}")
        killed = []
        for proc in scan_proc():
            if proc.pid <= 1 or proc.pid == os.getpid() or proc.uid == 0:
                continue
            if self.policy.get("child_uid") is not None \
                    and proc.uid != self.policy["child_uid"]:
                continue
            if app["exe"] and _exe_matches(proc, [app["exe"]]):
                if kill_pid(proc.pid):
                    killed.append(proc.pid)
        return {"app_id": app_id, "killed_pids": killed}

    # -- quota / schedule ---------------------------------------------------
    def enforcement_check(self, when: Optional[_dt.datetime] = None) -> dict:
        """Flush focus time, then report + act on schedule/quota breaches.

        Schedule breach -> lock hook. Quota breach -> kill that app
        (unless watchdog dry-run, in which case log only) + notify.
        """
        when = when or _dt.datetime.now()
        self.focus.tick()
        usage = self.db.usage_for_day(UsageDB.today(when))
        result: dict[str, Any] = {
            "schedule_allowed": schedule_allows(self.policy, when),
            "exceeded_apps": exceeded_apps(self.policy, usage),
            "actions": [],
        }
        if not result["schedule_allowed"]:
            result["actions"].append(
                {"type": "lock", **self.lock("outside allowed hours")})
        for app_id in result["exceeded_apps"]:
            if self.policy["enforcement"]["watchdog_dry_run"]:
                log.info("[dry-run] app %s over daily limit; would kill",
                         app_id)
                result["actions"].append(
                    {"type": "quota_kill", "app_id": app_id, "dry_run": True})
            else:
                self.notify(f"Daily limit reached for {app_id}.")
                result["actions"].append(
                    {"type": "quota_kill", "dry_run": False,
                     **self.kill_app(app_id)})
        return result

    def status(self) -> dict:
        usage = self.db.usage_for_day()
        return {
            "ok": True,
            "version": 1,
            "uptime_seconds": round(time.time() - self.started_at, 1),
            "child_user": self.policy["child_user"],
            "coding_stage": self.policy.get("coding_stage", 1),
            "battery_percent": _battery_percent(),
            "focused_app": self.focus.current_app,
            "idle": self.focus.idle,
            "sway_connected": bool(self.sway and self.sway.connected),
            "locked": self.locked,
            "schedule_allowed_now": schedule_allows(
                self.policy, _dt.datetime.now()),
            "watchdog_dry_run":
                self.policy["enforcement"]["watchdog_dry_run"],
            "last_message": self.last_message,
            "apps": quota_status(self.policy, usage),
            "recent_watchdog_actions": self.watchdog_log[-10:],
        }

    def public_policy(self) -> dict:
        """Policy with the API token redacted — never echo the secret."""
        p = json.loads(json.dumps(self.policy))
        if p["api"]["token"]:
            p["api"]["token"] = "***"
        return p


# --------------------------------------------------------------------------
# Local HTTP API (token auth except /health)
# --------------------------------------------------------------------------

def make_handler(agent: Agent) -> type[BaseHTTPRequestHandler]:
    class Handler(BaseHTTPRequestHandler):
        server_version = "FeatherAgent/1"
        protocol_version = "HTTP/1.1"

        def log_message(self, fmt: str, *args: Any) -> None:
            log.debug("%s - %s", self.address_string(), fmt % args)

        # -- helpers ------------------------------------------------------
        def _send(self, code: int, obj: dict) -> None:
            body = json.dumps(obj).encode()
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            # Dashboard is opened from the parent's PC (file:// or another
            # origin) over the tailnet; token auth still gates everything.
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(body)

        def _authorised(self) -> bool:
            token = agent.policy["api"]["token"]
            if not token:
                # No token configured: only safe because default bind is
                # loopback. Refuse non-loopback callers outright.
                return self.client_address[0] in ("127.0.0.1", "::1")
            supplied = self.headers.get("X-Feather-Token", "")
            auth = self.headers.get("Authorization", "")
            if auth.lower().startswith("bearer "):
                supplied = auth[7:].strip()
            # Hash both sides so compare_digest sees equal lengths.
            return hmac.compare_digest(
                hashlib.sha256(supplied.encode()).digest(),
                hashlib.sha256(token.encode()).digest())

        def _body(self) -> dict:
            length = int(self.headers.get("Content-Length") or 0)
            if length <= 0:
                return {}
            if length > 1_000_000:
                raise PolicyError("request body too large")
            data = json.loads(self.rfile.read(length))
            if not isinstance(data, dict):
                raise PolicyError("JSON body must be an object")
            return data

        # -- routing --------------------------------------------------------
        def do_OPTIONS(self) -> None:  # noqa: N802 (CORS preflight)
            self.send_response(204)
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, POST")
            self.send_header("Access-Control-Allow-Headers",
                             "Authorization, Content-Type, X-Feather-Token")
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self) -> None:  # noqa: N802 (http.server API)
            path = urlparse(self.path).path
            if path == "/health":
                return self._send(200, {"ok": True, "service": "feather-agent"})
            if not self._authorised():
                return self._send(401, {"error": "unauthorised"})
            if path == "/status":
                return self._send(200, agent.status())
            if path == "/usage/today":
                usage = agent.db.usage_for_day()
                return self._send(200, {
                    "day": UsageDB.today(),
                    "apps": quota_status(agent.policy, usage),
                    "websites": agent.db.website_usage_for_day(),
                })
            if path == "/policy":
                return self._send(200, agent.public_policy())
            return self._send(404, {"error": f"no such endpoint {path}"})

        def do_POST(self) -> None:  # noqa: N802
            path = urlparse(self.path).path
            if not self._authorised():
                return self._send(401, {"error": "unauthorised"})
            try:
                body = self._body()
                result = self._dispatch_post(path, body)
            except PolicyError as exc:
                return self._send(400, {"error": str(exc)})
            except (ValueError, KeyError, TypeError) as exc:
                return self._send(400, {"error": f"bad request: {exc}"})
            if result is None:
                return self._send(404, {"error": f"no such endpoint {path}"})
            return self._send(200, result)

        def _dispatch_post(self, path: str, body: dict) -> Optional[dict]:
            if path == "/policy/apps":
                return self._policy_apps(body)
            if path == "/policy/websites":
                return self._policy_websites(body)
            if path == "/policy/schedule":
                return self._policy_schedule(body)
            if path == "/policy/coding-stage":
                stage = body.get("stage", body.get("coding_stage"))
                agent.update_policy(
                    lambda p: p.__setitem__("coding_stage", stage))
                return {"ok": True,
                        "coding_stage": agent.policy["coding_stage"]}
            if path == "/actions/kill-app":
                app_id = body.get("app_id") or body.get("appId") \
                    or body.get("app")
                if not app_id:
                    raise PolicyError("app_id is required")
                return agent.kill_app(str(app_id))
            if path == "/actions/lock":
                return agent.lock(str(body.get("reason") or "parent request"))
            if path == "/actions/message":
                text = str(body.get("text") or body.get("message")
                           or "").strip()
                if not text:
                    raise PolicyError("text is required")
                agent.notify(text[:500])
                return {"ok": True, "message": agent.last_message}
            if path == "/actions/idle":
                # swayidle hook: {"idle": true|false}
                agent.focus.set_idle(bool(body.get("idle")))
                return {"ok": True, "idle": agent.focus.idle}
            if path == "/events/website":
                domain = normalise_domain(body.get("domain"), "events/website")
                agent.db.record_website(
                    domain,
                    seconds=float(body.get("seconds") or 0),
                    nbytes=int(body.get("bytes") or 0),
                    allowed=bool(body.get("allowed", True)))
                return {"ok": True, "domain": domain}
            return None

        def _policy_apps(self, body: dict) -> dict:
            """Toggle/limit an app, or upsert a new one:
            {"id": ..., "enabled": bool, "daily_limit_minutes": int|null,
             "name": ..., "exe": ...}  (name/exe only needed for new apps)"""
            app_id = str(body.get("id") or "").strip()
            if not app_id:
                raise PolicyError("id is required")

            def mutate(p: dict) -> None:
                existing = app_by_id(p, app_id)
                if existing is None:
                    if not body.get("exe"):
                        raise PolicyError(
                            "new app requires exe (and should set name)")
                    p["apps"].append({
                        "id": app_id, "name": body.get("name") or app_id,
                        "exe": body["exe"],
                        "enabled": body.get("enabled", True),
                        "daily_limit_minutes":
                            body.get("daily_limit_minutes")})
                    return
                for key in ("enabled", "daily_limit_minutes", "name", "exe"):
                    if key in body:
                        existing[key] = body[key]

            agent.update_policy(mutate)
            return {"ok": True, "app": app_by_id(agent.policy, app_id)}

        def _policy_websites(self, body: dict) -> dict:
            """{"action": "add"|"remove"|"update", "domain": ...,
                "enabled": bool, "daily_limit_minutes": int|null}"""
            action = str(body.get("action") or "add")
            domain = normalise_domain(body.get("domain"), "policy/websites")
            if action not in ("add", "remove", "update"):
                raise PolicyError("action must be add|remove|update")

            def mutate(p: dict) -> None:
                sites = p["websites"]
                existing = next((w for w in sites
                                 if w["domain"] == domain), None)
                if action == "remove":
                    if existing is None:
                        raise PolicyError(f"{domain} is not in the allowlist")
                    sites.remove(existing)
                elif existing is None:
                    sites.append({
                        "domain": domain,
                        "enabled": body.get("enabled", True),
                        "daily_limit_minutes":
                            body.get("daily_limit_minutes")})
                else:
                    for key in ("enabled", "daily_limit_minutes"):
                        if key in body:
                            existing[key] = body[key]

            agent.update_policy(mutate)
            return {"ok": True, "websites": agent.policy["websites"]}

        def _policy_schedule(self, body: dict) -> dict:
            """Replace allowed-hours windows:
            {"windows": [{id,label,enabled,days,start,end}, ...]}
            (also accepts {"schedule": {"windows": [...]}})."""
            windows = body.get("windows")
            if windows is None and isinstance(body.get("schedule"), dict):
                windows = body["schedule"].get("windows")
            if not isinstance(windows, list):
                raise PolicyError("windows must be a list")

            def mutate(p: dict) -> None:
                p["schedule"] = {"windows": windows}

            agent.update_policy(mutate)
            return {"ok": True, "schedule": agent.policy["schedule"]}

    return Handler


def serve(agent: Agent, bind: str, port: int) -> ThreadingHTTPServer:
    if bind not in ("127.0.0.1", "::1", "localhost") \
            and not agent.policy["api"]["token"]:
        raise PolicyError(
            f"refusing to bind {bind} without api.token set — set a token "
            "before exposing the agent on the Tailscale interface")
    server = ThreadingHTTPServer((bind, port), make_handler(agent))
    server.daemon_threads = True
    return server


# --------------------------------------------------------------------------
# Entry point
# --------------------------------------------------------------------------

def main(argv: Optional[list[str]] = None) -> int:
    ap = argparse.ArgumentParser(description="Feather enforcement agent")
    ap.add_argument("--policy", default="/etc/feather/policy.json")
    ap.add_argument("--db", default="/var/lib/feather/usage.db")
    ap.add_argument("--bind", help="override api.bind (e.g. the Tailscale IP)")
    ap.add_argument("--port", type=int, help="override api.port")
    ap.add_argument("--enforce", action="store_true",
                    help="turn watchdog dry-run OFF for this run")
    ap.add_argument("--no-watchdog", action="store_true")
    ap.add_argument("--no-sway", action="store_true")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args(argv)

    logging.basicConfig(
        level=logging.DEBUG if args.verbose else logging.INFO,
        format="%(asctime)s %(levelname)s %(name)s: %(message)s")

    policy = load_policy(args.policy)
    if args.enforce:
        policy["enforcement"]["watchdog_dry_run"] = False
    if args.no_watchdog:
        policy["enforcement"]["watchdog_enabled"] = False
    Path(args.db).parent.mkdir(parents=True, exist_ok=True)
    agent = Agent(policy, UsageDB(args.db), policy_path=args.policy)
    interval = policy["enforcement"]["check_interval_seconds"]

    if not args.no_sway:
        agent.sway = SwayIPC(
            on_focus=lambda app_id, pid: agent.focus.on_focus(app_id))
        threading.Thread(target=agent.sway.run_forever, daemon=True,
                         name="sway-ipc").start()

    def enforcement_loop() -> None:
        while True:
            try:
                agent.watchdog_pass()
                agent.enforcement_check()
            except Exception:  # never let the loop die silently
                log.exception("enforcement pass failed")
            time.sleep(interval)

    threading.Thread(target=enforcement_loop, daemon=True,
                     name="enforcement").start()

    bind = args.bind or policy["api"]["bind"]
    port = args.port or policy["api"]["port"]
    server = serve(agent, bind, port)
    log.info("feather agent listening on %s:%s (watchdog dry-run=%s)",
             bind, port, policy["enforcement"]["watchdog_dry_run"])
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        if agent.sway:
            agent.sway.stop()
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
