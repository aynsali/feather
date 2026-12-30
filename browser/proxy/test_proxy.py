#!/usr/bin/env python3
"""Feather proxy tests: allowlist matching + live proxy behaviour against
a local upstream. Run: python3 -m unittest test_proxy -v (from proxy/)"""
import json
import socket
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import feather_proxy as fp  # noqa: E402

ALLOW = ["khanacademy.org", "wikipedia.org", "127.0.0.1"]


class DomainMatchingTests(unittest.TestCase):
    def test_exact_and_subdomain_allowed(self):
        for host in ("khanacademy.org", "www.khanacademy.org",
                     "cdn.assets.khanacademy.org", "KHANACADEMY.ORG",
                     "www.khanacademy.org:443", "khanacademy.org."):
            self.assertTrue(fp.domain_allowed(host, ALLOW), host)

    def test_lookalikes_denied(self):
        for host in ("notkhanacademy.org", "khanacademy.org.evil.example",
                     "evil-khanacademy.org", "khanacademy.com",
                     "wikipedia.org.attacker.io", "", ".khanacademy.org",
                     "khan academy.org"):
            self.assertFalse(fp.domain_allowed(host, ALLOW), host)

    def test_ip_literals_exact_only(self):
        self.assertTrue(fp.domain_allowed("127.0.0.1", ALLOW))
        self.assertFalse(fp.domain_allowed("127.0.0.2", ALLOW))
        # A domain entry never allows an IP, and vice versa.
        self.assertFalse(fp.domain_allowed("93.184.216.34", ALLOW))

    def test_load_allowlist_skips_disabled(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "policy.json"
            p.write_text(json.dumps({"websites": [
                {"domain": "khanacademy.org", "enabled": True},
                {"domain": "blocked.example", "enabled": False},
                "wikipedia.org"]}))
            self.assertEqual(fp.load_allowlist(p),
                             ["khanacademy.org", "wikipedia.org"])


class _Upstream(BaseHTTPRequestHandler):
    def do_GET(self):  # noqa: N802
        body = b"hello from upstream"
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


class ProxyIntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.upstream = ThreadingHTTPServer(("127.0.0.1", 0), _Upstream)
        cls.upstream_port = cls.upstream.server_address[1]
        threading.Thread(target=cls.upstream.serve_forever,
                         daemon=True).start()
        cls.logger = fp.VisitLogger()
        cls.proxy = fp.make_server("127.0.0.1", 0, ALLOW, cls.logger)
        cls.proxy_port = cls.proxy.server_address[1]
        threading.Thread(target=cls.proxy.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.proxy.shutdown()
        cls.upstream.shutdown()

    def raw_request(self, request: bytes) -> bytes:
        with socket.create_connection(("127.0.0.1", self.proxy_port),
                                      timeout=5) as sock:
            sock.sendall(request)
            chunks = []
            while True:
                data = sock.recv(65536)
                if not data:
                    break
                chunks.append(data)
            return b"".join(chunks)

    def test_allowed_http_is_forwarded_and_logged(self):
        resp = self.raw_request(
            f"GET http://127.0.0.1:{self.upstream_port}/page HTTP/1.1\r\n"
            f"Host: 127.0.0.1:{self.upstream_port}\r\n\r\n".encode())
        self.assertIn(b"200", resp.split(b"\r\n")[0])
        self.assertIn(b"hello from upstream", resp)
        self.assertTrue(any(r["domain"] == "127.0.0.1" and r["allowed"]
                            for r in self.logger.records))

    def test_blocked_http_gets_friendly_page(self):
        resp = self.raw_request(
            b"GET http://evil.example/ HTTP/1.1\r\nHost: evil.example\r\n\r\n")
        self.assertIn(b"403", resp.split(b"\r\n")[0])
        self.assertIn(b"isn't on your list", resp)
        self.assertTrue(any(r["domain"] == "evil.example"
                            and not r["allowed"]
                            for r in self.logger.records))

    def test_blocked_connect_gets_403(self):
        resp = self.raw_request(
            b"CONNECT evil.example:443 HTTP/1.1\r\n"
            b"Host: evil.example:443\r\n\r\n")
        self.assertIn(b"403", resp.split(b"\r\n")[0])

    def test_allowed_connect_tunnels(self):
        with socket.create_connection(("127.0.0.1", self.proxy_port),
                                      timeout=5) as sock:
            sock.sendall(
                f"CONNECT 127.0.0.1:{self.upstream_port} HTTP/1.1\r\n"
                f"Host: 127.0.0.1:{self.upstream_port}\r\n\r\n".encode())
            head = b""
            while b"\r\n\r\n" not in head:
                head += sock.recv(4096)
            self.assertIn(b"200 Connection Established", head)
            sock.sendall(b"GET / HTTP/1.1\r\nHost: x\r\n"
                         b"Connection: close\r\n\r\n")
            body = b""
            while True:
                data = sock.recv(65536)
                if not data:
                    break
                body += data
            self.assertIn(b"hello from upstream", body)


if __name__ == "__main__":
    unittest.main()
