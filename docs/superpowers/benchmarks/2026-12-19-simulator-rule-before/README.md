# Before runs for the simulator selection rule (2026-12-19)

Plan: [2026-12-19-simulator-selection.md](../../plans/2026-12-19-simulator-selection.md). Six runs of the unchanged `develop` (v0.9.8): `ios-tuist-ci` runs 62-64 and `ios-tuist-migrate` runs 65-67, same runner and fixtures as the [N=3 runs](../2026-12-14-skill-n3/README.md).

## Setup

- Claude Code 2.1.346, model `claude-opus-5-5`, Xcode 27.3 (the N=3 runs used 27.2). `git diff develop -- skills` was empty.
- Installed simulator runtimes include iOS 15.4 and 16.1, below the fixtures' iOS 17.0 deployment target, as in the earlier runs.
- Raw stream-json stays outside the repository. This folder holds `raw/*.metrics.json`, `raw/*.result.json` and the final responses in `transcripts/`. The per-run `raw/*.md` reports are not committed because they contain a local user path.

## Result

Time comes from `scripts/bench-turn-timeline.sh` (tool plus model intervals, turn gaps excluded). "Mismatch results" counts `xcodebuild` Bash results that report a simulator runtime that does not match the deployment target.

| Run | Skill | Total | Tool | Model | Slowest call | `xcodebuild` calls | Mismatch results | Mismatch call time |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 62 | ci | 76 s | 35 s | 41 s | 25 s | 2 | 1 | 2 s |
| 63 | ci | 62 s | 29 s | 33 s | 24 s | 2 | 1 | 2 s |
| 64 | ci | 140 s | 104 s | 36 s | 62 s | 4 | 0 | n/a |
| 65 | migrate | 100 s | 53 s | 47 s | 22 s | 5 | 1 | 1 s |
| 66 | migrate | 98 s | 51 s | 47 s | 22 s | 5 | 1 | 1 s |
| 67 | migrate | 103 s | 48 s | 54 s | 19 s | 4 | 1 | 1 s |

All six runs ended `success` with a valid result block. For reference, the earlier runs 47, 48 and 49 total 210 s, 69 s and 211 s; the same counter gives 1, 0 and 1 mismatch results for them.

## Reading it

- **Confirmed:** the mismatch error appeared in 5 of 6 runs, so the plan's gate (at least 1 of 6) is met. But each failed call took 1-2 s and was followed by a successful run on a compatible simulator. The 122 s calls of runs 47 and 49 did not reappear.
- **Confirmed:** the slowest run here (64, 140 s) had no mismatch. Its time went to calls of 62 s and 37 s that used other simulator-selection commands.
- **Not explained:** why runs 47 and 49 took 122 s. Those calls ran `build-for-testing` and `test-without-building` together, as run 48 also did in 32 s. Xcode 27.2 versus 27.3, a cold CoreSimulator start, or build cache state are possible; none was tested.
- **Estimate:** a rule that avoids the failed attempt would save about 1-2 s plus one model turn per run, a few seconds of roughly 100 s.

## Decision

The rule and the after runs were not carried out: there is almost no time to save on this machine now. The earlier explanation in the [slow-skills report](../2026-12-19-slow-skills/README.md) (a failed destination attempt costs about two minutes) is not supported by this re-measurement and is corrected there.

## Limits

N=3 per skill, one fixture each, one model, one machine, one day. The earlier and the present runs are not interleaved, so the Xcode version and the machine's state differ between them.
