# Module scenario rerun after usage validation (2026-12-05)

Claude, `large-graph` scenario 1 (`ios-tuist-module`), **N=3** (runs 29-31). Goal: confirm that module result blocks satisfy the stricter `usage` check from #93.

## Setup

- Plugin revision `4f55986` (develop after #93), Tuist 4.206.0, Claude Code 2.1.335, model `claude-opus-5-5`.
- `claude -p ... --setting-sources project --plugin-dir <repo> --permission-mode acceptEdits --allowedTools "Read Grep Glob Bash" --max-budget-usd 1 --output-format json`
- Cost: $0.459, $0.398, $0.414 (total $1.27), all `success`.

## Result

| Run | generate / build / test | `ios-tuist-result` block |
|---|---|---|
| 29 | pass / pass / pass | invalid (schema): `status`, `changes`, `edges_added`; required fields missing |
| 30 | pass / pass / pass | malformed YAML (`from: X, to: Y, usage: Z` without braces) |
| 31 | pass / pass / pass | invalid (schema): `new_target`, `linkage`, `edges_added`; required fields missing |

**0/3 valid.** The `usage` check was never reached, so this run does not measure it. The `usage` values written under the off-contract `edges_added` key were all `file:line`.

## Observation

- None of the three sessions made any tool call mentioning `output-contract` (session transcripts); each wrote the block without the schema.
- The 2026-11-14 run 28 (valid block, same scenario and model, Claude Code 2.1.325) did read `references/output-contract.md`.
- `skills/ios-tuist-module/SKILL.md` only links to the contract and has no inline block example. `ios-tuist-dependency` has one (added in #83).

Inference, not isolated by a run: block validity depends on whether the agent opens the linked contract, and an inline example would remove that dependency. The sentence added in #93 is not a likely cause, since it adds no schema fields, but no run isolates it.

## Limits

N=3, one scenario, one model. `none-found` was not exercised: the module skill adds edges only with a verified usage site.
