#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
metrics="$REPO_ROOT/scripts/skill-metrics.sh"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

fixture="$scratch/fixture with spaces"
example="$fixture/skills/ios-tuist-example"
style="$fixture/skills/ios-tuist-style"
mkdir -p "$example/references" "$style" "$fixture/references"

cat >"$example/SKILL.md" <<'MARKDOWN'
---
name: ios-tuist-example
description: >-
  Use
  when reviewing 한글.
  Not for edits.
extra: "never counted"
---
# Core Rule
## Purpose
## Trigger Conditions
## Non-Trigger Conditions
## Preconditions
## Version Safety
## Workflow
[Guide][guide] [Again](./references/guide.md#details) [Second](references/second.md)
[guide]: references/guide.md#overview
## Decision Rules
## Validation
## Failure Handling
## Output Contract
### Machine-readable result
~~~ios-tuist-result
outcome: succeeded
~~~
MARKDOWN

cat >"$style/SKILL.md" <<'MARKDOWN'
---
name: ios-tuist-style
description: 'Use when testing; not for release.'
---
# Core Rule
## Purpose
`ios-tuist-result` example
````markdown
## Workflow
[Ghost](references/ghost.md)
```ios-tuist-result
outcome: fake
```
````
MARKDOWN

printf '<!-- GENERATED local copy -->\n가 [Child](child.md)\n' >"$example/references/guide.md"
printf 'one two three\n' >"$example/references/second.md"
printf 'transitive reference words\n' >"$example/references/child.md"
printf 'shared upstream copy must never be counted\n' >"$fixture/references/guide.md"
cp -R "$fixture" "$scratch/before"

if [[ ! -x "$metrics" ]]; then
  printf 'FAIL: expected executable scripts/skill-metrics.sh\n' >&2
  exit 1
fi

# 484 Unicode characters and 58 words in the first row, including the local
# generated header. The style fixture has 181 characters, rounded up to 46.
cat >"$scratch/expected" <<'TABLE'
| `ios-tuist-example` | 7 | 41 | 10 | 58 | 121 | 12/12 | yes | yes | yes |
| `ios-tuist-style` | 6 | 16 | 0 | 22 | 46 | 2/12 | yes | no | no |
TABLE

"$metrics" --root "$fixture" >"$scratch/report"
grep '^| `ios-tuist-' "$scratch/report" >"$scratch/actual"
diff -u "$scratch/expected" "$scratch/actual"
diff -r "$scratch/before" "$fixture"

printf '\n[Missing](references/missing.md)\n' >>"$example/SKILL.md"
if "$metrics" --root "$fixture" >"$scratch/failed-out" 2>"$scratch/failed-err"; then
  printf 'FAIL: expected a missing directly linked reference to fail\n' >&2
  exit 1
fi
grep -Fq "$example/references/missing.md" "$scratch/failed-err"

printf 'PASS: skill metrics counts, consistency flags, and read-only reporting\n'
