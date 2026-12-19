# Simulator Selection Rule for ci and migrate Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stop `ios-tuist-ci` and `ios-tuist-migrate` from losing about two minutes to a destination that matches a simulator runtime below the project's deployment target, and measure whether the rule helps.

**Architecture:** Put a short inline rule in the Validation section of the two SKILL.md bodies (not in a reference: 12 of 18 N=3 runs read no reference, so a reference would rarely be seen). Measure N=3 before and after on the current machine with the existing runner, and merge only if the before runs show the problem.

**Tech Stack:** bash, `scripts/run-skill-bench.sh`, `scripts/bench-turn-timeline.sh`, `scripts/bench-stream-metrics.sh`, Xcode 27.3, Tuist 4.206.0.

**Spec:** [slow-skills report](../benchmarks/2026-12-19-slow-skills/README.md)

**Status (2026-12-19): Task 1 done; Tasks 2-4 not pursued.** The before runs reproduced the failed destination in 5 of 6 runs, so the Task 1 gate was met, but each failed call took 1-2 s and the 122 s calls of the earlier runs did not recur. There is almost nothing to save, so the SKILL.md rule and the after runs were not run. Results: [before runs](../benchmarks/2026-12-19-simulator-rule-before/README.md). The runner accepts no `/` in the output folder name, so the folder is `2026-12-19-simulator-rule-before`, not `.../before/`.

## Global Constraints

- Change only the Validation text of `skills/ios-tuist-ci/SKILL.md` and `skills/ios-tuist-migrate/SKILL.md`. Do not touch `description:`, handoffs, the Output Contract or any reference, so no routing re-run is needed.
- The rule must stay true on Xcode 26 and earlier (Simulator.app exists) and on Xcode 27 (DeviceHub.app replaces it). It must not tell the agent to open either app.
- `skills/ios-tuist-ci/SKILL.md` already says never to remove a validation step; the rule must not reduce validation coverage.
- Raw stream-json stays outside the repository; reports use `basename` and no personal paths or emails.

## Review Focus

- No installed simulator is at or above the deployment target: the skill must report validation as not run or blocked, with the reason, not loop or invent a destination.
- Several simulators qualify: choose deterministically (highest runtime, then first iPhone), so runs are comparable.
- The deployment target is written in either syntax (`.iOS("17.0")` in current Tuist, `.iOS(targetVersion: "17.0", devices: [...])` in 3.x manifests such as `migrate-candidate`).
- The manifest declares no deployment target: say so and use the lowest available iPhone runtime only after reporting the assumption.
- A machine with old runtimes installed (this one has 15.4 and 16.1) versus a clean one: the before runs show whether the failure reproduces here at all.

---

### Task 1: Before runs on the current environment

Claude runs this; Codex cannot run `claude -p`.

**Files:**
- Create: `docs/superpowers/benchmarks/2026-12-19-simulator-rule/before/` (summary and per-run metrics, no raw streams)

**Interfaces:**
- Consumes: `scripts/run-skill-bench.sh <skill> <run-number>` (skills `ci`, `migrate`), `scripts/bench-stream-metrics.sh`, `scripts/bench-turn-timeline.sh`
- Produces: runs 62-64 (ci) and 65-67 (migrate) on unchanged `develop` (v0.9.8), plus a table of total, tool and model seconds and the number of `xcodebuild` calls whose output contains `doesn't match` and `deployment target`

- [ ] **Step 1: Confirm `git diff develop -- skills` is empty and `xcodebuild -version` is 27.3; record both.**
- [ ] **Step 2: Run `scripts/run-skill-bench.sh ci 62` to `64` and `migrate 65` to `67`, one pilot first (`ci 62`), then the rest if it completes.**
- [ ] **Step 3: Extract metrics and timelines for all six runs; count failed-destination `xcodebuild` calls from the raw streams.**
- [ ] **Step 4: Gate.** If no before run shows a failed destination, stop and report: the rule has nothing to fix on this machine now. Continue to Task 2 only if at least one does, or the user decides to proceed on the earlier evidence (runs 47 and 49 on Xcode 27.2).

### Task 2: The rule (Codex)

**Files:**
- Modify: `skills/ios-tuist-ci/SKILL.md` (Validation, around lines 102-110)
- Modify: `skills/ios-tuist-migrate/SKILL.md` (Validation, around lines 143-150)
- Create: `tests/skills/test-simulator-rule.sh`

**Interfaces:**
- Consumes: the existing `## Validation` section of each file.
- Produces: the same paragraph in both files, below the existing numbered or prose requirements:

```text
Simulator for build and test: list candidates with
`xcrun simctl list devices available --json` and pick an iPhone whose
runtime is at least the project's deployment target (read it from the
manifest). Pass its UDID as `-destination "id=<udid>"`; do not use
`name=` destinations, which can match a runtime below the target and
fail. Pick the highest qualifying runtime, then the first iPhone. Do not
look for or open Simulator.app or DeviceHub.app: Xcode 27 replaced the
standalone Simulator app, and `simctl` and `xcodebuild` need neither. If
no simulator qualifies, report build/test as not run and say why under
Unverified Items.
```

- [ ] **Step 1: Write `tests/skills/test-simulator-rule.sh`** (style of the other `tests/skills/*.sh`): both files contain `xcrun simctl list devices available` and `Unverified Items` inside the Validation section; neither contains `open -a`; both frontmatter `description:` blocks equal the ones on `develop`.
- [ ] **Step 2: Run it and confirm it fails.**
- [ ] **Step 3: Insert the paragraph into both Validation sections exactly as above.**
- [ ] **Step 4: Run the new test, `tests/skills/*.sh`, `scripts/check-skill-links.sh`, `scripts/sync-skill-resources.sh --check`, `scripts/gen-skill-graph.sh --check README.md`; all pass.**
- [ ] **Step 5: Commit.**

### Task 3: After runs and report

Claude runs this.

**Files:**
- Create: `docs/superpowers/benchmarks/2026-12-19-simulator-rule/README.md`, `.../after/`

**Interfaces:**
- Consumes: Task 1 table, Task 2 branch checked out in the working tree (the runner loads the working tree as the plugin).
- Produces: runs 68-70 (ci) and 71-73 (migrate) and a before/after table.

- [ ] **Step 1: Run `scripts/run-skill-bench.sh ci 68` to `70` and `migrate 71` to `73`.**
- [ ] **Step 2: Build the same table as Task 1 and add: valid result block, outcome, harness generate/build/test, and the number of references read.**
- [ ] **Step 3: Write the report with the pass rule below, the limits, and a decision.**

**Pass rule (all must hold to merge the rule):**
- Before runs reproduced the failed destination in at least 1 of 6 runs (Task 1 gate).
- After runs show 0 of 6 failed-destination calls.
- ci median total is not higher than before, and migrate median total is not more than 10% higher.
- 6 of 6 valid result blocks, same outcomes as before, harness generate/build/test unchanged.
- If the rule makes an after run report validation as not run on a machine that has a qualifying simulator, that is a failure.

### Task 4: PR

- [ ] **Step 1: Push and open a PR to `develop` only after the user approves; if the pass rule fails or the gate stopped, open a docs-only PR with the measurements and without the SKILL.md change.**

## Limits to state in the report

N=3 per skill, one fixture each, one model, one machine; the before runs and the after runs are not interleaved, so runner and Claude-side variance remains. The DeviceHub effect cannot be measured here because no run searched for Simulator.app; the sentence is a precaution, not a measured fix. Cost is about $5 of plan usage for 12 runs.
