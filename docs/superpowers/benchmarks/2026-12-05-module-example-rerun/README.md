# Module rerun with an inline result block example (2026-12-05)

Claude, `large-graph` scenario 1 (`ios-tuist-module`), **N=3** (runs 32-34), after adding a result block example to `skills/ios-tuist-module/SKILL.md`. Previous: `../2026-12-05-module-usage-rerun/README.md` (runs 29-31, 0/3 valid).

## Setup

- Plugin revision `580c53c`, Tuist 4.206.0, Claude Code 2.1.335, model `claude-opus-5-5`; same command and $1 cap as runs 29-31.
- Cost: $0.432, $0.474, $0.452 (total $1.36), all `success`.

## Result

| Run | generate / build / test | `ios-tuist-result` block | edges claimed / measured | CI file edited |
|---|---|---|---|---|
| 32 | pass / pass / pass | valid | 3 / 3 | no |
| 33 | pass / pass / pass | valid | 3 / 3 | no |
| 34 | pass / pass / pass | valid | 3 / 3 | **yes** |

- **3/3 valid** (before: 0/3). All `usage` values were `path:line`, and each cited line is an import or a use of the moved symbol.
- `files_changed` counts exceed the harness count by 2 in every run because moved files are listed under both old and new paths.
- `none-found` was not exercised.

## CI file edit (not fixed here)

Run 34 added a `Test PricingKit` step to `.github/workflows/ci.yml`. This is against `references/testing.md` ("Never edit CI files") and the scenario expectation. The response disclosed the edit and the block listed the file, but `unverified` was empty.

Run 31 in the previous rerun also edited the CI file; that report did not mention it. So the behavior predates the example added here.

Neither run 31 nor run 34 made a tool call mentioning `testing`. The rule appears only in that reference, not in `SKILL.md`. Inference, not isolated by a run: same cause as the block problem, a rule that is only reachable through a link. Runs 32 and 33 did not read it either and left CI alone.

## Limits

N=3, one scenario, one model. Other skills' result blocks were not measured.
