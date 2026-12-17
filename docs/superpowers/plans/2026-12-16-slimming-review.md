# SKILL.md slimming review Plan

> Implementation owner: **Codex** (script and tests). Claude writes the report and runs nothing against a model. No `skills/` file changes in this plan.

**Goal:** Decide with evidence whether shortening `SKILL.md` bodies is worth doing, before touching any skill.

**Why a review first:** the v0.9.7 measurements (runs 44–61, medians per skill) show cost and tokens following the *work done* (turns), not body size.

| skill | body words | median turns | median cache-read tokens | median time |
|---|---:|---:|---:|---:|
| architecture-review | 900 | 6 | 117,154 | 36 s |
| bootstrap | 1,106 | 10 | 250,762 | 88 s |
| ci | 881 | 13 | 339,794 | 234 s |
| migrate | 1,410 | 17 | 471,852 | 120 s |
| restyle | 1,813 | 10 | 261,250 | 106 s |
| scaffold | 2,090 | 7 | 153,366 | 22 s |

Scaffold has the longest body and the fewest tokens and shortest time of the four hands-on skills. A body is read once per invocation; the cache-read tokens come from re-reading the whole context on every turn. Estimate (unverified): at about 1.9 tokens per word (baseline: 7,622 tokens for 4,080 words), scaffold's body is roughly 4k tokens. *Correction after Task 1:* the body is re-read on every turn, so it is about 18% of scaffold's cache-read tokens (6–18% across the six), not under 1%. See the report for what that implies.

## Global Constraints

- `skills/**`, `references/**` and every `description:` stay unchanged, so the routing evaluation rule is not triggered.
- Report-only: the script prints a table and does not gate CI.
- Token figures are estimates (`chars/4` or words × a stated ratio), never tokenizer counts.

## Review Focus

- A skill with a missing metrics file or a missing run must be skipped with a visible `n/a`, not shown as zero.
- A two-turn skill (ci, migrate) must use the final cumulative cost and tokens, as `bench-stream-metrics.sh` already does; summing turns would double count.
- Medians over N=3 only; the report must say N=3, one model, one fixture per skill, and that six points cannot establish a correlation.

---

### Task 1: Size versus usage report (Codex, then Claude)

**Files:**
- Create: `scripts/bench-size-vs-usage.sh`, `tests/harness/test-bench-size-vs-usage.sh`, `tests/harness/fixtures/size-vs-usage/` (two tiny `*.metrics.json` plus a stub skill-metrics table)
- Create (Claude): `docs/superpowers/benchmarks/2026-12-16-slimming-review/README.md`
- Modify: `.github/workflows/lint.yml` (one test step), `docs/skills/README.md` (Open follow-ups)

**Interfaces:**
- Consumes: `docs/superpowers/benchmarks/2026-12-14-skill-n3/raw/*.metrics.json` (fields `num_turns`, `duration_ms`, `cost_usd`, `cache_read_tokens`, `cache_creation_tokens`, `output_tokens`) and `scripts/skill-metrics.sh` output for body words.
- Produces: `scripts/bench-size-vs-usage.sh <benchmark-dir>` prints one row per skill: body words, estimated body tokens, median turns, median cache-read tokens, median cost, median seconds, and body tokens as a percentage of median cache-read tokens.

- [ ] **Step 1: Write the failing test** `test-bench-size-vs-usage.sh`: with the fixture directory, expects a row for the present skill with the median of its two runs, `n/a` for a skill without metrics, and exit 1 for a missing directory.
- [ ] **Step 2: Run it and confirm it fails** (script missing).
- [ ] **Step 3: Implement the script.** Body words come from `skill-metrics.sh`; estimated tokens use the stated words-to-tokens ratio printed in the header.
- [ ] **Step 4: Run the test and the existing `tests/harness/*.sh`; all pass.**
- [ ] **Step 5 (Claude): Run the script on the real N=3 data and write the report** with the table above regenerated, the share-of-tokens column, and a limits section (N=3, one model, no baseline of a shortened body).
- [ ] **Step 6: Commit** (Claude; Codex cannot).

**Decision gate (user):** read the report, then choose.

| Outcome | Next |
|---|---|
| Body share of tokens is small, as estimated (recommended) | Close "slim bodies" as not worth it for speed; keep only quality edits (below). Record the finding in `docs/skills/README.md`. |
| User wants shorter bodies for readability anyway | Separate plan: scaffold and test-target only, each edit measured N=3 against the run 56–58 baseline, `description:` untouched. |

## Quality items found while measuring (not slimming)

Not part of this plan; offered as the better use of the next release.

- `ci-gaps` expects a cache; 3/3 runs argued against it (no external dependencies). Fix the expectation, not the skill.
- `ios-tuist-test-target` description uses `not for`; harmonizing it needs the routing re-run.
- `ios-tuist-dependency` result example is in a `yaml` fence on purpose; leave as is.
