# bench-stream-metrics `cd references` Reads Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/bench-stream-metrics.sh` counts a reference file as accessed when a command first does `cd <...>/references` and then names the file, and the reports that relied on the old count are corrected.

**Architecture:** `references_read` today matches only the text `references/<name>.md` inside a `Read` path or `Bash` command. Models also run `cd …/references; cat modularization.md`, which names no `references/` prefix. Add a small working-directory state to the `Bash` scan. No new tool, no benchmark rerun: the saved streams are re-read.

**Tech Stack:** bash, Ruby (stdlib).

**Spec:** `scripts/bench-stream-metrics.sh` and `tests/harness/test-bench-stream-metrics.sh`. Evidence of the miss, from the 36 saved streams: runs 60, 61, 65 and 71 each have a `cd …/references` command whose files the extractor did not count.

## Global Constraints

- Branch `fix/bench-metrics-cd-reads` from `develop`.
- `references_read` keeps its meaning: a file name that a command or `Read` path names, not proof that its content entered the model's context. Report text must say "accessed" or "named", not "understood".
- Existing outputs must not change for streams without a `cd … references` command. The current assertions (`ci.md`, `versions.md` order; costs; usage) keep passing.
- No change under `skills/`, `references/`, `tests/fixtures/`.

## Review Focus

- `cd …/references` followed by `cd` to another directory must stop the bare-name matching.
- `cd …/notreferences` or `cd …/references-old` must not start it.
- A bare `*.md` after `cd …/references` names no single file: record `(all)`.
- A bare `foo.md` with no `cd` must not count.
- `Grep`, `Glob` and subagent (`Agent`) reads stay uncounted. State this in the report text, do not guess.

---

### Task 1: Extractor (Codex)

**Files:**
- Modify: `scripts/bench-stream-metrics.sh`
- Create: `tests/harness/fixtures/stream-cd-references.jsonl` (synthetic, one assistant event per `Bash` command below)
- Test: `tests/harness/test-bench-stream-metrics.sh`

**Interfaces:**
- Produces: the same JSON object as before; `references_read` gains entries from the rule below, still unique and sorted.

Rule: split a `Bash` command on `;`, `&&`, `||`, `|` and newlines into segments, in order. A segment `cd <path>` (optionally quoted) sets "in references" when the last path component is exactly `references`, and clears it for any other `cd` target. While set, a token that is a bare file name ending in `.md` counts as `<name>.md`, and the token `*.md` counts as `(all)`.

| command | `references_read` |
|---|---|
| `cd /x/skills/s/references; cat a.md; sed -n 1,5p b.md` | `a.md`, `b.md` |
| `cd /x/skills/s/references && ls && cat c.md` | `c.md` |
| `cd /x/references && cd /y/project && cat d.md` | none |
| `cd /x/references-old && cat e.md` | none |
| `cd /x/references; cat *.md` | `(all)` |
| `cat notes.md` | none |
| `cat "/x/references/f.md"` | `f.md` |

- [ ] **Step 1: Write the failing test.** One fixture event per row; run the extractor on each event alone and assert the table. Keep the existing assertions.
- [ ] **Step 2: Run** `./tests/harness/test-bench-stream-metrics.sh`. Expected: FAIL on the first `cd` row only.
- [ ] **Step 3: Implement** the rule in the `Bash` branch of the Ruby block.
- [ ] **Step 4: Run** all `tests/harness/*.sh`. Expected: exit 0.
- [ ] **Step 5: Commit** `fix(harness): count references read after cd`.

### Task 2: Recompute and correct reports (Claude)

**Files:**
- Modify: `docs/superpowers/benchmarks/{2026-12-14-skill-n3,2026-12-14-restyle-outcome,2026-12-16-known-issues-wording}/raw/*.metrics.json` (only `references_read`), and their `README.md` where a table or sentence depends on it.

- [ ] **Step 1:** Re-run the extractor on the saved streams for runs 44–73 (`$TMPDIR/skill-bench/`, turn 2 files included for ci and migrate) and replace only `references_read` in each committed metrics file. Run from a `bash` script; stop if a stream is missing.
- [ ] **Step 2: Check** against the hand-corrected table in the N=3 report: runs 60 and 61 must show `output-contract, modularization` and `modularization, output-contract`, and 12 of 18 runs read none.
- [ ] **Step 3: Correct the wording.** Run 71 `cd`'d into `references` and ran `grep -n -A12` on `tuist-known-issues.md`. Read that command's result in the stream; if it printed the #9289 entry, change "Reads known issues" for 71 to yes and "Only two runs read the entry" to three, and keep the limit that reading is not understanding. Add to the N=3 report's Limits the three uncounted channels: `Grep`, `Glob`, subagents.
- [ ] **Step 4:** `scripts/check-skill-links.sh`, `tests/harness/*.sh`, `git diff --check`; confirm `git diff --stat develop -- skills references tests/fixtures` is empty.
- [ ] **Step 5: Commit** `docs(benchmarks): recompute reference reads with the cd rule`.

## Execution roles

Codex implements Task 1; Claude does Task 2 and commits. No model runs, no usage cost.
