#!/usr/bin/env python3
"""Feather agent tests. Run:  python3 -m unittest discover -s tests -v
(from the agent/ directory) or python3 tests/test_agent.py"""
import datetime as dt
import json
import os
import sys
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import feather_agent as fa  # noqa: E402


def base_policy(**overrides):
    p = {
        "version": 1, "child_user": "child", "child_uid": 1001,
        "apps": [
            {"id": "org.mozilla.firefox", "name": "Firefox",
             "exe": "/usr/bin/firefox", "enabled": True,
             "daily_limit_minutes": 60},
            {"id": "game", "name": "Game", "exe": "/usr/bin/game",
             "enabled": False, "daily_limit_minutes": 30},
            {"id": "reader", "name": "Reader", "exe": "/usr/bin/reader",
             "enabled": True, "daily_limit_minutes": None},
        ],
        "websites": [{"domain": "khanacademy.org", "enabled": True,
                      "daily_limit_minutes": 60}],
        "schedule": {"windows": [
            {"days": [0, 1, 2, 3, 4], "start": "07:00", "end": "20:00"}]},
        "enforcement": {"watchdog_dry_run": True, "lock_mode": "notify"},
        "api": {"bind": "127.0.0.1", "port": 8765, "token": "test-token"},
    }
    p.update(overrides)
    return fa.validate_policy(p)


class PolicyValidationTests(unittest.TestCase):
    def test_valid_policy_normalised(self):
        p = base_policy()
        self.assertEqual(p["apps"][0]["daily_limit_minutes"], 60)
        self.assertTrue(p["enforcement"]["watchdog_dry_run"])
        self.assertIn("sway", p["system_whitelist"])  # default filled

    def test_example_file_is_valid_and_safe_by_default(self):
        path = Path(__file__).parent.parent / "policy.example.json"
        p = fa.load_policy(path)
        self.assertTrue(p["enforcement"]["watchdog_dry_run"],
                        "example must default to dry-run ON")
        self.assertEqual(p["enforcement"]["lock_mode"], "notify")
        self.assertEqual(p["api"]["bind"], "127.0.0.1")

    def test_rejects_unknown_key(self):
        with self.assertRaises(fa.PolicyError):
            fa.validate_policy({"apps": [], "allow_everything": True})

    def test_rejects_duplicate_app_and_bad_limit(self):
        with self.assertRaises(fa.PolicyError):
            base_policy(apps=[{"id": "a", "exe": "/bin/a"},
                              {"id": "a", "exe": "/bin/b"}])
        with self.assertRaises(fa.PolicyError):
            base_policy(apps=[{"id": "a", "exe": "/bin/a",
                               "daily_limit_minutes": -5}])
        with self.assertRaises(fa.PolicyError):
            base_policy(apps=[{"id": "a", "exe": "/bin/a",
                               "daily_limit_minutes": "60"}])

    def test_rejects_bad_domain_and_schedule(self):
        with self.assertRaises(fa.PolicyError):
            base_policy(websites=[{"domain": "not a domain"}])
        with self.assertRaises(fa.PolicyError):
            base_policy(schedule={"windows": [
                {"days": [7], "start": "07:00", "end": "20:00"}]})
        with self.assertRaises(fa.PolicyError):  # overnight unsupported
            base_policy(schedule={"windows": [
                {"days": [1], "start": "20:00", "end": "07:00"}]})

    def test_domain_normalisation(self):
        p = base_policy(websites=["HTTPS://*.KhanAcademy.org/path"])
        self.assertEqual(p["websites"][0]["domain"], "khanacademy.org")

    def test_lock_command_required_for_command_mode(self):
        with self.assertRaises(fa.PolicyError):
            base_policy(enforcement={"lock_mode": "command",
                                     "lock_command": ""})


class ScheduleAndQuotaTests(unittest.TestCase):
    def test_schedule_windows(self):
        p = base_policy()
        mon_10am = dt.datetime(2026, 12, 28, 10, 0)   # Monday
        mon_9pm = dt.datetime(2026, 12, 28, 21, 0)
        sat_10am = dt.datetime(2026, 12, 26, 10, 0)   # Saturday
        self.assertEqual(mon_10am.weekday(), 0)
        self.assertTrue(fa.schedule_allows(p, mon_10am))
        self.assertFalse(fa.schedule_allows(p, mon_9pm))
        self.assertFalse(fa.schedule_allows(p, sat_10am))

    def test_no_windows_means_always_allowed(self):
        p = base_policy(schedule={"windows": []})
        self.assertTrue(fa.schedule_allows(p, dt.datetime(2026, 1, 1, 3, 0)))

    def test_quota_status_and_exceeded(self):
        p = base_policy()
        usage = {"org.mozilla.firefox": 3600.0, "reader": 99999.0,
                 "game": 99999.0}
        status = {q["id"]: q for q in fa.quota_status(p, usage)}
        self.assertTrue(status["org.mozilla.firefox"]["exceeded"])
        self.assertEqual(status["org.mozilla.firefox"]["remaining_seconds"], 0)
        self.assertFalse(status["reader"]["exceeded"])  # unlimited
        # disabled app over limit is not quota-killed (watchdog handles it)
        self.assertEqual(fa.exceeded_apps(p, usage), ["org.mozilla.firefox"])


class UsageAccountingTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = fa.UsageDB(Path(self.tmp.name) / "usage.db")

    def tearDown(self):
        self.db.close()
        self.tmp.cleanup()

    def test_focus_seconds_accumulate_by_day(self):
        self.db.add_focus_seconds("firefox", 90, day="2026-12-29")
        self.db.add_focus_seconds("firefox", 30, day="2026-12-29")
        self.db.add_focus_seconds("firefox", 10, day="2026-12-30")
        self.db.add_focus_seconds("firefox", -5, day="2026-12-29")  # ignored
        self.assertEqual(self.db.usage_for_day("2026-12-29"),
                         {"firefox": 120.0})
        self.assertEqual(self.db.usage_for_day("2026-12-30"),
                         {"firefox": 10.0})

    def test_website_events_aggregate(self):
        self.db.record_website("khanacademy.org", seconds=120, nbytes=1000)
        self.db.record_website("khanacademy.org", seconds=60, nbytes=500)
        self.db.record_website("evil.example", allowed=False)
        rows = {r["domain"]: r for r in self.db.website_usage_for_day()}
        self.assertEqual(rows["khanacademy.org"]["seconds"], 180.0)
        self.assertEqual(rows["khanacademy.org"]["visits"], 2)
        self.assertEqual(rows["evil.example"]["allowed_visits"], 0)

    def test_focus_tracker_excludes_idle(self):
        credited = {}
        tracker = fa.FocusTracker(
            credit=lambda app, s: credited.__setitem__(
                app, credited.get(app, 0) + s))
        tracker.on_focus("firefox", now=100.0)
        tracker.on_focus("reader", now=160.0)     # firefox +60
        tracker.set_idle(True, now=190.0)         # reader +30, then idle
        tracker.set_idle(False, now=400.0)        # idle span: no credit
        tracker.on_focus(None, now=430.0)         # reader +30 more
        self.assertEqual(credited, {"firefox": 60.0, "reader": 60.0})

    def test_focus_tracker_caps_suspend_gap(self):
        credited = []
        tracker = fa.FocusTracker(
            credit=lambda app, s: credited.append(s),
            max_credit_seconds=120.0)
        tracker.on_focus("firefox", now=0.0)
        tracker.tick(now=3600.0)  # laptop slept an hour: credit capped
        self.assertEqual(credited, [120.0])


class WatchdogTests(unittest.TestCase):
    def setUp(self):
        self.policy = base_policy()

    def proc(self, **kw):
        defaults = dict(pid=4242, ppid=1, uid=1001,
                        exe="/usr/bin/unknown-thing",
                        cmdline=["/usr/bin/unknown-thing"])
        defaults.update(kw)
        return fa.ProcInfo(**defaults)

    def test_unknown_child_process_would_be_killed(self):
        kill, _ = fa.watchdog_decision(self.proc(), self.policy, own_pid=999)
        self.assertTrue(kill)

    def test_allowlisted_and_whitelisted_survive(self):
        for exe in ("/usr/bin/firefox", "/usr/bin/sway",
                    "/usr/bin/pipewire"):
            kill, _ = fa.watchdog_decision(
                self.proc(exe=exe, cmdline=[exe]), self.policy, own_pid=999)
            self.assertFalse(kill, exe)

    def test_disabled_app_is_killed(self):
        kill, _ = fa.watchdog_decision(
            self.proc(exe="/usr/bin/game", cmdline=["/usr/bin/game"]),
            self.policy, own_pid=999)
        self.assertTrue(kill)

    def test_never_kills_pid1_kernel_root_self_or_other_users(self):
        cases = [
            self.proc(pid=1, exe="/sbin/init"),
            self.proc(pid=2, exe="", cmdline=[]),          # kernel thread
            self.proc(uid=0),                              # root-owned
            self.proc(uid=1000),                           # not the child
        ]
        for proc in cases:
            kill, _ = fa.watchdog_decision(proc, self.policy, own_pid=999)
            self.assertFalse(kill, proc)
        kill, _ = fa.watchdog_decision(self.proc(pid=999), self.policy,
                                       own_pid=999)
        self.assertFalse(kill)

    def test_dry_run_pass_kills_nothing_but_reports(self):
        with tempfile.TemporaryDirectory() as tmp:
            agent = fa.Agent(self.policy, fa.UsageDB(Path(tmp) / "u.db"))
            actions = agent.watchdog_pass(procs=[
                self.proc(), self.proc(pid=4243, exe="/usr/bin/firefox",
                                       cmdline=["/usr/bin/firefox"])])
            self.assertEqual(len(actions), 1)
            self.assertTrue(actions[0]["dry_run"])
            self.assertNotIn("killed", actions[0])


class SwayEventTests(unittest.TestCase):
    def test_parse_focus_event(self):
        payload = {"change": "focus",
                   "container": {"app_id": "org.mozilla.firefox", "pid": 123}}
        self.assertEqual(fa.parse_window_event(payload),
                         ("org.mozilla.firefox", 123))

    def test_xwayland_fallback_and_non_focus_ignored(self):
        payload = {"change": "focus", "container": {
            "app_id": None, "pid": 5,
            "window_properties": {"class": "Steam"}}}
        self.assertEqual(fa.parse_window_event(payload), ("Steam", 5))
        self.assertIsNone(fa.parse_window_event({"change": "title",
                                                 "container": {}}))


class ApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.policy_path = Path(cls.tmp.name) / "policy.json"
        fa.save_policy(cls.policy_path, base_policy())
        cls.agent = fa.Agent(fa.load_policy(cls.policy_path),
                             fa.UsageDB(Path(cls.tmp.name) / "usage.db"),
                             policy_path=cls.policy_path)
        cls.server = fa.serve(cls.agent, "127.0.0.1", 0)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever,
                                      daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.tmp.cleanup()

    def call(self, method, path, body=None, token="test-token"):
        req = urllib.request.Request(
            f"http://127.0.0.1:{self.port}{path}", method=method,
            data=None if body is None else json.dumps(body).encode(),
            headers={"Content-Type": "application/json",
                     **({"X-Feather-Token": token} if token else {})})
        try:
            with urllib.request.urlopen(req, timeout=5) as resp:
                return resp.status, json.loads(resp.read())
        except urllib.error.HTTPError as e:
            return e.code, json.loads(e.read())

    def test_health_is_open_rest_requires_token(self):
        self.assertEqual(self.call("GET", "/health", token=None)[0], 200)
        self.assertEqual(self.call("GET", "/status", token=None)[0], 401)
        self.assertEqual(self.call("GET", "/status", token="wrong")[0], 401)
        code, body = self.call("GET", "/status")
        self.assertEqual(code, 200)
        self.assertTrue(body["watchdog_dry_run"])

    def test_policy_token_redacted(self):
        code, body = self.call("GET", "/policy")
        self.assertEqual(code, 200)
        self.assertEqual(body["api"]["token"], "***")

    def test_toggle_app_and_persistence(self):
        code, body = self.call("POST", "/policy/apps",
                               {"id": "game", "enabled": True,
                                "daily_limit_minutes": 45})
        self.assertEqual(code, 200)
        self.assertTrue(body["app"]["enabled"])
        on_disk = fa.load_policy(self.policy_path)
        self.assertTrue(fa.app_by_id(on_disk, "game")["enabled"])

    def test_website_add_remove_and_bad_domain(self):
        code, _ = self.call("POST", "/policy/websites",
                            {"action": "add", "domain": "wikipedia.org"})
        self.assertEqual(code, 200)
        code, body = self.call("POST", "/policy/websites",
                               {"action": "remove", "domain": "wikipedia.org"})
        self.assertEqual(code, 200)
        self.assertNotIn("wikipedia.org",
                         [w["domain"] for w in body["websites"]])
        code, _ = self.call("POST", "/policy/websites",
                            {"action": "add", "domain": "not a domain"})
        self.assertEqual(code, 400)

    def test_message_lock_and_website_event(self):
        code, body = self.call("POST", "/actions/message",
                               {"text": "Dinner in 10 minutes"})
        self.assertEqual((code, body["message"]["text"]),
                         (200, "Dinner in 10 minutes"))
        code, body = self.call("POST", "/actions/lock",
                               {"reason": "bedtime"})
        self.assertEqual(code, 200)
        self.assertEqual(body["mode"], "notify")  # example-safe default
        code, _ = self.call("POST", "/events/website",
                            {"domain": "khanacademy.org", "seconds": 300,
                             "bytes": 12345})
        self.assertEqual(code, 200)
        code, body = self.call("GET", "/usage/today")
        self.assertEqual(code, 200)
        domains = {w["domain"]: w for w in body["websites"]}
        self.assertGreaterEqual(domains["khanacademy.org"]["seconds"], 300)

    def test_schedule_and_coding_stage_endpoints(self):
        code, body = self.call("POST", "/policy/schedule", {"windows": [
            {"id": "weekday", "label": "School days", "enabled": False,
             "days": [0, 1, 2, 3, 4], "start": "07:00", "end": "20:00"}]})
        self.assertEqual(code, 200)
        self.assertFalse(body["schedule"]["windows"][0]["enabled"])
        code, body = self.call("POST", "/policy/coding-stage",
                               {"stage": 3})
        self.assertEqual((code, body["coding_stage"]), (200, 3))
        code, _ = self.call("POST", "/policy/coding-stage", {"stage": 9})
        self.assertEqual(code, 400)
        code, body = self.call("GET", "/status")
        self.assertEqual(body["coding_stage"], 3)

    def test_unknown_endpoint_404(self):
        self.assertEqual(self.call("GET", "/nope")[0], 404)

    def test_refuses_non_loopback_bind_without_token(self):
        policy = base_policy(api={"bind": "100.64.0.2", "port": 8765,
                                  "token": ""})
        with tempfile.TemporaryDirectory() as tmp:
            agent = fa.Agent(policy, fa.UsageDB(Path(tmp) / "u.db"))
            with self.assertRaises(fa.PolicyError):
                fa.serve(agent, "100.64.0.2", 0)


if __name__ == "__main__":
    unittest.main()
