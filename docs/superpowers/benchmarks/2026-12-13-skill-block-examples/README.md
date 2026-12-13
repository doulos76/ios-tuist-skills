# Result block examples in feature and test-target (2026-12-13)

Claude, **N=3 per scenario** (runs 38-43), after PR #100 added inline `ios-tuist-result` examples to the 8 skills that only linked the contract and moved reference-only rules into `ios-tuist-feature`.

## Setup

- Plugin revision `426f0a0` (branch `fix/v0.9.5-skill-block-examples`), Tuist 4.206.0, Claude Code 2.1.335, model `claude-opus-5-5`.
- Command: `claude -p ... --setting-sources project --plugin-dir <repo> --permission-mode acceptEdits --allowedTools "Read Grep Glob Bash" --max-budget-usd 0.5 --output-format json`.
- Prompts (not in any `EXPECTATIONS.md`; chosen for this run):
  - runs 38-40, `large-graph`, `ios-tuist-feature`: "Add a WishlistFeature module with a simple WishlistView and a unit test for its view model, following the project conventions."
  - runs 41-43, `test-target-candidate`, `ios-tuist-test-target`: "Create a unit test target for FeatureB."
- Cost: $0.404, $0.366, $0.456, $0.268, $0.265, $0.244 (total $2.00), all `success`; none hit the cap.

## Result

| Runs | generate / build / test | block | edges claimed / measured | files claimed / measured |
|---|---|---|---|---|
| 38-40 feature | pass / pass / pass (6 tests) | 3/3 valid | 4 / 4 each | 5 / 5 each |
| 41-43 test-target | pass / pass / pass (2 tests) | 3/3 valid | 1 / 1 each | 2 / 2 each |

Rules observed in the feature runs: the CI file was not edited (0/3) and the gap was reported with a `file:line` in the response and in `unverified` (`ci.yml:31-54`, `33-53`, `33-53`; the five test steps span 31-54, so all three ranges are accurate). Tests used Swift Testing, as the project does; no placeholder tests. The test-target runs reported "CI test scheme list not found", as that fixture has no CI file.

## Limits

- No pre-change baseline for these two skills, so this does not show the change caused the validity or the rule compliance. Before the change, module blocks were 0/3 valid; the other eight skills were never measured.
- N=3, two scenarios, one model. Six other skills (bootstrap, ci, migrate, restyle, scaffold, architecture-review) were not run; their examples are checked only by the parser test.
- The feature prompt creates a test target outside the CI schemes by design; whether the rules hold in other situations is untested.
