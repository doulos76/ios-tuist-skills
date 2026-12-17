# Routing check after the test-target description edit — 2026-12-18 vs 2026-11-14

Condition `plugin-only`, N=1 per case, 45 cases (`tests/routing/cases.yaml`, identical `cases_sha256`). Required by the README rule because `ios-tuist-test-target` changed its `description:` (`; not for` became `. Not for`; the wording is otherwise the same).

| | 2026-11-14 | 2026-12-18 |
|---|---|---|
| Model | `claude-opus-5-5` | `claude-opus-5-5` (all 219 model fields in `raw/`; set with `ANTHROPIC_MODEL`) |
| Claude Code | 2.1.325 | 2.1.346 |
| Plugin | 0.9.2 | 0.9.7 |
| Budget/case | $0.60 | $0.60 |
| Accuracy | 45/45 (100.0%) | **45/45 (100.0%)** |
| Forbidden-skill violations | 0 | 0 |
| Negative cases selecting a plugin skill | 0 | 0 |
| Rows ending `eof` / `no-output` | 0 / 0 | 0 / 0 |
| Known cost | $2.68 | $2.66 over 18 cases (27 cases stop at the `Skill` call, cost unknown) |

Stops: 27 at the `Skill` call, 18 at `result` (the 18 `none`-expected cases). The three `test-target` cases (`pos-testtarget-en`, `pos-testtarget-ko`, `adj-testtarget-ui`) select `ios-tuist-test-target`.

## Pass rule

All four conditions in the README hold: forbidden-skill violations 0, accuracy 45/45 (at least 43 required), no `negative` case selects a plugin skill, 0 rows end `eof`.

## Limits

- The run used the working tree with the edit uncommitted, so `meta.json` records the parent commit `4c1e8aa`. `--plugin-dir` points at the repository, so the edited description was the one under test.
- Comparing each skill's frontmatter with the 2026-11-14 revision (`d18ebd7`) shows `ios-tuist-test-target` as the only changed one.
- Claude Code and plugin versions changed since 2026-11-14; with one description changed and 45/45 on both sides, this shows no routing regression, not that the edit improved routing.
- N=1 per case, one model. `raw/` stays local (gitignored); `results.jsonl` and `observe/` hold the recorded selections.

New baseline for future description-change PRs: **45/45 on `claude-opus-5-5`, Claude Code 2.1.346**.
