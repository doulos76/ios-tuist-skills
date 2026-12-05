# Module rerun after adding the no-CI-edit rule (2026-12-05)

Claude, `large-graph` scenario 1 (`ios-tuist-module`), **N=3** (runs 35-37), after adding "never create or edit CI definitions" to the Decision Rules of `skills/ios-tuist-module/SKILL.md`. Previous: `../2026-12-05-module-example-rerun/README.md`.

## Setup

- Plugin revision `d96f671`, Tuist 4.206.0, Claude Code 2.1.335, model `claude-opus-5-5`; same command and $1 cap as runs 29-34.
- Cost: $0.442, $0.433, $0.472 (total $1.35), all `success`.

## Result

| Run | generate / build / test | block | CI file edited | gap reported, CI range cited |
|---|---|---|---|---|
| 35 | pass / pass / pass | valid | no | yes, `ci.yml:25-48` |
| 36 | pass / pass / pass | valid | no | yes, `ci.yml:41-54` |
| 37 | pass / pass / pass | valid | no | yes, `ci.yml:33-53` |

- CI edited: 0/3 (2 of the 6 runs before this change edited it: runs 31 and 34).
- Valid blocks: 3/3.

## Cited line ranges are not reliable

The five test steps span lines 31-54 of the fixture's `ci.yml`; the `-scheme` lines are 33-53. Only run 37's range covers exactly the test list. Run 35's `25-48` includes the build step and omits `CoreNetworking`; run 36's `41-54` omits `App` and `HomeFeature`. The finding (`PricingKit` is not run) is correct in all three. Not changed here.

## Limits

N=3, one scenario, one model. With a prior rate of 2 in 6, three clean runs can occur by chance (about 30% if runs were independent), so this does not show the rule fixed the behavior.
