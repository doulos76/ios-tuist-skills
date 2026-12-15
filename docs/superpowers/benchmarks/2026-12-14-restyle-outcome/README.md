# restyle `outcome` after the rule change (2026-12-14)

Plan: [2026-12-14-restyle-outcome.md](../../plans/2026-12-14-restyle-outcome.md). Skill revision `8b4043e`, Claude Code 2.1.346, model `claude-opus-5-5`, Tuist 4.206.0, same flags as the [N=3 runs](../2026-12-14-skill-n3/README.md). Reports are in [raw/](raw/), final responses in [transcripts/](transcripts/).

## Result

| Runs | Request | Expected | Got | Files changed |
| --- | --- | --- | --- | --- |
| 62–64 | both targets | `partial`, `ExcludeFeature` in `unverified` | 3/3 | `Project.swift` |
| 65–66 | `CleanFeature` | `completed` | 2/2 | `Project.swift` |
| 67 | `CleanFeature` | `completed` | **`refused`** | none |
| 68–70 | `ExcludeFeature` | `refused`, `files_changed: []` | 3/3 | none |

`outcome` matched the run's own per-target decision in 9/9. The pass rule failed for run 67, because the decision itself differed. All nine result blocks parsed, the skill was selected 9/9, and the harness generate, build and test passed 9/9.

## Run 67

The run refused `CleanFeature` because [known issues](../../../../skills/ios-tuist-restyle/references/tuist-known-issues.md#static-framework-resources-regression-missed-resource-bundle-copy) records tuist/tuist#9289 as `Last verified: 4.206.0 on 2026-10-13 (probe: present)`. The probe's `present` means `dummy.txt` **is** inside `App.app` (`scripts/known-issues-probe.sh`), that is, the regression did not reproduce. The entry reads as the opposite. Runs that built a scratch copy found the file and converted, and some noted that the entry looked stale.

This is a wording defect in the reference, outside this change. Counting earlier runs, `CleanFeature` was converted in 8 of 9 evaluations.

## Time and cost

| Runs | Time (s) | Turns | Cost (USD) |
| --- | --- | --- | --- |
| 62–64 | 128, 111, 155 | 11, 13, 16 | 0.40, 0.41, 0.54 |
| 65–67 | 82, 103, 21 | 11, 14, 6 | 0.35, 0.47, 0.21 |
| 68–70 | 16, 19, 18 | 6, 7, 6 | 0.19, 0.20, 0.20 |

Total $2.97 (list-price equivalent).

## Limits

N=3, one model, one fixture, no run of the previous text on the two single-target requests.
