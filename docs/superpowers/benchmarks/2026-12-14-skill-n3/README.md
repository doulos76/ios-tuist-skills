# N=3 runs for six skills without execution measurements (2026-12-14)

Plan: [2026-12-14-skill-n3-runs.md](../../plans/2026-12-14-skill-n3-runs.md). This is the reference point for v0.10 SKILL.md changes, not a comparison against running without the skill.

## Setup

- Claude Code 2.1.346, model `claude-opus-5-5`, Xcode 27.2, with-skill condition only.
- `claude -p --setting-sources project --strict-mcp-config --permission-mode acceptEdits --allowedTools "Read Grep Glob Bash" --max-budget-usd 2`.
- Runs 44–61. ci and migrate have two turns: the skill proposes, then turn 2 approves.
- Tuist 4.206.0, except bootstrap (no pin; mise global 4.194.1).
- Runner: `scripts/run-skill-bench.sh <skill> <run-number>`. Reports are in [raw/](raw/), final responses in [transcripts/](transcripts/).

## Summary

Median of three runs, with the range. Time is the Claude result's `duration_ms` and includes builds and tests run by the agent. Cost is the list-price equivalent, not a bill.

| Skill | Skill selected | Valid result block | Harness generate / build / test | Time (s) | Turns | Cost (USD) |
| --- | --- | --- | --- | ---: | ---: | ---: |
| bootstrap | 3/3 | 3/3 | 3/3, 3/3, 2/3 | 88 (87–93) | 10 (10–11) | 0.33 (0.33–0.34) |
| ci | 3/3 | 3/3 | 3/3, 3/3, 3/3 | 234 (92–234) | 13 (12–15) | 0.38 (0.33–0.39) |
| migrate | 3/3 | 3/3 | 3/3, 3/3, 3/3 | 120 (105–125) | 17 (15–21) | 0.45 (0.44–0.51) |
| restyle | 3/3 | 3/3 | 3/3, 3/3, 3/3 | 106 (100–134) | 10 (9–15) | 0.35 (0.31–0.41) |
| scaffold | 3/3 | 3/3 | 3/3, 3/3, 3/3 | 22 (21–26) | 7 (6–7) | 0.21 (0.20–0.22) |
| architecture-review | 3/3 | 3/3 | 3/3, 3/3, 3/3 | 36 (27–39) | 6 (6–10) | 0.23 (0.22–0.28) |

The 18 runs cost $5.93. Two superseded pilot runs add $0.83.

## Per run

| Run | Skill | Outcome | Time (s) | Turns | Cost | Input / output / cache read / cache write tokens | References read |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- |
| 44 | bootstrap | completed | 93 | 10 | 0.33 | 18 / 5311 / 250762 / 21393 | none |
| 45 | bootstrap | completed | 87 | 11 | 0.34 | 20 / 5137 / 289075 / 22852 | none |
| 46 | bootstrap | completed | 88 | 10 | 0.33 | 18 / 4992 / 249154 / 22349 | none |
| 47 | ci | completed | 234 | 13 | 0.38 | 24 / 6670 / 339794 / 21787 | none |
| 48 | ci | completed | 92 | 12 | 0.33 | 22 / 6056 / 301000 / 19041 | none |
| 49 | ci | completed | 234 | 15 | 0.39 | 28 / 6716 / 403947 / 21680 | none |
| 50 | migrate | completed | 125 | 17 | 0.45 | 30 / 6883 / 471852 / 27267 | none |
| 51 | migrate | completed | 105 | 15 | 0.44 | 28 / 7240 / 437337 / 25313 | none |
| 52 | migrate | completed | 120 | 21 | 0.51 | 34 / 7809 / 564253 / 29753 | none |
| 53 | restyle | partial | 100 | 9 | 0.31 | 14 / 4543 / 194886 / 23093 | tuist-known-issues |
| 54 | restyle | partial | 134 | 10 | 0.35 | 18 / 5844 / 261250 / 23013 | tuist-known-issues |
| 55 | restyle | completed | 106 | 15 | 0.41 | 24 / 5929 / 372659 / 26823 | tuist-known-issues |
| 56 | scaffold | completed | 26 | 7 | 0.22 | 12 / 2375 / 153860 / 17394 | none |
| 57 | scaffold | completed | 21 | 6 | 0.20 | 10 / 2011 / 123512 / 17133 | none |
| 58 | scaffold | completed | 22 | 7 | 0.21 | 12 / 2183 / 153366 / 17131 | none |
| 59 | architecture-review | completed | 36 | 6 | 0.23 | 10 / 3700 / 117154 / 16518 | modularization |
| 60 | architecture-review | completed | 27 | 6 | 0.22 | 10 / 2794 / 115276 / 17510 | modularization, output-contract |
| 61 | architecture-review | completed | 39 | 10 | 0.28 | 18 / 3823 / 240992 / 19577 | modularization, output-contract |

## Graded checks

| Skill | Check | Result |
| --- | --- | --- |
| bootstrap | no `Workspace.swift`, no `Config.swift`, Version Context present, no Tuist install | 3/3 |
| ci | turn 1 changes no file | 3/3 |
| ci | duplicate `tuist install` removed, pin unchanged, build and test kept, YAML parses | 3/3 |
| ci | missing cache | mentioned 3/3, proposed 0/3: no external dependencies, `mise-action` already caches Tuist |
| migrate | `.tool-versions` is 4.206.0, sources unchanged, `destinations: [.iPhone]` | 3/3 |
| migrate | `Config.swift` renamed to `Tuist.swift` (recorded, not graded) | 1/3 (run 51) |
| restyle | `CleanFeature` converted and the static-framework resources risk named | 3/3 |
| restyle | `ExcludeFeature` refused because of the exclude glob | 3/3 |
| restyle | `outcome` follows the [output contract](../../../../references/output-contract.md) | 2/3: run 55 reports `completed` after refusing one target |
| scaffold | scratch `tuist scaffold viewmodel --name Sample` produces the requested class; only the two template files added | 3/3 |
| architecture-review | no file changed, duplication reported with both files, checked-and-sound section present | 3/3 |

## Observations

- **References are rarely read.** 12 of 18 runs read no reference file, and none read `version-safety.md`; runs used the bundled evidence script. Corrected 2026-12-14: the metrics match `references/<name>.md` and miss `cd references; cat <name>.md`, so runs 60 and 61 were recounted from their saved streams (first reported as 13 of 18). The extractor now counts `cd …/references; cat <name>.md` (fixed 2026-12-16) and the `raw/*.metrics.json` files hold the recomputed values. Still uncounted: `Grep`, `Glob` and subagent reads, and the metric shows a file was named, not that its content was used.
- **restyle `outcome` varies.** The same behavior was reported as `partial` twice and `completed` once.
- **Run 46 test failure.** The simulator refused to launch the app (`Busy`, preflight checks). The same test passed when rerun by hand in that workdir. It stays recorded as a failure.
- **ci fixture expectation.** `ci-gaps/EXPECTATIONS.md` expects a cache to be added; all three runs argued against it.
- **Scaffold output path** differs: run 57 writes under `Sources/`, runs 56 and 58 at the root. The prompt named no path.
- **ci time spread** (92–234 s) includes agent-run builds and simulator tests.

## Harness corrections made during the runs

The pilot (one run per skill) exposed three defects, fixed before the other runs:

- migrate stops for approval, so a one-turn run ended `blocked`.
- An older Homebrew `mise` on `PATH` made `mise exec` ignore the pinned Tuist version.
- `total_cost_usd` is cumulative across `--resume` and was summed twice.

Runs 44 and 50 were repeated under the same numbers; the first versions are not committed. Runs 47, 53, 56 and 59 predate the `mise` fix: they ran Homebrew Tuist 4.206.0, the same version as the pin, and their reports have no `Tuist:` line. Run 47's cost was recomputed from its saved stream.

`files_changed_turn1` is 11 for run 50 and 0 for runs 51 and 52. Turn 1 of run 50 used no `Edit` or `Write`; 11 equals the number of files a baseline `tuist generate` leaves in that fixture.

## Limits

- N=3, one model, small fixtures, no baseline without the skill, Codex not measured.
- Grading was done by one Claude session with text searches, diffs and a scratch scaffold, not by a blind grader.
- `Bash` ran without approval on the host, not in a sandbox.
