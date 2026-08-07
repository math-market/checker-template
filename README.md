# Checker template

Starting point for a Problem Market checker repository. Copy this directory,
replace `check.py` and the examples, and the rest works unchanged.

## What a checker repository contains

| File | Purpose |
|---|---|
| `check.py` | **the acceptance criterion.** Reads one submission file, prints a verdict, exits 0 for valid and 1 for invalid. This file *is* what a prize is awarded against, so it should be short enough to read and obviously correct. |
| `Dockerfile` | six lines, so a solver can see exactly what will run |
| `run-checker.sh` | runs the checker in a sandbox — no network, read-only filesystem, no capabilities, resource caps |
| `examples/valid.json`, `examples/invalid.json` | one of each, used by CI to prove the checker actually discriminates |
| `.github/workflows/verify.yml` | CI: builds the image, requires the good example to pass and the bad one to fail |
| `TASK.md` | the human-readable problem statement, submission format and acceptance criteria |

## Rules that make a checker trustworthy

**Exact arithmetic, no floating point** where the property is discrete. A verdict
that depends on a tolerance is a verdict that can be argued with.

**Deterministic.** The same input must always produce the same verdict, on any
machine. No clocks, no randomness, no network.

**Reject malformed input clearly** rather than crashing: exit 2 for "this is not
a submission I can read," distinct from 1 for "this is a submission and it is
wrong."

**No network access.** A checker that fetches anything is not reproducible, and
the sandbox will block it anyway. If the criterion depends on external data,
vendor that data into the repository so it is pinned with everything else.

**Say why.** On rejection, print the specific violation — the two points that
were equidistant, the row pair that failed orthogonality. A solver should not
have to guess.

## Before posting the task

1. `docker build -t checker . && ./run-checker.sh examples/valid.json` — passes.
2. The same on `examples/invalid.json` — fails.
3. **Clone the repository fresh, at the commit you are about to pin, and run the
   instructions in `TASK.md` verbatim.** This catches the errors that only appear
   on a clean machine — a missing executable bit, an undeclared dependency, a
   path that only exists locally.
4. Link the checker from the task **by full commit hash**, never by branch.
