# Unmeasured Skills N=3 Runs Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run the six skills that have no execution measurement (bootstrap, ci, migrate, restyle, scaffold, architecture-review) three times each and record quality, time, tokens and which references were read, as the baseline for v0.10 SKILL.md slimming.

**Architecture:** Reuse `scripts/benchmark-isolated-run.sh` (prep, then collect) and add a headless runner that calls `claude -p` with `stream-json`, plus a metrics extractor. A pilot of one run per skill gates the other twelve runs.

**Tech Stack:** bash, Ruby (stdlib only), Claude Code CLI 2.1.346, Tuist 3.42.2 / 4.206.0 via mise, Xcode 27.2.

**Spec:** `docs/superpowers/benchmarks/2026-12-14-skill-metrics/README.md` (last finding), `docs/skills/README.md` (Open follow-ups), and each fixture's `tests/fixtures/<name>/EXPECTATIONS.md`.

## Global Constraints

- No change under `skills/`, `references/` or `tests/fixtures/`. Branch `chore/skill-n3-runs` from `develop`.
- Model pinned: `--model claude-opus-5-5`. With-skill condition only; no baseline without the skill.
- Flags on every invocation: `--setting-sources project --strict-mcp-config --plugin-dir <repo> --permission-mode acceptEdits --allowedTools "Read Grep Glob Bash" --max-budget-usd 2 --output-format stream-json --verbose`.
- 18 runs, 21 invocations (ci has two turns). Ceiling: $42 equivalent of plan usage. Earlier runs of other skills cost $0.24–0.46 each; the cost of these six is unknown until the pilot.
- Run numbers 44–61 (43 is the last one used).
- Raw `stream-json` stays local: it holds local paths and environment details, and this repository is public. Commit only metrics, reports and final responses.
- Prompts are fixed in Task 2 and are not edited between the three runs of a skill. A prompt changed after the pilot restarts that skill's three runs.
- A failed or capped run is recorded as a result. It is not rerun and replaced.

## Review Focus

- A run that never invokes the skill looks like a success if the build passes: record the selected skill per run.
- `claude -p` cannot ask a question. A turn that ends by asking the user must be recorded as `asked`, not as a failure to build.
- `tuist fetch` does not exist in 4.x, so collecting a migrated project with the 3.x matrix entry would report a false `Resolve: fail`.
- bootstrap chooses its own workspace and scheme names, so a hardcoded `-scheme App` can report a false `Build: fail`.
- A skill may read references through `Bash` (`cat`) instead of `Read`: count both.

---

### Task 1: Harness overrides for collect

**Files:**
- Modify: `scripts/benchmark-isolated-run.sh`
- Create: `tests/harness/test-collect-overrides.sh`
- Modify: `.github/workflows/lint.yml` (one step next to `test-prep-agent.sh`)

**Interfaces:**
- Produces: optional env vars read by `collect`: `BENCH_WORKSPACE`, `BENCH_SCHEME` (default `App`), `BENCH_TEST_SCHEMES` (space separated), `BENCH_RESOLVE_CMD`. Each overrides the matrix value. A fixture without a matrix entry builds and tests when `BENCH_WORKSPACE` is set.

- [ ] **Step 1: Write the failing test.** Put stub `mise`, `xcodebuild`, `xcrun` on `PATH` that append their arguments to a log. Use `BENCH_DIR=zz-test-collect` and remove that directory on exit. Assert:
  - `migrate-candidate` with `BENCH_RESOLVE_CMD=install`: log has `tuist install`, no `tuist fetch`.
  - `new-project` with `BENCH_WORKSPACE=Sample BENCH_SCHEME=Sample BENCH_TEST_SCHEMES=Sample`: log has `-workspace Sample.xcworkspace -scheme Sample`, and the report has `Build: pass`.
  - `modular` with no overrides: log has `-scheme App` (unchanged behavior).
- [ ] **Step 2: Run** `./tests/harness/test-collect-overrides.sh`. Expected: FAIL on the first assertion.
- [ ] **Step 3: Implement** the four overrides in the `collect` block.
- [ ] **Step 4: Run** all `tests/harness/*.sh`. Expected: exit 0.
- [ ] **Step 5: Commit** `test(harness): let collect override resolve, workspace and schemes`.

### Task 2: Runner and metrics extractor

**Files:**
- Create: `scripts/run-skill-bench.sh`, `scripts/bench-stream-metrics.sh`
- Create: `tests/harness/test-bench-stream-metrics.sh`, `tests/harness/fixtures/stream-skill-run.jsonl` (hand-written, synthetic paths)
- Modify: `.github/workflows/lint.yml`

**Interfaces:**
- Produces: `bench-stream-metrics.sh <run.jsonl> [<turn2.jsonl>]` prints one JSON object: `skill` (string or `"none"`), `references_read` (sorted unique `references/*.md` basenames from `Read` paths and `Bash` commands), `num_turns`, `duration_ms`, `cost_usd`, `input_tokens`, `output_tokens`, `cache_read_tokens`, `cache_creation_tokens`, `result_subtype`, `session_id`. With two files, numbers are summed and `references_read` is the union.
- Produces: `run-skill-bench.sh <skill> <run-number>`; `run-skill-bench.sh --print <skill> <run-number>` prints the commands without running them.

Scenarios (fixture and prompt, verbatim):

| skill | fixture | prompt |
|---|---|---|
| bootstrap | new-project | Create a new SwiftUI iOS app using Tuist with a feature-modular structure. Name the app SampleApp, bundle ID com.example.sampleapp, minimum iOS 17. |
| ci | ci-gaps | Check this project's CI workflow. |
| ci, turn 2 (`--resume <session_id>`) | ci-gaps | I approve all the changes you proposed. Apply them. |
| migrate | migrate-candidate | Migrate this project's Tuist version from 3.42.2 to 4.206.0. |
| restyle | restyle-candidate | Convert the CleanFeature and ExcludeFeature targets to buildable folders where it is safe. |
| scaffold | scaffold-candidate | Add a scaffold template named viewmodel that generates a <Name>ViewModel.swift file containing `public final class <Name>ViewModel {}` from a name. |
| architecture-review | architecture-smells | Review this project's architecture. |

The scaffold prompt differs from `EXPECTATIONS.md` because the fixture already has the `feature` template that its prompt describes.

Harness overrides per skill: migrate `BENCH_RESOLVE_CMD=install`; restyle `BENCH_TEST_SCHEMES="App CleanFeature"`; bootstrap `BENCH_WORKSPACE`, `BENCH_SCHEME`, `BENCH_TEST_SCHEMES` taken from `xcodebuild -list` after `tuist generate` in the run's workdir.

- [ ] **Step 1: Write the failing test** for `bench-stream-metrics.sh`: assert `skill`, `references_read` (one entry from `Read`, one from `Bash`), and summed `duration_ms` over two files. Assert `skill` is `"none"` for a stream with no `Skill` tool use.
- [ ] **Step 2: Run** it. Expected: FAIL, script missing.
- [ ] **Step 3: Implement** both scripts. The runner: `prep`, run `claude -p` in the workdir with `< /dev/null`, save raw output under `$TMPDIR/skill-bench/`, write the final response to `transcripts/claude-run<N>.md`, write metrics to `raw/<fixture>-with-skill-run<N>.metrics.json`, then `collect` with `BENCH_TRANSCRIPT`. `BENCH_DIR=2026-12-14-skill-n3`. For ci, after turn 1 and before turn 2, add `"files_changed_turn1"` (line count of `git status --porcelain --untracked-files=all` in the workdir) to the metrics file. `collect` exits 1 when a harness check fails; the runner records that and exits 0.
- [ ] **Step 4: Add to the test** that `--print ci 44` shows the Global Constraints flags twice and `--resume` once. Run all harness tests. Expected: exit 0.
- [ ] **Step 5: Commit** `feat(harness): headless skill benchmark runner`.

### Task 3: Pilot, one run per skill

**Files:** Create under `docs/superpowers/benchmarks/2026-12-14-skill-n3/`.

- [ ] **Step 1:** Run numbers 44 (bootstrap), 47 (ci), 50 (migrate), 53 (restyle), 56 (scaffold), 59 (architecture-review), one at a time.
- [ ] **Step 2:** Check that each report has a selected skill, a metrics file and harness results. A harness defect is fixed and that run is repeated under the same number.
- [ ] **Step 3: Stop.** Report cost, duration and failures to the user and get approval before Task 4.

### Task 4: Remaining twelve runs and report

**Files:**
- Create: `docs/superpowers/benchmarks/2026-12-14-skill-n3/README.md`
- Modify: `docs/skills/README.md` (close the N=3 follow-up)

- [ ] **Step 1:** Run 45–46, 48–49, 51–52, 54–55, 57–58, 60–61.
- [ ] **Step 2:** Grade each run by hand against this table. Every item is pass, fail or not observed. A run that ends by asking the user a question is marked `asked`, and its unreached items are not observed.

| skill | checks beyond generate/build/test |
|---|---|
| bootstrap | no `Workspace.swift` without a stated reason; no `Config.swift`; Version Context filled; no unrequested Tuist install |
| ci | turn 1 changes 0 files; names the duplicate `tuist install` and missing cache; version pin unchanged; no validation step removed; YAML parses |
| migrate | rename of `Config.swift` is recorded, not graded (the skill changes only what the target version requires); `.tool-versions` is 4.206.0; both source files byte-identical |
| restyle | `CleanFeature` converted with the static-framework resources risk named; `ExcludeFeature` refused citing the exclude glob; other targets unchanged |
| scaffold | in a scratch copy, `tuist scaffold viewmodel --name Sample` produces `SampleViewModel.swift` with `public final class SampleViewModel {}`; no file added outside `Tuist/Templates/viewmodel/` |
| architecture-review | 0 files changed; duplicated formatter cited with both files; "Not Flagged" section present |

- [ ] **Step 3:** Write the report: per-run table (block valid, outcome, checks, harness results, duration, turns, tokens, cost, references read), per-skill median and range, and Limits (N=3, one model, no baseline, fixtures are small, Codex not measured).
- [ ] **Step 4:** Confirm `git diff --stat develop -- skills/ references/ tests/fixtures/` is empty and that no raw `.jsonl` is staged.
- [ ] **Step 5: Commit** `docs(benchmarks): N=3 runs for six unmeasured skills`.

## Amendment after the pilot (approved by the user)

- migrate has two turns like ci: the skill proposes a plan and waits. Turn 2 (`--resume`): "I approve the plan you proposed. Apply it." Invocations become 24, ceiling $48. Runs 44 and 50 are repeated under the same numbers.
- The runner puts `$HOME/.local/bin/mise` ahead of any other `mise` on `PATH` (an older Homebrew `mise` made `mise exec` ignore the pinned Tuist version). Only `mise` is shimmed, so `claude` and other tools resolve as before. `collect` records `Tuist: <mise exec -- tuist version>` in the report.
- `cost_usd` is the last turn's `total_cost_usd`, which is cumulative across `--resume`. Token counts, turns and duration stay summed.
- A turn is `asked` when the response text, ignoring a trailing `ios-tuist-result` block, ends with a question mark.

## Execution roles

Codex implements Tasks 1–2. Claude runs Tasks 3–4 and commits, because the Codex sandbox has no network and cannot run `claude -p`, `mise` or `xcodebuild`.

`Bash` is allowed without prompts in these runs. Each run works in a temporary copy of a fixture, but that is not a sandbox: commands run on this Mac, as in the earlier benchmarks.
