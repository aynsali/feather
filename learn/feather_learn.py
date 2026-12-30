#!/usr/bin/env python3
"""Feather Learn / state layer.

Stdlib-only CLI. Reads the Science main roadmap from
../learn-roadmap/chapters.json (relative to this file) and keeps the
child's state in ~/.local/share/feather/state.json.

Every command prints JSON to stdout so the shell can consume it directly.
Domain errors print {"error": "..."} to stderr and exit 1.

Overrides (mainly for tests / parent corrections):
  --state PATH     or FEATHER_STATE
  --roadmap PATH   or FEATHER_ROADMAP
  --today YYYY-MM-DD or FEATHER_TODAY
"""
import argparse
import json
import os
import sys
from datetime import date, datetime, timedelta
from pathlib import Path

PARTS = ("lesson", "quiz", "notes", "revision")
# lesson 50% + quiz 25% + notes 12.5% + revision 12.5% (roadmap points_system)
PART_SHARES = {"lesson": 0.50, "quiz": 0.25, "notes": 0.125, "revision": 0.125}
QUIZ_PASS_SCORE = 60
DAILY_QUEST_BONUS = 30  # 1 lesson + 1 quiz + 1 revision in a day

BUILD_STAGES = [
    (1, "Python basics"),
    (2, "Linux terminal skills"),
    (3, "Arduino"),
    (4, "Real projects"),
]

DEFAULT_STATE = Path.home() / ".local" / "share" / "feather" / "state.json"
DEFAULT_ROADMAP = Path(__file__).resolve().parent.parent / "learn-roadmap" / "chapters.json"


class LearnError(Exception):
    pass


# ---------------------------------------------------------------- roadmap

def split_points(total):
    """Split chapter points across the four parts, summing exactly to total.

    Largest-remainder rounding; ties break in PARTS order
    (lesson, quiz, notes, revision). E.g. 20 -> 10/5/3/2, 50 -> 25/13/6/6.
    """
    exact = {p: total * PART_SHARES[p] for p in PARTS}
    split = {p: int(exact[p]) for p in PARTS}  # floor (values are >= 0)
    remainder = total - sum(split.values())
    by_fraction = sorted(PARTS, key=lambda p: (-(exact[p] - split[p]), PARTS.index(p)))
    for part in by_fraction[:remainder]:
        split[part] += 1
    return split


def load_roadmap(path):
    """Return {subject_id: subject} for the Science main roadmap only."""
    try:
        data = json.loads(Path(path).read_text(encoding="utf-8"))
    except FileNotFoundError:
        raise LearnError(f"roadmap not found: {path}")
    except json.JSONDecodeError as e:
        raise LearnError(f"roadmap is not valid JSON ({path}): {e}")

    all_subjects = {}
    for group in data.get("groups", {}).values():
        for subject in group.get("subjects", []):
            all_subjects[subject["id"]] = subject

    main_ids = data.get("main_roadmap", {}).get("subjects", [])
    if not main_ids:
        raise LearnError(f"roadmap has no main_roadmap.subjects: {path}")
    subjects = {}
    for sid in main_ids:  # keep roadmap order
        if sid not in all_subjects:
            raise LearnError(f"main roadmap subject missing from groups: {sid}")
        subjects[sid] = all_subjects[sid]
    return subjects


def roadmap_totals(subjects):
    chapters = sum(len(s["chapters"]) for s in subjects.values())
    chapter_points = sum(c["points"] for s in subjects.values() for c in s["chapters"])
    boss_points = sum(s.get("boss_test_points", 0) for s in subjects.values())
    return {
        "subjects": len(subjects),
        "chapters": chapters,
        "chapter_points": chapter_points,
        "boss_points": boss_points,
        "total_points": chapter_points + boss_points,
    }


# ---------------------------------------------------------------- state

def fresh_state(today):
    return {
        "schema_version": 1,
        "created_at": today.isoformat(),
        "updated_at": today.isoformat(),
        "points": 0,            # spendable balance
        "total_earned": 0,      # chapter parts + quest bonuses + gifts
        "total_spent": 0,
        "streak": {"current": 0, "longest": 0, "last_quest_date": None},
        # progress[subject_id][str(chapter_n)][part] =
        #   {"done": true, "date": "YYYY-MM-DD", "points": int[, "score": int]}
        "progress": {},
        "unlocked_misc": [],    # [{"item": str, "cost": int, "date": str}]
        "build": {
            "current_stage": 1,
            "stages": [
                {"stage": n, "name": name, "unlocked": n == 1,
                 "progress_percent": 0, "completed": False}
                for n, name in BUILD_STAGES
            ],
        },
        # activity_by_date[date] = {"lesson": n, "quiz": n, "notes": n,
        #                           "revision": n, "quest_bonus_awarded": bool}
        "activity_by_date": {},
        "ledger": [],           # [{"date", "type", "points" (signed), ...}]
    }


def load_state(path, today, create=False):
    path = Path(path)
    if not path.exists():
        if create:
            state = fresh_state(today)
            save_state(path, state, today)
            return state
        raise LearnError(f"no state file at {path} — run `feather_learn.py init` first")
    try:
        state = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        # Never overwrite a corrupt state file; a parent can inspect/repair it.
        raise LearnError(f"state file is not valid JSON ({path}): {e}")
    if not isinstance(state, dict) or state.get("schema_version") != 1:
        raise LearnError(f"unsupported state schema in {path}")
    return state


def save_state(path, state, today):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    state["updated_at"] = today.isoformat()
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(state, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)  # atomic on the same filesystem


def award(state, today, amount, entry):
    state["points"] += amount
    state["total_earned"] += amount
    state["ledger"].append({"date": today.isoformat(), "points": amount, **entry})


def activity(state, today):
    return state["activity_by_date"].setdefault(
        today.isoformat(),
        {"lesson": 0, "quiz": 0, "notes": 0, "revision": 0,
         "quest_bonus_awarded": False},
    )


# ---------------------------------------------------------------- progress helpers

def chapter_progress(state, subject_id, n):
    return state["progress"].get(subject_id, {}).get(str(n), {})


def part_done(state, subject_id, n, part):
    return bool(chapter_progress(state, subject_id, n).get(part, {}).get("done"))


def chapter_unlocked(state, subject, n):
    """Chapter 1 is always open; chapter n opens when n-1's quiz is passed."""
    if n == subject["chapters"][0]["n"]:
        return True
    numbers = [c["n"] for c in subject["chapters"]]
    idx = numbers.index(n)
    return part_done(state, subject["id"], numbers[idx - 1], "quiz")


def get_subject(subjects, subject_id):
    if subject_id not in subjects:
        raise LearnError(
            f"unknown subject '{subject_id}'. Main roadmap subjects: "
            + ", ".join(subjects))
    return subjects[subject_id]


def get_chapter(subject, n):
    for chapter in subject["chapters"]:
        if chapter["n"] == n:
            return chapter
    raise LearnError(
        f"subject '{subject['id']}' has no chapter {n} "
        f"(chapters 1-{subject['chapters'][-1]['n']})")


def effective_streak(state, today):
    """Stored streak, but 0 if the last quest day is before yesterday."""
    last = state["streak"]["last_quest_date"]
    if not last:
        return 0
    last_date = date.fromisoformat(last)
    if last_date >= today - timedelta(days=1):
        return state["streak"]["current"]
    return 0


def daily_quest(state, today):
    act = state["activity_by_date"].get(today.isoformat(), {})
    quest = {
        "date": today.isoformat(),
        "lesson": act.get("lesson", 0) >= 1,
        "quiz": act.get("quiz", 0) >= 1,
        "revision": act.get("revision", 0) >= 1,
        "bonus_points": DAILY_QUEST_BONUS,
        "bonus_awarded": bool(act.get("quest_bonus_awarded")),
    }
    quest["complete"] = quest["lesson"] and quest["quiz"] and quest["revision"]
    return quest


def subject_status(state, subject):
    chapters = subject["chapters"]
    earned = sum(
        part.get("points", 0)
        for prog in state["progress"].get(subject["id"], {}).values()
        for part in prog.values() if part.get("done"))
    max_points = sum(c["points"] for c in chapters)
    completed = sum(
        1 for c in chapters
        if all(part_done(state, subject["id"], c["n"], p) for p in PARTS))
    quiz_passed = sum(1 for c in chapters if part_done(state, subject["id"], c["n"], "quiz"))
    next_chapter = next(
        (c["n"] for c in chapters if not part_done(state, subject["id"], c["n"], "quiz")),
        None)
    return {
        "id": subject["id"],
        "name_en": subject.get("name_en"),
        "name_bn": subject.get("name_bn"),
        "chapters_total": len(chapters),
        "chapters_completed": completed,   # all four parts done
        "quiz_passed": quiz_passed,
        "next_chapter": next_chapter,      # first chapter whose quiz is not passed
        "points_earned": earned,
        "points_max": max_points,          # chapter points only, boss excluded
        "percent": round(100 * earned / max_points, 1) if max_points else 0,
    }


def build_status(state, subjects, today):
    return {
        "points": state["points"],
        "total_earned": state["total_earned"],
        "total_spent": state["total_spent"],
        "streak": {
            "current": effective_streak(state, today),
            "longest": state["streak"]["longest"],
            "last_quest_date": state["streak"]["last_quest_date"],
        },
        "daily_quest": daily_quest(state, today),
        "unlocked_misc": state["unlocked_misc"],
        "build": state["build"],
        "roadmap": roadmap_totals(subjects),
        "subjects": [subject_status(state, s) for s in subjects.values()],
    }


# ---------------------------------------------------------------- commands

def cmd_init(args, subjects, today):
    path = Path(args.state)
    if path.exists() and not args.force:
        state = load_state(path, today)
        return {"initialised": False, "already_existed": True,
                "state": str(path), "points": state["points"]}
    state = fresh_state(today)
    save_state(path, state, today)
    return {"initialised": True, "state": str(path),
            "roadmap": roadmap_totals(subjects), "points": 0}


def cmd_status(args, subjects, today):
    state = load_state(args.state, today)
    return build_status(state, subjects, today)


def cmd_subjects(args, subjects, today):
    state = load_state(args.state, today)
    return {"subjects": [subject_status(state, s) for s in subjects.values()]}


def cmd_chapters(args, subjects, today):
    state = load_state(args.state, today)
    subject = get_subject(subjects, args.subject)
    rows = []
    for chapter in subject["chapters"]:
        prog = chapter_progress(state, subject["id"], chapter["n"])
        rows.append({
            "n": chapter["n"],
            "title_bn": chapter.get("title_bn"),
            "title_en": chapter.get("title_en"),
            "points": chapter["points"],
            "split": split_points(chapter["points"]),
            "unlocked": chapter_unlocked(state, subject, chapter["n"]),
            "completed": all(part_done(state, subject["id"], chapter["n"], p)
                             for p in PARTS),
            "parts": {p: prog.get(p, {"done": False}) for p in PARTS},
        })
    return {"subject": subject["id"], "name_en": subject.get("name_en"),
            "chapters": rows}


def cmd_complete(args, subjects, today):
    state = load_state(args.state, today)
    subject = get_subject(subjects, args.subject)
    chapter = get_chapter(subject, args.chapter)
    part = args.part

    if not chapter_unlocked(state, subject, chapter["n"]):
        raise LearnError(
            f"chapter {chapter['n']} of {subject['id']} is locked — "
            f"pass the previous chapter's quiz (>= {QUIZ_PASS_SCORE}) first")
    if part == "quiz":
        if args.score is None:
            raise LearnError("quiz completion needs --score (0-100)")
        if not 0 <= args.score <= 100:
            raise LearnError(f"--score must be 0-100, got {args.score}")
        if args.score < QUIZ_PASS_SCORE:
            raise LearnError(
                f"quiz score {args.score} is below the pass mark "
                f"{QUIZ_PASS_SCORE}; no points awarded, chapter not unlocked")

    if part_done(state, subject["id"], chapter["n"], part):
        return {"subject": subject["id"], "chapter": chapter["n"], "part": part,
                "already_completed": True, "points_awarded": 0,
                "points": state["points"]}

    points = split_points(chapter["points"])[part]
    record = {"done": True, "date": today.isoformat(), "points": points}
    if part == "quiz":
        record["score"] = args.score
    (state["progress"].setdefault(subject["id"], {})
         .setdefault(str(chapter["n"]), {}))[part] = record
    award(state, today, points,
          {"type": "earn", "subject": subject["id"],
           "chapter": chapter["n"], "part": part})
    activity(state, today)[part] += 1
    save_state(args.state, state, today)

    numbers = [c["n"] for c in subject["chapters"]]
    idx = numbers.index(chapter["n"])
    unlocked_next = (numbers[idx + 1]
                     if part == "quiz" and idx + 1 < len(numbers) else None)
    return {"subject": subject["id"], "chapter": chapter["n"], "part": part,
            "already_completed": False, "points_awarded": points,
            "points": state["points"], "unlocked_next_chapter": unlocked_next,
            "daily_quest": daily_quest(state, today)}


def cmd_spend(args, subjects, today):
    state = load_state(args.state, today)
    if args.cost <= 0:
        raise LearnError(f"cost must be a positive number of points, got {args.cost}")
    if any(u["item"] == args.item for u in state["unlocked_misc"]):
        raise LearnError(f"'{args.item}' is already unlocked; not charged again")
    if state["points"] < args.cost:
        raise LearnError(
            f"not enough points for '{args.item}': have {state['points']}, "
            f"need {args.cost}")
    state["points"] -= args.cost
    state["total_spent"] += args.cost
    state["unlocked_misc"].append(
        {"item": args.item, "cost": args.cost, "date": today.isoformat()})
    state["ledger"].append({"date": today.isoformat(), "type": "spend",
                            "points": -args.cost, "item": args.item})
    save_state(args.state, state, today)
    return {"item": args.item, "cost": args.cost, "points": state["points"],
            "unlocked_misc": state["unlocked_misc"]}


def cmd_gift(args, subjects, today):
    """Parent gift. The CLI trusts its caller; the parent gate lives in the
    shell/agent policy, not here."""
    state = load_state(args.state, today)
    if args.points <= 0:
        raise LearnError(f"gift points must be positive, got {args.points}")
    if not args.reason or not args.reason.strip():
        raise LearnError("gift needs --reason")
    award(state, today, args.points,
          {"type": "gift", "reason": args.reason.strip()})
    save_state(args.state, state, today)
    return {"gifted": args.points, "reason": args.reason.strip(),
            "points": state["points"]}


def cmd_daily_quest(args, subjects, today):
    """Check today's quest; award the 30-point bonus + streak once if done.

    Quest = 1 lesson + 1 quiz + 1 revision part completed today (the
    revision part stands in for the roadmap's 10-minute revision; this CLI
    cannot measure minutes). Safe to call repeatedly.
    """
    state = load_state(args.state, today)
    quest = daily_quest(state, today)
    awarded = 0
    if quest["complete"] and not quest["bonus_awarded"]:
        act = activity(state, today)
        act["quest_bonus_awarded"] = True
        streak = state["streak"]
        last = streak["last_quest_date"]
        if last and date.fromisoformat(last) == today - timedelta(days=1):
            streak["current"] += 1
        elif last != today.isoformat():
            streak["current"] = 1
        streak["longest"] = max(streak["longest"], streak["current"])
        streak["last_quest_date"] = today.isoformat()
        award(state, today, DAILY_QUEST_BONUS, {"type": "quest_bonus"})
        awarded = DAILY_QUEST_BONUS
        save_state(args.state, state, today)
        quest = daily_quest(state, today)
    return {"daily_quest": quest, "points_awarded": awarded,
            "points": state["points"],
            "streak": {"current": effective_streak(state, today),
                       "longest": state["streak"]["longest"],
                       "last_quest_date": state["streak"]["last_quest_date"]}}


def cmd_build(args, subjects, today):
    """Parent: set Build stage progress and/or unlock a stage."""
    state = load_state(args.state, today)
    stage = next((s for s in state["build"]["stages"]
                  if s["stage"] == args.stage), None)
    if stage is None:
        raise LearnError(f"build stage must be 1-{len(BUILD_STAGES)}, got {args.stage}")
    if args.progress is not None:
        if not 0 <= args.progress <= 100:
            raise LearnError(f"--progress must be 0-100, got {args.progress}")
        stage["progress_percent"] = args.progress
        stage["completed"] = args.progress >= 100
    if args.unlock:
        stage["unlocked"] = True
    unlocked = [s["stage"] for s in state["build"]["stages"] if s["unlocked"]]
    state["build"]["current_stage"] = max(unlocked) if unlocked else 1
    save_state(args.state, state, today)
    return {"build": state["build"]}


# ---------------------------------------------------------------- main

def parse_args(argv):
    parser = argparse.ArgumentParser(
        prog="feather_learn.py",
        description="Feather Learn state: points, chapters, streak, Misc unlocks.")
    parser.add_argument("--state", default=os.environ.get("FEATHER_STATE", str(DEFAULT_STATE)),
                        help="state file (default ~/.local/share/feather/state.json)")
    parser.add_argument("--roadmap", default=os.environ.get("FEATHER_ROADMAP", str(DEFAULT_ROADMAP)),
                        help="chapters.json (default ../learn-roadmap/chapters.json)")
    parser.add_argument("--today", default=os.environ.get("FEATHER_TODAY"),
                        help="override today's date, YYYY-MM-DD (tests/parent fixes)")
    sub = parser.add_subparsers(dest="command", required=True)

    p = sub.add_parser("init", help="create the state file if missing")
    p.add_argument("--force", action="store_true", help="overwrite existing state")
    p.set_defaults(func=cmd_init)

    sub.add_parser("status", help="full status as JSON for the shell").set_defaults(func=cmd_status)
    sub.add_parser("subjects", help="main-roadmap subjects with progress").set_defaults(func=cmd_subjects)

    p = sub.add_parser("chapters", help="chapters of one subject")
    p.add_argument("subject")
    p.set_defaults(func=cmd_chapters)

    p = sub.add_parser("complete", help="complete one part of a chapter")
    p.add_argument("subject")
    p.add_argument("chapter", type=int)
    p.add_argument("--part", required=True, choices=PARTS)
    p.add_argument("--score", type=int, default=None, help="quiz score 0-100")
    p.set_defaults(func=cmd_complete)

    p = sub.add_parser("spend", help="spend points to unlock a Misc item")
    p.add_argument("item")
    p.add_argument("cost", type=int)
    p.set_defaults(func=cmd_spend)

    p = sub.add_parser("gift", help="parent: gift points")
    p.add_argument("points", type=int)
    p.add_argument("--reason", required=True)
    p.set_defaults(func=cmd_gift)

    p = sub.add_parser("daily-quest", help="daily quest operations")
    quest_sub = p.add_subparsers(dest="quest_command", required=True)
    quest_sub.add_parser("check", help="check/award today's quest").set_defaults(func=cmd_daily_quest)

    p = sub.add_parser("build", help="parent: Build stage progress/unlock")
    p.add_argument("stage", type=int)
    p.add_argument("--progress", type=int, default=None)
    p.add_argument("--unlock", action="store_true")
    p.set_defaults(func=cmd_build)

    return parser.parse_args(argv)


def main(argv=None):
    args = parse_args(argv)
    try:
        if args.today:
            try:
                today = date.fromisoformat(args.today)
            except ValueError:
                raise LearnError(f"--today must be YYYY-MM-DD, got '{args.today}'")
        else:
            today = datetime.now().astimezone().date()
        subjects = load_roadmap(args.roadmap)
        result = args.func(args, subjects, today)
    except LearnError as e:
        print(json.dumps({"error": str(e)}, ensure_ascii=False), file=sys.stderr)
        return 1
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
