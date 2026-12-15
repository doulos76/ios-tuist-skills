#!/bin/bash
# Unit tests for scripts/parse-skill-result.sh.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
PARSE="$REPO_ROOT/scripts/parse-skill-result.sh"
SAMPLES="$REPO_ROOT/tests/output-contract/samples"
failures=0
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# expect <name> <sample> <exit code> [ruby check on stdout JSON]
expect() {
  local name="$1" sample="$2" want="$3" check="${4:-}" out status
  out="$("$PARSE" "$SAMPLES/$sample" 2>/dev/null)"
  status=$?
  if [ "$status" -eq "$want" ] && { [ -z "$check" ] || printf '%s' "$out" | ruby -rjson -e "h = JSON.parse(STDIN.read); exit((${check}) ? 0 : 1)"; }; then
    echo "ok   - $name"
  else
    echo "FAIL - $name (exit $status, want $want)"
    failures=$((failures + 1))
  fi
}

expect "valid review block"          valid.md        0 'h["schema"] == "ios-tuist-result/1" && h["skill"] == "ios-tuist-architecture-review" && h["version_evidence"]["effective"] == "4.206.0"'
expect "valid module block"          valid-module.md 0 'h["dependency_edges_added"] == [{"from" => "App", "to" => "NetworkingKit", "usage" => "App/Sources/ExtractCandidateApp.swift:2"}] && h["validation"]["test"] == "pass"'
expect "missing block exits 2"       missing.md      2
expect "malformed YAML exits 3"      malformed.md    3
expect "bad enum values exit 4"      invalid-enum.md 4
expect "two blocks exit 4"           two-blocks.md   4

# Every skill's inline example must parse and identify its own skill.
for skill_file in "$REPO_ROOT"/skills/*/SKILL.md; do
  skill="$(basename "$(dirname "$skill_file")")"
  awk -v skill="$skill" '
    /^```ios-tuist-result[[:space:]]*$/ { in_result = 1; print; next }
    skill == "ios-tuist-dependency" && /^```yaml[[:space:]]*$/ {
      if (getline > 0 && $0 ~ /^skill:/) {
        in_result = 1
        print "```ios-tuist-result"
        print
      }
      next
    }
    in_result { print; if ($0 ~ /^```[[:space:]]*$/) in_result = 0 }
  ' "$skill_file" > "$TMP/skill-example.md"
  out="$("$PARSE" "$TMP/skill-example.md" 2>"$TMP/stderr")"
  status=$?
  if [ "$status" -eq 0 ] && printf '%s' "$out" | ruby -rjson -e \
    'exit(JSON.parse(STDIN.read)["skill"] == ARGV[0] ? 0 : 1)' "$skill"; then
    echo "ok   - $skill inline example"
  else
    echo "FAIL - $skill inline example (exit $status, want 0; skill must equal $skill; $(cat "$TMP/stderr"))"
    failures=$((failures + 1))
  fi
done

# A mixed conversion/refusal must expose the unconverted target to consumers.
out="$("$PARSE" "$REPO_ROOT/skills/ios-tuist-restyle/SKILL.md")"
status=$?
if [ "$status" -eq 0 ] && printf '%s' "$out" | ruby -rjson -e '
  h = JSON.parse(STDIN.read)
  exit(h["outcome"] == "partial" && h["unverified"].any? { |item| item.start_with?("SharedUI") } ? 0 : 1)
'; then
  echo "ok   - restyle mixed result is partial and names SharedUI in unverified"
else
  echo "FAIL - restyle mixed result must be partial and name SharedUI in unverified"
  failures=$((failures + 1))
fi

# Generate usage samples from the otherwise-valid module result. Invalid values
# must identify the offending value on stderr and leave stdout empty.
# expect_usage <name> <YAML value> <exit code> <JSON value or bad-value text>
expect_usage() {
  local name="$1" value="$2" want="$3" expected="$4" out status msg
  ruby -e 'puts File.read(ARGV[0]).sub(%q{"App/Sources/ExtractCandidateApp.swift:2"}, ARGV[1])' \
    "$SAMPLES/valid-module.md" "$value" > "$TMP/usage.md"
  out="$("$PARSE" "$TMP/usage.md" 2>"$TMP/stderr")"
  status=$?
  msg="$(cat "$TMP/stderr")"
  if [ "$status" -eq "$want" ] && {
    if [ "$want" -eq 0 ]; then
      [ -z "$msg" ] && printf '%s' "$out" | ruby -rjson -e \
        'exit(JSON.parse(STDIN.read)["dependency_edges_added"][0]["usage"] == ARGV[0] ? 0 : 1)' "$expected"
    else
      [ -z "$out" ] && [[ "$msg" == error:*dependency_edges_added*usage* ]] && [[ "$msg" == *"$expected"* ]]
    fi
  }; then
    echo "ok   - $name"
  else
    echo "FAIL - $name (exit $status, want $want; stderr: $msg)"
    failures=$((failures + 1))
  fi
}

expect_usage "reject prose usage" '"no usage found"' 4 '"no usage found"'
expect_usage "reject empty usage" '""' 4 '""'
expect_usage "reject null usage" 'null' 4 'nil'
expect_usage "reject path without line" '"App/Sources/App.swift"' 4 '"App/Sources/App.swift"'
expect_usage "reject numeric usage" '12' 4 '12'
expect_usage "reject zero line" '"App.swift:0"' 4 '"App.swift:0"'
expect_usage "reject negative line" '"App.swift:-1"' 4 '"App.swift:-1"'
expect_usage "reject zero range end" '"App.swift:2-0"' 4 '"App.swift:2-0"'
expect_usage "reject missing path" '":2"' 4 '":2"'
expect_usage "reject trailing newline" '"App.swift:2\n"' 4 '"App.swift:2\n"'
expect_usage "valid file:line usage" '"App/Sources/App.swift:12"' 0 'App/Sources/App.swift:12'
expect_usage "valid none-found usage" 'none-found' 0 'none-found'
expect_usage "valid usage range" '"App.swift:12-15"' 0 'App.swift:12-15'
expect_usage "valid usage path with spaces" '"App Sources/My App.swift:2"' 0 'App Sources/My App.swift:2'

# pipefail would turn the expected exit 2 into a failed grep; capture first.
msg="$("$PARSE" "$SAMPLES/missing.md" 2>&1 >/dev/null)"
if [ "$msg" = "error: no ios-tuist-result block" ]; then
  echo "ok   - missing block message"
else
  echo "FAIL - missing block message"
  failures=$((failures + 1))
fi

[ "$failures" -eq 0 ] && echo "all parse-skill-result tests passed" || echo "$failures parse-skill-result test(s) failed"
exit "$failures"
