# Slimming review: body size versus usage

Generated on 2026-12-16 from the [N=3 runs](../2026-12-14-skill-n3/README.md) with `scripts/bench-size-vs-usage.sh docs/superpowers/benchmarks/2026-12-14-skill-n3`. Report only; no `skills/` file changed.

## Result

| Skill | Body words | Estimated body tokens | Median turns | Median cache-read tokens | Median cost (USD) | Median seconds | Body re-read share |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| ios-tuist-architecture-review | 900 | 1710 | 6 | 117154 | 0.229615 | 36.699 | 8.76% |
| ios-tuist-bootstrap | 1106 | 2102 | 10 | 250762 | 0.328535 | 88.675 | 8.38% |
| ios-tuist-ci | 881 | 1674 | 13 | 339794 | 0.375751 | 234.213 | 6.40% |
| ios-tuist-migrate | 1410 | 2679 | 17 | 471852 | 0.451333 | 120.845 | 9.65% |
| ios-tuist-restyle | 1892 | 3595 | 10 | 261250 | 0.353306 | 106.836 | 13.76% |
| ios-tuist-scaffold | 2090 | 3971 | 7 | 153366 | 0.211429 | 22.781 | 18.12% |

Skills without a row had no N=3 run (dependency, feature, module, test-target).

## Reading it

- **Time and cost follow the work, not the body.** Scaffold has the longest body (2,090 words) and is the fastest and cheapest of the six (22.8 s, $0.21). Migrate and CI take 17 and 13 turns with shorter bodies and cost more. Six points cannot establish a correlation, but nothing here suggests that body length drives latency.
- **The body is not negligible in tokens.** It stays in context, so it is re-read from cache on every turn. Estimated that way it is about 6% (ci) to 18% (scaffold) of cache-read tokens. This corrects the plan's earlier "under 1%" estimate, which divided by the body only once.
- **That share is an upper bound for savings.** The body enters context after the first turn, and cache reads are billed far below fresh input; this report did not compute the price share. Cutting a body by a quarter would remove roughly 2–5% of cache-read tokens (estimate: 25% of the share column).
- **References are rarely loaded.** 12 of 18 runs read no reference file, so shortening references saves nothing for these tasks; only bodies are on the hot path.

## Limits

- N=3, one model, one fixture per skill, one task per skill. A shortened body has not been measured, so a smaller body is not shown to keep the same accuracy.
- Token figures use 1.9 tokens per word (derived from the 2026-12-14 baseline: 7,622 estimated tokens for 4,080 words), not tokenizer counts.
- `restyle` counts 1,892 body words here because #108 added the `partial` rule after the baseline (1,813).

## Decision

Shortening bodies could save a few percent of tokens at best and might cost accuracy, which is unmeasured. Recommended: do not slim for speed. If a shorter scaffold or test-target body is wanted for readability, plan it separately with N=3 before/after runs.
