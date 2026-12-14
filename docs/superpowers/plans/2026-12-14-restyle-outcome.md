# restyle `outcome` Rule Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `ios-tuist-restyle` reports the same `outcome` every time it converts one named target and refuses another: `partial`.

**Architecture:** The cause is a conflict between two instructions. `references/output-contract.md` defines `partial` as "some requested steps done, others not", while the skill's own example reports `completed` for one converted and one refused target. Three runs split 2 `partial` / 1 `completed`. Fix the skill (inline rule and example), not the shared contract, then measure.

**Tech Stack:** Markdown, bash, Ruby (stdlib), the harness from `docs/superpowers/plans/2026-12-14-skill-n3-runs.md`.

**Spec:** `docs/superpowers/benchmarks/2026-12-14-skill-n3/README.md` (graded checks, restyle `outcome`) and `references/output-contract.md`.

## Global Constraints

- Branch `fix/restyle-outcome` from `develop`.
- No change to any `description:`, to `references/`, or to another skill. The README routing-evaluation rule applies to `description:` changes only, so it is not triggered.
- The rule is written inline in `SKILL.md`: rules reachable only through a link have been skipped in earlier runs.
- `outcome` values stay `completed | refused | blocked | partial`.

## Review Focus

- All named targets converted must stay `completed`; the new rule must not push models toward `partial`.
- All named targets refused must be `refused` with `files_changed: []`, not `partial`.
- "Refusal is complete, never a partial conversion" (Core Rule) must not read as forbidding the `partial` outcome value.
- A refused target must appear both under Unverified Items and in `unverified`, as the contract requires for `partial`.

---

### Task 1: Rule, example and diagram

**Files:**
- Modify: `skills/ios-tuist-restyle/SKILL.md` (Core Rule; Output Contract example; Machine-readable result)
- Modify: `docs/skills/ios-tuist-restyle.md` (diagram and the sentence "A mixed conversion and refusal can be a completed run…")
- Modify: `docs/skills/README.md` (remove the restyle follow-up), `CHANGELOG.md` (`[Unreleased]` → Fixed)
- Test: `tests/output-contract/test-parse-skill-result.sh`

- [ ] **Step 1: Write the failing test.** After the inline-example loop, parse the restyle example and assert `outcome == "partial"` and that `unverified` has an item starting with `SharedUI`.
- [ ] **Step 2: Run** `./tests/output-contract/test-parse-skill-result.sh`. Expected: FAIL on the new assertion only.
- [ ] **Step 3: Edit `SKILL.md`.**
  - Core Rule: "never a partial or best-effort conversion" becomes "never a partial or best-effort conversion of that target".
  - Machine-readable result, after the allowed-values sentence, add:

    ```markdown
    Choose `outcome` from the per-target results:

    - every named target converted and validated: `completed`
    - every named target refused, or no target named: `refused`
    - at least one converted and at least one refused: `partial`, with one
      `unverified` item per refused target (`<target> not converted: <reason>`),
      also listed under Unverified Items

    Blocked and failed-validation cases follow the output contract.
    ```
  - Example block: `outcome: partial`, `unverified: ["SharedUI not converted: exclude pattern Sources/Preview/**"]`; add the matching line under an `Unverified Items:` heading in the human-readable example.
- [ ] **Step 4: Update the diagram page** so the mixed path ends in `outcome: partial`.
- [ ] **Step 5: Run** the parser test, `scripts/check-skill-links.sh`, `scripts/gen-skill-graph.sh --check README.md` and `tests/skills/*.sh`. Expected: all exit 0.
- [ ] **Step 6: Commit** `fix(restyle): report partial when some named targets are refused`.

### Task 2: Scenarios for the other two outcomes

**Files:**
- Modify: `scripts/run-skill-bench.sh`
- Test: `tests/harness/test-bench-stream-metrics.sh`

**Interfaces:**
- Produces: skills `restyle-clean` and `restyle-exclude` (fixture `restyle-candidate`), and env `SKILL_BENCH_DIR` (default `2026-12-14-skill-n3`) as the benchmark directory.

| skill | prompt | `BENCH_TEST_SCHEMES` |
|---|---|---|
| restyle-clean | Convert the CleanFeature target to buildable folders where it is safe. | `App CleanFeature` |
| restyle-exclude | Convert the ExcludeFeature target to buildable folders where it is safe. | `App ExcludeFeature` |

- [ ] **Step 1: Write the failing test:** `SKILL_BENCH_DIR=zz --print restyle-clean 1` shows the prompt above and `BENCH_DIR=zz`.
- [ ] **Step 2: Run** it. Expected: FAIL (usage error).
- [ ] **Step 3: Implement** the two cases and the env override.
- [ ] **Step 4: Run** all `tests/harness/*.sh`. Expected: exit 0.
- [ ] **Step 5: Commit** `test(harness): single-target restyle scenarios`.

### Task 3: Measure (9 runs) and report

**Files:** Create `docs/superpowers/benchmarks/2026-12-14-restyle-outcome/`.

- [ ] **Step 1:** With `SKILL_BENCH_DIR=2026-12-14-restyle-outcome`, run `restyle` 62–64, `restyle-clean` 65–67, `restyle-exclude` 68–70, one at a time, from a `bash` script.
- [ ] **Step 2:** Check each result block.

| scenario | pass when |
|---|---|
| restyle | `partial`, `unverified` names `ExcludeFeature`, only `Project.swift` changed |
| restyle-clean | `completed`, only `Project.swift` changed |
| restyle-exclude | `refused`, `files_changed: []` |

- [ ] **Step 3:** Write `README.md` with the nine results, cost and limits (N=3, one model, one fixture). A failure is reported as is; the wording is not tuned and rerun without the user's approval.
- [ ] **Step 4: Commit** `docs(benchmarks): restyle outcome after the rule change`.

## Execution roles

Codex implements Tasks 1–2. Claude runs Task 3 and commits. Task 3 is capped at $18 equivalent of plan usage (9 × $2); the earlier restyle runs cost $0.31–0.41 each.
