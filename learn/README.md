# Feather Learn — state layer

One small Python file (standard library only, no installs) that tracks the
child's Learn progress and points. The shell/UI calls it and reads JSON.

- Roadmap: `../learn-roadmap/chapters.json`, Science main roadmap only —
  15 subjects, 253 chapters, 7,870 chapter points
  (+ 1,500 boss-test points in the roadmap = 9,370; boss tests are not
  awarded by this CLI yet).
- State: `~/.local/share/feather/state.json` — points balance, streak,
  per-chapter part progress, unlocked Misc items, Build stage progress,
  daily activity, and a points ledger. See `sample-state.json` for the shape.

## Commands

Every command prints JSON. Errors print `{"error": "..."}` to stderr, exit 1.

```sh
./feather_learn.py init                      # create state (safe to re-run)
./feather_learn.py status                    # full JSON for the shell
./feather_learn.py subjects                  # 15 subjects + progress
./feather_learn.py chapters mathematics      # chapters, locked/unlocked, parts

./feather_learn.py complete mathematics 1 --part lesson
./feather_learn.py complete mathematics 1 --part quiz --score 84
./feather_learn.py complete mathematics 1 --part notes
./feather_learn.py complete mathematics 1 --part revision

./feather_learn.py daily-quest check         # award today's bonus if earned
./feather_learn.py spend "video:space" 60    # unlock a Misc item with points
./feather_learn.py gift 20 --reason "helped at home"   # parent only
./feather_learn.py build 1 --progress 40     # parent: Build stage progress
./feather_learn.py build 2 --unlock          # parent: unlock next Build stage
```

## Rules

- Chapter points split: lesson 50%, quiz 25%, notes 12.5%, revision 12.5%,
  rounded so the four parts always sum to the chapter's points
  (e.g. 20 → 10/5/3/2, 50 → 25/13/6/6). Each part pays out once;
  repeating it awards 0.
- Chapter 1 of each subject is open. The next chapter unlocks when the
  previous chapter's quiz is passed with `--score` 60 or more.
  A failing or missing score awards nothing.
- Daily quest: 1 lesson + 1 quiz + 1 revision part in one day = 30 bonus
  points and +1 streak day (the revision part stands in for the roadmap's
  10-minute revision — this CLI cannot measure minutes).
  `daily-quest check` is safe to call repeatedly; the bonus pays once a day.
  Missing a day resets the current streak; the longest streak is kept.
- `spend` refuses if the balance is too low or the item is already unlocked.
- `gift` and `build` are parent actions. The CLI trusts its caller — the
  parent gate belongs in the shell/agent policy, not here.
- Build stages: 1 Python basics, 2 Linux terminal skills, 3 Arduino,
  4 Real projects. Stage 1 starts unlocked; the parent unlocks the rest.

## Overrides (tests / parent fixes)

Global options go before the command; each also has an environment variable:

```sh
./feather_learn.py --state /tmp/state.json status     # FEATHER_STATE
./feather_learn.py --roadmap /path/chapters.json status  # FEATHER_ROADMAP
./feather_learn.py --today 2026-12-30 status          # FEATHER_TODAY
```

State writes are atomic (temp file + rename). A corrupt state file is
reported, never overwritten. `init --force` is the only reset.

## Tests

```sh
python3 -m unittest test_learn -v
```

Tests use the real roadmap and a temporary state file; they never touch
`~/.local/share/feather/`.
