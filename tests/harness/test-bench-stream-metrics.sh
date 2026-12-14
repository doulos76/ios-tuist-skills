#!/bin/bash
# Stream metrics use result totals, and include references read through either tool.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd -P)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
FIX="$ROOT/tests/harness/fixtures/stream-skill-run.jsonl"
METRICS="$ROOT/scripts/bench-stream-metrics.sh"
"$METRICS" "$FIX" "$FIX" > "$T/metrics.json"
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "skill" unless m["skill"] == "ios-tuist-skills:ios-tuist-ci"
  abort "references" unless m["references_read"] == %w[ci.md versions.md]
  {"duration_ms"=>2400, "num_turns"=>6, "cost_usd"=>0.5, "input_tokens"=>20,
   "output_tokens"=>40, "cache_read_tokens"=>60, "cache_creation_tokens"=>80,
   "result_subtype"=>"success", "session_id"=>"synthetic-session"}.each do |key, want|
    abort key unless m[key] == want
  end
' "$T/metrics.json"
echo 'ok   - selected skill, references and summed result totals'
printf '%s\n' '{"type":"result","subtype":"error_max_budget_usd","session_id":"capped","usage":{}}' > "$T/none.jsonl"
"$METRICS" "$T/none.jsonl" > "$T/metrics.json"
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "no skill" unless m["skill"] == "none"
  abort "capped result" unless m["result_subtype"] == "error_max_budget_usd"
' "$T/metrics.json"
echo 'ok   - missing skill and capped result preserved'
"$ROOT/scripts/run-skill-bench.sh" --print ci 44 > "$T/commands"
ruby -e '
  text = File.readlines(ARGV[0]).select { |line| line.include?("claude -p") }.join
  ["--model claude-opus-5-5", "--setting-sources project", "--strict-mcp-config",
   "--plugin-dir", "--permission-mode acceptEdits", "--allowedTools Read\\ Grep\\ Glob\\ Bash",
   "--max-budget-usd 2", "--output-format stream-json", "--verbose"].each do |flag|
    abort "flag #{flag}" unless text.scan(flag).size == 2
  end
  abort "resume" unless text.scan("--resume").size == 1
  abort "stdin" unless text.scan("< /dev/null").size == 2
' "$T/commands"
echo 'ok   - CI print includes pinned flags twice and resume once'
# Run the real runner in a scratch repository; external tools never leave these stubs.
mkdir -p "$T/repo/scripts" "$T/bin" "$T/tmp"
cp "$ROOT/scripts/run-skill-bench.sh" "$ROOT/scripts/bench-stream-metrics.sh" "$T/repo/scripts/"
cat > "$T/repo/scripts/benchmark-isolated-run.sh" <<'STUB'
#!/bin/bash
set -eu
if [ "$1" = prep ]; then
  mkdir -p "$TMPDIR/work"
  echo "$TMPDIR/work" > "$TMPDIR/state-$2-with-skill-run$4"
else
  printf '%s|%s|%s|%s\n' "${BENCH_RESOLVE_CMD:-}" "${BENCH_WORKSPACE:-}" "${BENCH_SCHEME:-}" "${BENCH_TEST_SCHEMES:-}" >> "$LOG"
  cp "$BENCH_TRANSCRIPT" "$TMPDIR/collected.md"
  exit 1
fi
STUB
cat > "$T/bin/claude" <<'STUB'
#!/bin/bash
set -eu
printf '%s\n' "$*" >> "$LOG"
if [ "$MODE" = capped ]; then
  echo '{"type":"result","subtype":"error_max_budget_usd","session_id":"capped","result":"Budget exhausted"}'
  exit 1
fi
case "$*" in
  *--resume*) echo '{"type":"result","subtype":"success","session_id":"synthetic-session","duration_ms":800,"num_turns":1,"result":"Applied changes."}' ;;
  *) cat "$FIX" ;;
esac
STUB
cat > "$T/bin/git" <<'STUB'
#!/bin/bash
[ "$*" = "-C $TMPDIR/work status --porcelain --untracked-files=all" ] || exit 99
STUB
cat > "$T/bin/mise" <<'STUB'
#!/bin/bash
[ "$*" = 'exec -- tuist generate --no-open' ] || exit 99
mkdir Renamed.xcworkspace
STUB
cat > "$T/bin/xcodebuild" <<'STUB'
#!/bin/bash
[ "$*" = '-list -json -workspace Renamed.xcworkspace' ] || exit 99
echo '{"workspace":{"schemes":["Renamed","OtherFeature"]}}'
STUB
chmod +x "$T/bin/"* "$T/repo/scripts/"*
export PATH="$T/bin:$PATH" TMPDIR="$T/tmp" LOG="$T/log" FIX MODE=normal
RUNNER="$T/repo/scripts/run-skill-bench.sh"
"$RUNNER" ci 44 > /dev/null
M="$T/repo/docs/superpowers/benchmarks/2026-12-14-skill-n3/raw"
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "turn1 changed files" unless m["files_changed_turn1"] == 0
  abort "summed duration" unless m["duration_ms"] == 2000
  abort "collect failure not recorded" unless m["collect_exit_code"] == 1
  abort "CLI statuses" unless m["claude_exit_codes"] == [0, 0]
  abort "turn outcomes" unless m["turn_outcomes"] == ["asked", "success"]
' "$M/ci-gaps-with-skill-run44.metrics.json"
[ "$(cat "$TMPDIR/collected.md")" = 'Applied changes.' ]
echo 'ok   - CI resumes, saves final turn and records asked and failed collect'
MODE=capped "$RUNNER" ci 45 > /dev/null
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "capped run replaced" unless m["result_subtype"] == "error_max_budget_usd"
  abort "capped run resumed" unless m["claude_exit_codes"] == [1]
' "$M/ci-gaps-with-skill-run45.metrics.json"
"$RUNNER" bootstrap 46 > /dev/null
grep -q '^|Renamed|Renamed|Renamed$' "$LOG"
"$RUNNER" migrate 50 > /dev/null
grep -q '^install|||$' "$LOG"
"$RUNNER" restyle 53 > /dev/null
grep -q '^|||App CleanFeature$' "$LOG"
status=0
"$RUNNER" ci 44 > /dev/null 2>&1 || status=$?
[ "$status" -eq 2 ]
echo 'ok   - caps, bootstrap discovery, scenario overrides and overwrite guard'
