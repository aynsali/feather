#!/usr/bin/env python3
"""Tests for feather_learn.py. Run: python3 -m unittest test_learn -v

Uses the real ../learn-roadmap/chapters.json (Science main roadmap) and a
temporary state file per test; never touches ~/.local/share/feather.
"""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
CLI = HERE / "feather_learn.py"
sys.path.insert(0, str(HERE))
import feather_learn  # noqa: E402


class LearnTestCase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.state = Path(self.tmp.name) / "state.json"
        self.today = "2026-12-30"

    def tearDown(self):
        self.tmp.cleanup()

    def run_cli(self, *args, today=None, expect=0):
        cmd = [sys.executable, str(CLI), "--state", str(self.state),
               "--today", today or self.today, *args]
        proc = subprocess.run(cmd, capture_output=True, text=True)
        self.assertEqual(proc.returncode, expect,
                         f"{cmd}\nstdout={proc.stdout}\nstderr={proc.stderr}")
        out = proc.stdout if expect == 0 else proc.stderr
        return json.loads(out) if out.strip() else {}

    def init(self):
        return self.run_cli("init")


class TestRoadmapAndSplit(unittest.TestCase):
    def test_main_roadmap_totals(self):
        subjects = feather_learn.load_roadmap(feather_learn.DEFAULT_ROADMAP)
        totals = feather_learn.roadmap_totals(subjects)
        self.assertEqual(totals, {"subjects": 15, "chapters": 253,
                                  "chapter_points": 7870, "boss_points": 1500,
                                  "total_points": 9370})
        self.assertIn("physics", subjects)
        self.assertIn("islamic-studies", subjects)
        self.assertNotIn("history", subjects)  # humanities, not main roadmap

    def test_split_sums_exactly(self):
        for total in (15, 20, 25, 30, 40, 50, 60, 100):
            split = feather_learn.split_points(total)
            self.assertEqual(sum(split.values()), total, (total, split))
        self.assertEqual(feather_learn.split_points(20),
                         {"lesson": 10, "quiz": 5, "notes": 3, "revision": 2})
        self.assertEqual(feather_learn.split_points(50),
                         {"lesson": 25, "quiz": 13, "notes": 6, "revision": 6})


class TestInitStatus(LearnTestCase):
    def test_status_before_init_errors(self):
        err = self.run_cli("status", expect=1)
        self.assertIn("init", err["error"])

    def test_init_idempotent_and_force(self):
        first = self.init()
        self.assertTrue(first["initialised"])
        self.assertEqual(first["roadmap"]["chapters"], 253)
        self.run_cli("gift", "10", "--reason", "test")
        again = self.init()
        self.assertFalse(again["initialised"])
        self.assertEqual(again["points"], 10)  # not wiped
        forced = self.run_cli("init", "--force")
        self.assertTrue(forced["initialised"])
        self.assertEqual(self.run_cli("status")["points"], 0)

    def test_status_shape_for_shell(self):
        self.init()
        status = self.run_cli("status")
        self.assertEqual(status["points"], 0)
        self.assertEqual(status["streak"]["current"], 0)
        self.assertFalse(status["daily_quest"]["complete"])
        self.assertEqual(status["unlocked_misc"], [])
        self.assertEqual(status["build"]["current_stage"], 1)
        self.assertEqual(len(status["build"]["stages"]), 4)
        self.assertTrue(status["build"]["stages"][0]["unlocked"])
        self.assertFalse(status["build"]["stages"][1]["unlocked"])
        self.assertEqual(len(status["subjects"]), 15)
        maths = next(s for s in status["subjects"] if s["id"] == "mathematics")
        self.assertEqual((maths["chapters_total"], maths["points_max"],
                          maths["next_chapter"]), (17, 850, 1))

    def test_subjects_and_chapters(self):
        self.init()
        subjects = self.run_cli("subjects")["subjects"]
        self.assertEqual(len(subjects), 15)
        chapters = self.run_cli("chapters", "physics")["chapters"]
        self.assertEqual(len(chapters), 13)
        self.assertTrue(chapters[0]["unlocked"])
        self.assertFalse(chapters[1]["unlocked"])
        self.assertEqual(sum(chapters[0]["split"].values()), chapters[0]["points"])
        self.assertIn("unknown subject",
                      self.run_cli("chapters", "history", expect=1)["error"])


class TestComplete(LearnTestCase):
    def setUp(self):
        super().setUp()
        self.init()

    def test_lesson_awards_split_once(self):
        # mathematics ch1 = 50 pts -> lesson 25
        r = self.run_cli("complete", "mathematics", "1", "--part", "lesson")
        self.assertEqual((r["points_awarded"], r["points"]), (25, 25))
        again = self.run_cli("complete", "mathematics", "1", "--part", "lesson")
        self.assertTrue(again["already_completed"])
        self.assertEqual((again["points_awarded"], again["points"]), (0, 25))

    def test_quiz_needs_passing_score_and_unlocks_next(self):
        self.assertIn("--score", self.run_cli(
            "complete", "mathematics", "1", "--part", "quiz", expect=1)["error"])
        self.assertIn("below the pass mark", self.run_cli(
            "complete", "mathematics", "1", "--part", "quiz",
            "--score", "59", expect=1)["error"])
        r = self.run_cli("complete", "mathematics", "1", "--part", "quiz",
                         "--score", "60")
        self.assertEqual(r["points_awarded"], 13)  # 25% of 50, largest remainder
        self.assertEqual(r["unlocked_next_chapter"], 2)
        chapters = self.run_cli("chapters", "mathematics")["chapters"]
        self.assertTrue(chapters[1]["unlocked"])
        self.assertEqual(chapters[0]["parts"]["quiz"]["score"], 60)

    def test_locked_chapter_rejected(self):
        err = self.run_cli("complete", "mathematics", "2", "--part", "lesson",
                           expect=1)
        self.assertIn("locked", err["error"])
        self.assertEqual(self.run_cli("status")["points"], 0)

    def test_unknown_chapter_rejected(self):
        self.assertIn("no chapter 99", self.run_cli(
            "complete", "mathematics", "99", "--part", "lesson",
            expect=1)["error"])

    def test_all_four_parts_sum_to_chapter_points(self):
        total = 0
        for part, extra in (("lesson", []), ("quiz", ["--score", "80"]),
                            ("notes", []), ("revision", [])):
            total += self.run_cli("complete", "bangla-sahitya", "1",
                                  "--part", part, *extra)["points_awarded"]
        self.assertEqual(total, 20)  # bangla-sahitya chapters are 20 pts
        chapters = self.run_cli("chapters", "bangla-sahitya")["chapters"]
        self.assertTrue(chapters[0]["completed"])


class TestSpendGift(LearnTestCase):
    def setUp(self):
        super().setUp()
        self.init()

    def test_spend_requires_balance_and_charges_once(self):
        self.assertIn("not enough points", self.run_cli(
            "spend", "video:space", "50", expect=1)["error"])
        self.run_cli("gift", "80", "--reason", "helped at home")
        r = self.run_cli("spend", "video:space", "50")
        self.assertEqual(r["points"], 30)
        self.assertEqual(r["unlocked_misc"][0]["item"], "video:space")
        self.assertIn("already unlocked", self.run_cli(
            "spend", "video:space", "50", expect=1)["error"])
        self.assertEqual(self.run_cli("status")["points"], 30)

    def test_gift_needs_reason_and_positive_points(self):
        proc = subprocess.run(
            [sys.executable, str(CLI), "--state", str(self.state),
             "gift", "10"], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 2)  # argparse: --reason required
        self.assertIn("positive", self.run_cli(
            "gift", "0", "--reason", "x", expect=1)["error"])
        r = self.run_cli("gift", "15", "--reason", "good revision")
        self.assertEqual(r["points"], 15)


class TestDailyQuestAndStreak(LearnTestCase):
    def setUp(self):
        super().setUp()
        self.init()

    def do_quest(self, today, subject="mathematics", chapter="1"):
        for part, extra in (("lesson", []), ("quiz", ["--score", "90"]),
                            ("revision", [])):
            self.run_cli("complete", subject, chapter, "--part", part,
                         *extra, today=today)

    def test_quest_bonus_once(self):
        check = self.run_cli("daily-quest", "check")
        self.assertFalse(check["daily_quest"]["complete"])
        self.assertEqual(check["points_awarded"], 0)
        self.do_quest(self.today)
        check = self.run_cli("daily-quest", "check")
        self.assertTrue(check["daily_quest"]["complete"])
        self.assertEqual(check["points_awarded"], 30)
        self.assertEqual(check["streak"]["current"], 1)
        again = self.run_cli("daily-quest", "check")
        self.assertEqual(again["points_awarded"], 0)  # no double bonus

    def test_streak_consecutive_then_gap_resets(self):
        self.do_quest("2026-12-30")
        self.run_cli("daily-quest", "check", today="2026-12-30")
        self.do_quest("2026-12-31", chapter="2")
        check = self.run_cli("daily-quest", "check", today="2026-12-31")
        self.assertEqual(check["streak"], {"current": 2, "longest": 2,
                                           "last_quest_date": "2026-12-31"})
        # two days later the effective streak reads 0 in status...
        status = self.run_cli("status", today="2027-01-03")
        self.assertEqual(status["streak"]["current"], 0)
        self.assertEqual(status["streak"]["longest"], 2)
        # ...and completing a quest then restarts it at 1
        self.do_quest("2027-01-03", chapter="3")
        check = self.run_cli("daily-quest", "check", today="2027-01-03")
        self.assertEqual(check["streak"]["current"], 1)
        self.assertEqual(check["streak"]["longest"], 2)


class TestBuildAndStateSafety(LearnTestCase):
    def setUp(self):
        super().setUp()
        self.init()

    def test_build_progress_and_unlock(self):
        r = self.run_cli("build", "1", "--progress", "100")
        self.assertTrue(r["build"]["stages"][0]["completed"])
        self.assertEqual(r["build"]["current_stage"], 1)  # parent unlocks next
        r = self.run_cli("build", "2", "--unlock")
        self.assertEqual(r["build"]["current_stage"], 2)
        self.assertIn("0-100", self.run_cli(
            "build", "2", "--progress", "101", expect=1)["error"])

    def test_corrupt_state_not_overwritten(self):
        self.state.write_text("{not json", encoding="utf-8")
        self.assertIn("not valid JSON",
                      self.run_cli("status", expect=1)["error"])
        self.assertEqual(self.state.read_text(encoding="utf-8"), "{not json")

    def test_sample_state_is_valid_schema(self):
        sample = json.loads((HERE / "sample-state.json").read_text(encoding="utf-8"))
        self.assertEqual(sample["schema_version"], 1)
        for key in ("points", "total_earned", "total_spent", "streak",
                    "progress", "unlocked_misc", "build", "activity_by_date",
                    "ledger"):
            self.assertIn(key, sample)
        # balance reconciles with the ledger
        self.assertEqual(sample["points"],
                         sum(e["points"] for e in sample["ledger"]))


if __name__ == "__main__":
    unittest.main()
