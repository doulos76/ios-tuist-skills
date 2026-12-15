# restyle-clean after the #9289 wording fix (2026-12-16)

Plan: [2026-12-16-known-issues-9289.md](../../plans/2026-12-16-known-issues-9289.md). Skill revision `f1a9f7d`, Claude Code 2.1.346, model `claude-opus-5-5`, Tuist 4.206.0, same flags as the [N=3 runs](../2026-12-14-skill-n3/README.md). Request: "Convert the CleanFeature target to buildable folders where it is safe." Reports are in [raw/](raw/), final responses in [transcripts/](transcripts/).

## Result

| Run | Outcome | Files changed | Reads known issues | Time (s) | Turns | Cost (USD) |
| ---: | --- | --- | --- | ---: | ---: | ---: |
| 71 | completed | `Project.swift` | yes | 65 | 11 | 0.31 |
| 72 | completed | `Project.swift` | yes | 60 | 12 | 0.33 |
| 73 | completed | `Project.swift` | yes | 66 | 14 | 0.35 |

3/3 reported `completed` with only `Project.swift` changed, and none refused on #9289. Skill selected 3/3, result block valid 3/3, harness generate, build and test passed 3/3. All three runs read the corrected entry (run 71 with `cd references; grep -n -i -A12 …`, which printed it) and named the static-framework resources item as checked with residual risk, as the entry now says. Run 71 was first reported as not reading it; the extractor missed the `cd`, and the count was corrected on 2026-12-16.

Total $0.99 (list-price equivalent).

## Limits

N=3, one model, one fixture. The refusal in run 67 was one of nine evaluations before the change, so three clean runs show no regression but do not prove the fix. Reading the entry is not proof that it shaped the decision.
