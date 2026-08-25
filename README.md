# Checker template

Reference layout for a Problem Market checker repository.

**Prefer the scaffold to copying this directory:**

```bash
git clone https://github.com/math-market/getting-started.git
./getting-started/new-checker-board.sh my-board [my-check.py]
```

It generates this layout with the pieces in step, and
[`AUTHORING-CHECKER.md`](https://github.com/math-market/getting-started/blob/main/AUTHORING-CHECKER.md)
carries the end-to-end path through posting the board. Copying a directory is how boards acquire
a protected-paths list that no longer matches the guard enforcing it.

## What a checker repository contains

| File | Purpose |
|---|---|
| `check.py` | **the acceptance criterion.** Reads one submission file, prints a verdict, exits **0** valid and winning, **1** understood but not winning, **2** malformed. This file *is* what a prize is awarded against, so it should be short enough to read and obviously correct. |
| `Dockerfile` | six lines, so a solver can see exactly what will run |
| `verify.sh` | **the whole automated standard, in one script.** CI runs this exact file and so do you, so "green on my machine" and "green in CI" cannot diverge. It asserts the checker *discriminates* — see below. |
| `.github/workflows/harness-guard.yml` | rejects any pull request that edits the machinery judging it. Runs from the base branch (`pull_request_target`) and never checks out PR code, so a submission cannot delete the check that would have caught it. |
| `examples/` + `expected.json` | fixtures **and the exit code each must produce**. A fixture with no stated expectation fails the run: a guessed expectation that happens to match is not a test. |
| `.github/workflows/verify.yml` | CI: runs `verify.sh` |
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

## Prove that it discriminates

```bash
./verify.sh
```

A checker that rejects everything passes every "this must be rejected" fixture ever written and
is worthless; one that accepts everything is worse, because it also awards prizes. `verify.sh`
asserts the checker has been observed **both to accept and to reject**, and fails if either path
was never reached.

For running a checker in a sandbox, use the canonical runner in
[`getting-started`](https://github.com/math-market/getting-started) — `run-checker.sh` there
mounts the checker into an image *it* chooses. This template no longer ships its own: a sandbox
whose parameters travel with the untrusted artifact is not a sandbox.

## How a solver knows the container runs the script they read

They build it themselves. `run-checker.sh` requires `docker build -t checker .`
first, and the Dockerfile's `COPY check.py` copies from the directory they just
cloned — so the script inside the image is the script on their screen. Nothing is
downloaded from us: there is no published image, and no registry in the trust
chain.

They need not take that on trust either:

```bash
docker run --rm --entrypoint cat checker /task/check.py | diff - check.py
```

No output means the container will execute exactly the file they read.

Two supporting details make this hold up. The Dockerfile is kept to a handful of
lines precisely so it can be checked at a glance for anything between the `COPY`
and the `ENTRYPOINT`. And the base image is pinned **by digest** rather than by
tag, because a tag such as `python:3.12-slim` moves over time — without the
digest, two people building the same commit months apart could get different
environments, and a settled result would not necessarily reproduce.

## Before posting the task

1. `docker build -t checker . && ./run-checker.sh examples/valid.json` — passes.
2. The same on `examples/invalid.json` — fails.
3. **Clone the repository fresh, at the commit you are about to pin, and run the
   instructions in `TASK.md` verbatim.** This catches the errors that only appear
   on a clean machine — a missing executable bit, an undeclared dependency, a
   path that only exists locally.
4. Link the checker from the task **by full commit hash**, never by branch.
5. Protect `main` with `enforce_admins` — the pinning argument assumes nobody can rewrite the
   criteria, including you.
6. Post with `criterionKind: "deterministic"`, which sets the submission fee to zero. Unset, the
   board falls back to the soft default of 1% of the bounty — charged for a check the platform
   runs itself.
