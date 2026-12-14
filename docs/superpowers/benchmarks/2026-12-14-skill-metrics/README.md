# Skill metrics baseline

Captured on 2026-12-14 from the skill sources at `9cd95a7` using `./scripts/skill-metrics.sh`. Use this baseline to compare the source size and formatting of v0.10 proposals. The command reports findings on stdout and the style flags are informational.

## Measurement

- A word is a run of non-whitespace characters. Description words come from the parsed YAML scalar after YAML folding and chomping. Body words come from the raw Markdown following the closing frontmatter delimiter.
- Linked reference words come from the full local files under each skill's `references/` directory, including generated headers. The script follows direct Markdown links in the body outside fences and counts each normalized file path once per skill. It removes fragments and queries before resolving relative paths. Scripts, templates, unlinked copies, and transitive references are outside the measured bundle.
- Total words add the three measured columns. The total approximates the source available if a skill's description, its body, and every directly linked reference are read in full. Actual file loading depends on the task and client.
- The token estimate sums Unicode code points in the parsed description and raw Markdown inputs, including whitespace and punctuation, then divides by four and rounds up. These source measurements give no direct evidence of tokenizer counts, client loading behavior, latency, or speed gains.
- The formatting columns check for the twelve named Markdown headings outside fences, the exact case-sensitive phrases `Use when` and `Not for` in the description, and a closed, nonempty fenced block labeled `ios-tuist-result`.

## Captured report

Skill metrics (report only). Approx. tokens use Unicode characters divided by 4, rounded up.

| Skill | Description words | Body words | Linked reference words | Total words | Approx. tokens (chars/4) | Required headings | `Use when` | `Not for` | `ios-tuist-result` example |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | --- | --- |
| `ios-tuist-architecture-review` | 46 | 900 | 2427 | 3373 | 6273 | 12/12 | yes | yes | yes |
| `ios-tuist-bootstrap` | 63 | 1106 | 2391 | 3560 | 6775 | 12/12 | yes | yes | yes |
| `ios-tuist-ci` | 54 | 881 | 1914 | 2849 | 5359 | 12/12 | yes | yes | yes |
| `ios-tuist-dependency` | 52 | 1101 | 3226 | 4379 | 8185 | 12/12 | yes | yes | no |
| `ios-tuist-feature` | 49 | 1089 | 3109 | 4247 | 8009 | 12/12 | yes | yes | yes |
| `ios-tuist-migrate` | 79 | 1410 | 1914 | 3403 | 6418 | 12/12 | yes | yes | yes |
| `ios-tuist-module` | 63 | 1634 | 3622 | 5319 | 9715 | 12/12 | yes | yes | yes |
| `ios-tuist-restyle` | 62 | 1813 | 2382 | 4257 | 8112 | 12/12 | yes | yes | yes |
| `ios-tuist-scaffold` | 76 | 2090 | 1914 | 4080 | 7622 | 12/12 | yes | yes | yes |
| `ios-tuist-test-target` | 37 | 1832 | 2310 | 4179 | 7622 | 12/12 | yes | no | yes |

## Findings and v0.10 candidates

- All ten skills have the twelve headings. The test-target description uses lowercase `not for`, which produces the case-sensitive flag even though the description states the scope exclusions. Consider harmonizing capitalization and running the routing evaluation for a description change. [Test-target skill](../../../../skills/ios-tuist-test-target/SKILL.md)
- Dependency has a machine-readable example in a `yaml` fence to keep the skill file itself out of result parsing. Its instructions still require a response fence labeled `ios-tuist-result`. [Dependency skill](../../../../skills/ios-tuist-dependency/SKILL.md)
- All ten skills link the 1,275-word local version-safety reference. Evaluate a short path for common evidence collection while preserving the complete procedure and validation gates. [Version-safety reference](../../../../skills/ios-tuist-feature/references/version-safety.md)
- Scaffold has the longest body at 2,090 words. Module has the largest measured bundle at 5,319 words. Use the two measurements to target different edits, such as tightening the scaffold workflow prose and reviewing which module references are needed for each decision. [Scaffold skill](../../../../skills/ios-tuist-scaffold/SKILL.md) · [Module skill](../../../../skills/ios-tuist-module/SKILL.md)
- Run three repetitions for each of the six skills without execution measurements before drawing performance conclusions. Record what the client reads when that signal is available, along with output quality and latency. [Evaluation scope](../../../skills/README.md)
