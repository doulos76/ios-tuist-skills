# Simulator preboot experiment — not adopted

- Measured: 2026-12-19
- Subject: `.github/workflows/validate-fixtures.yml`, `validate` job (macOS)
- Result: **the Test step got shorter, whole-job time did not. The change was reverted.**
- Sample: 2 runs before, 2 runs after, 22 macOS jobs each. Small and noisy; read it as a direction, not a statistic.

## Why we tried it

Logs of run 50166704344 (large-graph) showed that the Test step spends almost
all of its time before tests run: `xcodebuild test` reported 168 s, 85 s, 41 s,
57 s and 79 s of "Testing started" per scheme, while compile was about 7 s and
the tests themselves under 1 s. The simulator was first used inside the Test
step, so we guessed boot time was the cost (an inference, not measured).

## What changed (reverted)

A `Boot simulator` step right after checkout picked the iPhone UDID, exported
`SIMULATOR_ID` and started `xcrun simctl boot` in the background, so boot would
overlap with mise, `tuist install`, generate and Build. The Test step waited
with `xcrun simctl bootstatus "$SIMULATOR_ID" -b`. Nothing else changed.

## Runs

| Role | Run | Event | Ref |
|---|---|---|---|
| before | 50166704344 | push | `main` badc4c3 |
| before | 50102652599 | push | `develop` 517da9d |
| after | 50424838981 | workflow_dispatch | `ci/simulator-preboot` 73f1f0e |
| after | 50424880275 | workflow_dispatch | `ci/simulator-preboot` 73f1f0e |

All four validate the full matrix (11 fixtures); every job succeeded.

## Results (macOS jobs only, n = 22 per side)

| Metric | Before | After |
|---|---:|---:|
| Job duration, mean | 389 s | 392 s |
| Job duration, median | 349 s | 360 s |
| Job duration, min / max | 160 / 865 s | 261 / 620 s |
| Test step, mean | 332 s | 86 s |
| Build step, mean | 31 s | 63 s |
| Verify Tuist pin, mean | 5 s | 124 s |
| Install fixture-pinned Tuist, mean | 4 s | 41 s |
| Boot simulator, mean | — | 33 s |

Step means come from `scripts/ci-measure.py`. Job duration is started to completed
per macOS job (the `changes` and `fixtures-ok` ubuntu jobs are excluded; an
earlier chat summary of 330 s vs 333 s included them).

## Reading it

- **Confirmed:** the Test step fell by about 246 s on average, and whole-job time
  stayed the same. The saved time reappeared elsewhere in the job.
- **Inference, not verified:** a booting simulator competes with the later steps
  for runner CPU and I/O. `Verify Tuist pin` (a `mise exec -- tuist version`),
  `Install fixture-pinned Tuist` and `Build` all became slower, and `Boot simulator`
  itself took 33 s although it only starts the boot in the background. No test
  isolated the cause.
- **Not attributable:** mean queue wait rose from 387 s to 814 s. That is runner
  availability, not job runtime, and was not compared.
- **Noise:** the same fixture varied between 119 s and 791 s in the Test step
  before the change, so two runs per side cannot show a small effect either way.

## Decision

Not adopted. The adoption rule was first written as "Test step mean goes down",
which this change satisfies without helping; the rule that matters is whole-job
time, and it did not move.

## If this is revisited

- Try booting after the Build step instead of before it, so boot cannot compete
  with Tuist and Build (untested).
- Compare at least five runs per side, and look at `Verify Tuist pin` separately:
  a 5 s to 124 s jump on a version check is unexplained and may be the real finding.
- Keep whole-job time, not the Test step, as the pass criterion.
