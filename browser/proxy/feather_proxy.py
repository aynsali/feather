#!/usr/bin/env python3
"""Feather filtering forward proxy — Python 3 stdlib only.

Sits between the child account and the network (nftables forces the child
uid's egress through here; see ../nftables/feather.nft). It is the layer
that still works if the child uses a different browser than the managed
Firefox: enforcement is by destination domain, not by browser config.

  * HTTPS: HTTP CONNECT tunnelling. The hostname in the CONNECT line is
    checked against the allowlist; TLS itself is never intercepted, so
    there is no MITM CA to install and certificate pinning keeps working.
  * Plain HTTP: absolute-URI forward proxying, with a friendly blocked
    page for non-allowlisted hosts.
  * Every visit is logged (domain, timestamp, bytes, duration, allowed)
    to JSONL, and optionally POSTed to the agent's /events/website so
    per-site usage shows up in the same place as per-app usage.

Allowlist semantics (shared with the Firefox WebsiteFilter exceptions):
an entry "khanacademy.org" allows khanacademy.org AND any subdomain
(www.khanacademy.org, cdn.khanacademy.org). It does NOT allow
notkhanacademy.org or khanacademy.org.evil.example. IP literals are
denied unless the exact IP is listed in the policy.

Run it as a dedicated non-child user (e.g. `feather`) so the nftables
child-uid rules don't block the proxy's own upstream connections.
"""
from __future__ import annotations

import argparse
import ipaddress
import json
import logging
import select
import socket
import socketserver
import threading
import time
import urllib.request
from pathlib import Path
from typing import Optional
from urllib.parse import urlparse

log = logging.getLogger("feather.proxy")

BLOCKED_PAGE = """<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<title>Not on your list yet</title>
<style>body{font-family:system-ui,sans-serif;background:#101418;color:#e8ecef;
display:grid;place-items:center;min-height:100vh;margin:0}
main{max-width:26rem;padding:2rem;text-align:center}
h1{font-size:1.4rem}p{color:#aeb8c2;line-height:1.5}
code{background:#1b2129;padding:.1rem .4rem;border-radius:.3rem}</style>
</head><body><main>
<h1>This site isn't on your list yet</h1>
<p><code>__HOST__</code> hasn't been added by your parent.
If you need it for school or a project, ask them to add it —
it only takes a moment.</p>
</main></body></html>
"""


# --------------------------------------------------------------------------
# Allowlist matching
# --------------------------------------------------------------------------

def normalise_host(host: str) -> str:
    """Lowercase, strip port / trailing dot / brackets. '' if unusable."""
    if not host:
        return ""
    host = host.strip().lower()
    if host.startswith("["):                      # [::1]:443
        host = host[1:].split("]")[0]
    elif host.count(":") == 1:                    # example.com:443
        host = host.split(":")[0]
    return host.rstrip(".")


def _is_ip(host: str) -> bool:
    try:
        ipaddress.ip_address(host)
        return True
    except ValueError:
        return False


def domain_allowed(host: str, allowlist: list[str]) -> bool:
    """True iff `host` equals an allowlisted domain or is its subdomain."""
    host = normalise_host(host)
    if not host or ".." in host or host.startswith(".") or " " in host:
        return False
    for entry in allowlist:
        entry = normalise_host(entry[2:] if entry.startswith("*.") else entry)
        if not entry:
            continue
        if _is_ip(host) or _is_ip(entry):
            if host == entry:        # IPs: exact match only, no subdomains
                return True
            continue
        if host == entry or host.endswith("." + entry):
            return True
    return False


def load_allowlist(policy_path: str | Path) -> list[str]:
    """Enabled website domains from the agent policy JSON."""
    with open(policy_path, encoding="utf-8") as fh:
        policy = json.load(fh)
    domains = []
    for site in policy.get("websites", []):
        if isinstance(site, str):
            domains.append(site)
        elif isinstance(site, dict) and site.get("enabled", True):
            domains.append(str(site.get("domain", "")))
    return [d for d in domains if d]


# --------------------------------------------------------------------------
# Visit logging (JSONL + optional agent ingestion)
# --------------------------------------------------------------------------

class VisitLogger:
    def __init__(self, jsonl_path: Optional[str] = None,
                 agent_url: Optional[str] = None,
                 agent_token: str = ""):
        self.jsonl_path = jsonl_path
        self.agent_url = agent_url.rstrip("/") if agent_url else None
        self.agent_token = agent_token
        self._lock = threading.Lock()
        self.records: list[dict] = []   # kept for tests / status

    def log_visit(self, domain: str, allowed: bool, nbytes: int = 0,
                  duration: float = 0.0, method: str = "") -> dict:
        record = {"ts": time.time(), "domain": normalise_host(domain),
                  "allowed": bool(allowed), "bytes": int(nbytes),
                  "duration_seconds": round(float(duration), 3),
                  "method": method}
        with self._lock:
            self.records.append(record)
            if self.jsonl_path:
                try:
                    with open(self.jsonl_path, "a", encoding="utf-8") as fh:
                        fh.write(json.dumps(record) + "\n")
                except OSError as exc:
                    log.warning("visit log write failed: %s", exc)
        if self.agent_url:
            # Fire-and-forget in a thread: the agent being down must never
            # stall or break the child's browsing. JSONL is the backstop.
            threading.Thread(target=self._post_to_agent, args=(record,),
                             daemon=True).start()
        log.info("%s %s (%s, %d bytes, %.1fs)",
                 "ALLOW" if allowed else "BLOCK", record["domain"],
                 method, nbytes, duration)
        return record

    def _post_to_agent(self, record: dict) -> None:
        try:
            req = urllib.request.Request(
                self.agent_url + "/events/website",
                data=json.dumps({
                    "domain": record["domain"],
                    "seconds": record["duration_seconds"],
                    "bytes": record["bytes"],
                    "allowed": record["allowed"],
                }).encode(),
                headers={"Content-Type": "application/json",
                         "X-Feather-Token": self.agent_token})
            urllib.request.urlopen(req, timeout=3).read()
        except Exception as exc:  # noqa: BLE001 - best-effort ingestion
            log.debug("agent ingestion failed: %s", exc)


# --------------------------------------------------------------------------
# Proxy server
# --------------------------------------------------------------------------

def _relay(a: socket.socket, b: socket.socket,
           idle_timeout: float = 120.0) -> int:
    """Bidirectional copy until either side closes. Returns total bytes."""
    total = 0
    sockets = [a, b]
    while True:
        try:
            readable, _, _ = select.select(sockets, [], [], idle_timeout)
        except (OSError, ValueError):
            break
        if not readable:
            break
        for src in readable:
            dst = b if src is a else a
            try:
                data = src.recv(65536)
            except OSError:
                data = b""
            if not data:
                return total
            total += len(data)
            try:
                dst.sendall(data)
            except OSError:
                return total


class ProxyHandler(socketserver.BaseRequestHandler):
    # Set by make_server().
    allowlist: list[str] = []
    logger: VisitLogger = VisitLogger()
    upstream_timeout: float = 15.0

    def handle(self) -> None:
        self.request.settimeout(30.0)
        try:
            request_line, headers, rest = self._read_head()
        except (OSError, ValueError):
            return
        if not request_line:
            return
        parts = request_line.split(" ", 2)
        if len(parts) != 3:
            return self._send_simple(400, "Bad Request", "Malformed request.")
        method, target, _version = parts
        if method.upper() == "CONNECT":
            self._handle_connect(target)
        else:
            self._handle_http(method, target, headers, rest)

    # -- parsing ------------------------------------------------------------
    def _read_head(self) -> tuple[str, dict[str, str], bytes]:
        buf = b""
        while b"\r\n\r\n" not in buf and len(buf) < 65536:
            chunk = self.request.recv(4096)
            if not chunk:
                break
            buf += chunk
        head, _, rest = buf.partition(b"\r\n\r\n")
        lines = head.decode("iso-8859-1", "replace").split("\r\n")
        headers: dict[str, str] = {}
        for line in lines[1:]:
            if ":" in line:
                k, v = line.split(":", 1)
                headers[k.strip().lower()] = v.strip()
        return (lines[0] if lines else ""), headers, rest

    def _send_simple(self, code: int, reason: str, body: str,
                     content_type: str = "text/html; charset=utf-8") -> None:
        payload = body.encode()
        self.request.sendall(
            f"HTTP/1.1 {code} {reason}\r\nContent-Type: {content_type}\r\n"
            f"Content-Length: {len(payload)}\r\nConnection: close\r\n\r\n"
            .encode() + payload)

    # -- CONNECT (HTTPS tunnelling, hostname checked, TLS untouched) -------
    def _handle_connect(self, target: str) -> None:
        host = normalise_host(target)
        port = 443
        if ":" in target and not target.startswith("["):
            try:
                port = int(target.rsplit(":", 1)[1])
            except ValueError:
                pass
        started = time.monotonic()
        if not domain_allowed(host, self.allowlist):
            self.logger.log_visit(host, allowed=False, method="CONNECT")
            return self._send_simple(
                403, "Forbidden",
                BLOCKED_PAGE.replace('__HOST__', host or target))
        try:
            upstream = socket.create_connection((host, port),
                                                timeout=self.upstream_timeout)
        except OSError as exc:
            self.logger.log_visit(host, allowed=True, method="CONNECT")
            return self._send_simple(502, "Bad Gateway",
                                     f"Could not reach {host}: {exc}",
                                     "text/plain")
        self.request.sendall(b"HTTP/1.1 200 Connection Established\r\n\r\n")
        self.request.settimeout(None)
        upstream.settimeout(None)
        nbytes = _relay(self.request, upstream)
        upstream.close()
        self.logger.log_visit(host, allowed=True, nbytes=nbytes,
                              duration=time.monotonic() - started,
                              method="CONNECT")

    # -- plain HTTP forward ---------------------------------------------------
    def _handle_http(self, method: str, target: str,
                     headers: dict[str, str], rest: bytes) -> None:
        parsed = urlparse(target)
        if parsed.scheme not in ("http", "") or not parsed.hostname:
            # Origin-form request (no absolute URI): use Host header.
            host = normalise_host(headers.get("host", ""))
            path = target or "/"
            port = 80
        else:
            host = normalise_host(parsed.hostname)
            port = parsed.port or 80
            path = parsed.path or "/"
            if parsed.query:
                path += "?" + parsed.query
        started = time.monotonic()
        if not domain_allowed(host, self.allowlist):
            self.logger.log_visit(host, allowed=False, method=method)
            return self._send_simple(403, "Forbidden",
                                     BLOCKED_PAGE.replace('__HOST__', host))
        # Read request body if present.
        body = rest
        try:
            length = int(headers.get("content-length") or 0)
        except ValueError:
            length = 0
        while len(body) < length:
            chunk = self.request.recv(min(65536, length - len(body)))
            if not chunk:
                break
            body += chunk
        # Rebuild in origin form; strip hop-by-hop / proxy headers and
        # force Connection: close so the response end is unambiguous.
        fwd_headers = {k: v for k, v in headers.items()
                       if k not in ("proxy-connection", "proxy-authorization",
                                    "connection", "keep-alive")}
        fwd_headers["host"] = host if port == 80 else f"{host}:{port}"
        fwd_headers["connection"] = "close"
        request = (f"{method} {path} HTTP/1.1\r\n"
                   + "".join(f"{k}: {v}\r\n" for k, v in fwd_headers.items())
                   + "\r\n").encode("iso-8859-1") + body[:length]
        try:
            upstream = socket.create_connection((host, port),
                                                timeout=self.upstream_timeout)
        except OSError as exc:
            self.logger.log_visit(host, allowed=True, method=method)
            return self._send_simple(502, "Bad Gateway",
                                     f"Could not reach {host}: {exc}",
                                     "text/plain")
        upstream.sendall(request)
        self.request.settimeout(None)
        upstream.settimeout(None)
        nbytes = _relay(self.request, upstream)
        upstream.close()
        self.logger.log_visit(host, allowed=True, nbytes=nbytes,
                              duration=time.monotonic() - started,
                              method=method)


class ProxyServer(socketserver.ThreadingTCPServer):
    daemon_threads = True
    allow_reuse_address = True


def make_server(bind: str, port: int, allowlist: list[str],
                logger: Optional[VisitLogger] = None) -> ProxyServer:
    handler = type("BoundProxyHandler", (ProxyHandler,), {
        "allowlist": list(allowlist),
        "logger": logger or VisitLogger(),
    })
    return ProxyServer((bind, port), handler)


def main(argv: Optional[list[str]] = None) -> int:
    ap = argparse.ArgumentParser(description="Feather filtering proxy")
    ap.add_argument("--policy", default="/etc/feather/policy.json",
                    help="agent policy JSON (website allowlist source)")
    ap.add_argument("--bind", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3128)
    ap.add_argument("--log", default="/var/lib/feather/visits.jsonl")
    ap.add_argument("--agent-url", default="http://127.0.0.1:8765")
    ap.add_argument("--agent-token", default="",
                    help="agent API token (prefer FEATHER_AGENT_TOKEN env)")
    ap.add_argument("--no-agent", action="store_true",
                    help="don't POST visits to the agent, JSONL only")
    args = ap.parse_args(argv)

    logging.basicConfig(level=logging.INFO,
                        format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    import os
    token = args.agent_token or os.environ.get("FEATHER_AGENT_TOKEN", "")
    allowlist = load_allowlist(args.policy)
    logger = VisitLogger(
        jsonl_path=args.log,
        agent_url=None if args.no_agent else args.agent_url,
        agent_token=token)
    server = make_server(args.bind, args.port, allowlist, logger)
    log.info("feather proxy on %s:%s, allowlist=%s",
             args.bind, args.port, allowlist)
    # NOTE: allowlist is loaded once at start. Restart/reload the proxy
    # after policy website changes (the install slice wires this to the
    # service manager), or front it with a SIGHUP reload in a later rev.
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
