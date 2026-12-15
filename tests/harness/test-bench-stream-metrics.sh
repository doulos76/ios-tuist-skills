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
  {"duration_ms"=>2400, "num_turns"=>6, "cost_usd"=>0.25, "input_tokens"=>20,
   "output_tokens"=>40, "cache_read_tokens"=>60, "cache_creation_tokens"=>80,
   "result_subtype"=>"success", "session_id"=>"synthetic-session"}.each do |key, want|
    abort key unless m[key] == want
  end
' "$T/metrics.json"
echo 'ok   - selected skill, references, cumulative cost and summed usage'
# Each command is scanned independently; these are named/accessed files, not proof of understanding.
ruby -rjson -ropen3 -e '
  metrics, fixture, scratch = ARGV
  check = lambda do |event, want, label|
    path = File.join(scratch, "references.jsonl")
    File.write(path, event + "\n")
    output, status = Open3.capture2(metrics, path)
    abort "#{label}: extractor exit #{status.exitstatus}" unless status.success?
    got = JSON.parse(output)["references_read"]
    abort "#{label}: expected #{want.inspect}, got #{got.inspect}" unless got == want
  end
  wants = [%w[a.md b.md], %w[c.md], [], [], ["(all)"], [], %w[f.md]]
  rows = File.readlines(fixture)
  abort "cd fixture row count" unless rows.size == wants.size
  rows.each_with_index { |event, i| check.call(event, wants[i], "cd row #{i + 1}") }
  [
    ["cd /x/skills/ios-tuist-restyle/references; grep -n -i -A12 \"minimum version\\|static framework resources\" tuist-known-issues.md | head -40", %w[tuist-known-issues.md]],
    ["cd /x/references; grep \x27a;b\x27 k.md", %w[k.md]],
    ["cd /x/references; echo \"a && b\"; cd /y; cat no.md", []],
    ["cd /x/references; grep a\\;b escaped.md", %w[escaped.md]],
    ["cd /x/references; grep \"a\\\";b\" escaped-quote.md", %w[escaped-quote.md]],
    ["cd /x/notreferences; cat nope.md", []],
    ["cd \"/x/with spaces/references\"; cat \"quoted.md\"", %w[quoted.md]],
    ["cd \x27/x/with spaces/references\x27; cat single.md", %w[single.md]],
    ["cd /x/references || cat or.md | cat pipe.md\ncat newline.md", %w[newline.md or.md pipe.md]],
    ["cd /x/references; cd \"/y/with spaces\"; cat nope.md", []],
    ["cd /x/references; cat z.md a.md z.md /y/outside.md sub/nested.md", %w[a.md z.md]]
  ].each do |command, want|
    event = JSON.generate({"type"=>"assistant", "message"=>{"content"=>[
      {"type"=>"tool_use", "name"=>"Bash", "input"=>{"command"=>command}}
    ]}})
    check.call(event, want, command)
  end
  # State must reset between Bash calls, even within a single assistant event.
  blocks = ["cd /x/references; cat first.md", "cat leaked.md"].map do |command|
    {"type"=>"tool_use", "name"=>"Bash", "input"=>{"command"=>command}}
  end
  # Grep, Glob and subagent reads remain outside this metric.
  %w[Grep Glob Agent].each do |name|
    blocks << {"type"=>"tool_use", "name"=>name, "input"=>{
      "path"=>"/x/references/ignored.md", "pattern"=>"references/ignored.md",
      "prompt"=>"Read /x/references/ignored.md"
    }}
  end
  check.call(JSON.generate({"type"=>"assistant", "message"=>{"content"=>blocks}}),
             %w[first.md], "Bash scope and excluded tools")
' "$METRICS" "$ROOT/tests/harness/fixtures/stream-cd-references.jsonl" "$T"
echo 'ok   - references named after cd, directory resets and excluded tools'
printf '%s\n' '{"type":"result","subtype":"error_max_budget_usd","session_id":"capped","usage":{}}' > "$T/none.jsonl"
"$METRICS" "$T/none.jsonl" > "$T/metrics.json"
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "no skill" unless m["skill"] == "none"
  abort "capped result" unless m["result_subtype"] == "error_max_budget_usd"
' "$T/metrics.json"
echo 'ok   - missing skill and capped result preserved'
# Only a trailing result block is ignored when identifying an unanswered question.
ruby -rjson -e '
  texts = [
    "Apply this plan?\n\n```ios-tuist-result\ninvalid: yaml: is irrelevant\n```\n  ",
    "Apply this plan?  ",
    "Applied the plan.\n\n```ios-tuist-result\noutcome: completed\n```\n",
    "```ios-tuist-result\noutcome: partial\n```\nApplied the plan.",
    "```ios-tuist-result\noutcome: partial\n```\nApply this plan?",
    "Apply this plan?\r\n\r\n```ios-tuist-result \r\noutcome: partial\r\n``` \r\n",
    "Applied the plan.\n```ios-tuist-result\nunverified: [\"Should I continue?\"]\n```"
  ]
  texts.each_with_index do |text, i|
    File.write(File.join(ARGV[0], "question#{i}.jsonl"), JSON.generate({
      "type"=>"result", "subtype"=>"success", "result"=>text
    }) + "\n")
  end
' "$T"
for index in 0 1 2 3 4 5 6; do
  "$METRICS" "$T/question$index.jsonl" > "$T/metrics.json"
  ruby -rjson -e '
    want = %w[asked asked success success asked asked success][ARGV[1].to_i]
    abort "question case #{ARGV[1]}" unless JSON.parse(File.read(ARGV[0]))["turn_outcomes"] == [want]
  ' "$T/metrics.json" "$index"
done
echo 'ok   - questions ignore only a trailing result block'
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
"$ROOT/scripts/run-skill-bench.sh" --print migrate 50 > "$T/commands"
ruby -rshellwords -e '
  lines = File.readlines(ARGV[0]).select { |line| line.include?("claude -p") }
  abort "migrate print must show two turns" unless lines.size == 2
  args = lines.map { |line| Shellwords.split(line) }
  args.each do |turn|
    ["--model", "claude-opus-5-5", "--setting-sources", "project", "--strict-mcp-config",
     "--plugin-dir", "--permission-mode", "acceptEdits", "--allowedTools", "Read Grep Glob Bash",
     "--max-budget-usd", "2", "--output-format", "stream-json", "--verbose"].each do |flag|
      abort "migrate flag #{flag}" unless turn.include?(flag)
    end
  end
  abort "migrate approval" unless args[1].include?("I approve the plan you proposed. Apply it.")
  abort "migrate resume" unless args[1].include?("--resume") && !args[0].include?("--resume")
' "$T/commands"
echo 'ok   - migrate print includes exact approval and resume'
# Single-target scenarios must keep the requested target and test schemes aligned.
for scenario in restyle-clean restyle-exclude; do
  SKILL_BENCH_DIR=zz "$ROOT/scripts/run-skill-bench.sh" --print "$scenario" 1 > "$T/commands"
  ruby -rshellwords -e '
    lines = File.readlines(ARGV[0]).map { |line| Shellwords.split(line) }
    target = ARGV[1] == "restyle-clean" ? "CleanFeature" : "ExcludeFeature"
    turns = lines.select { |args| args.include?("claude") }
    abort "single target prompt" unless turns.size == 1 &&
      turns[0][turns[0].index("-p") + 1] == "Convert the #{target} target to buildable folders where it is safe."
    prep = lines.find { |args| args.include?("prep") }
    collect = lines.find { |args| args.include?("collect") }
    [prep, collect].each do |args|
      abort "restyle fixture" unless args && args.include?("restyle-candidate")
    end
    abort "benchmark directory" unless collect.include?("BENCH_DIR=zz") &&
      collect.any? { |arg| arg.end_with?("/zz/transcripts/claude-run1.md") }
    abort "test schemes" unless collect.include?("BENCH_TEST_SCHEMES=App #{target}")
  ' "$T/commands" "$scenario"
done
SKILL_BENCH_DIR= "$ROOT/scripts/run-skill-bench.sh" --print restyle 1 > "$T/commands"
grep -q 'BENCH_DIR=2026-12-14-skill-n3 ' "$T/commands"
echo 'ok   - single-target restyle prompts, schemes and benchmark directory override/default'
# Run the real runner in a scratch repository; external tools never leave these stubs.
mkdir -p "$T/repo/scripts" "$T/bin" "$T/tmp" "$T/home"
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
  if [ "${CHECK_SHIM:-0}" = 1 ]; then mise exec -- tuist version; fi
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
  *--resume*) echo '{"type":"result","subtype":"success","session_id":"synthetic-session","duration_ms":800,"num_turns":1,"total_cost_usd":0.4,"result":"Applied changes."}' ;;
  *) cat "$FIX" ;;
esac
STUB
cat > "$T/bin/git" <<'STUB'
#!/bin/bash
[ "$*" = "-C $TMPDIR/work status --porcelain --untracked-files=all" ] || exit 99
if [ "${CHANGED:-0}" = 2 ]; then
  printf ' M .tool-versions\n?? proposed/notes.md\n'
fi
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
export HOME="$T/home" PATH="$T/bin:$PATH" TMPDIR="$T/tmp" LOG="$T/log" FIX MODE=normal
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
CHANGED=2 "$RUNNER" migrate 50 > /dev/null
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "migrate did not resume" unless m["claude_exit_codes"] == [0, 0]
  abort "migrate turn1 files" unless m["files_changed_turn1"] == 2
  abort "migrate duration" unless m["duration_ms"] == 2000
  abort "migrate cost" unless m["cost_usd"] == 0.4
  abort "migrate outcomes" unless m["turn_outcomes"] == ["asked", "success"]
' "$M/migrate-candidate-with-skill-run50.metrics.json"
grep -Fq -- '-p I approve the plan you proposed. Apply it.' "$LOG"
[ "$(cat "$TMPDIR/collected.md")" = 'Applied changes.' ]
grep -q '^install|||$' "$LOG"
"$RUNNER" restyle 53 > /dev/null
grep -q '^|||App CleanFeature$' "$LOG"
SKILL_BENCH_DIR=zz "$RUNNER" restyle-clean 54 > /dev/null
[ -f "$T/repo/docs/superpowers/benchmarks/zz/raw/restyle-candidate-with-skill-run54.metrics.json" ]
[ "$(tail -1 "$LOG")" = '|||App CleanFeature' ]
SKILL_BENCH_DIR=zz "$RUNNER" restyle-exclude 55 > /dev/null
[ -f "$T/repo/docs/superpowers/benchmarks/zz/raw/restyle-candidate-with-skill-run55.metrics.json" ]
[ "$(tail -1 "$LOG")" = '|||App ExcludeFeature' ]
status=0
"$RUNNER" ci 44 > /dev/null 2>&1 || status=$?
[ "$status" -eq 2 ]
echo 'ok   - caps, bootstrap discovery, scenario overrides and overwrite guard'

# A failed first turn is not resumed for migrate either.
MODE=capped "$RUNNER" migrate 51 > /dev/null
ruby -rjson -e '
  m = JSON.parse(File.read(ARGV[0]))
  abort "capped migrate resumed" unless m["claude_exit_codes"] == [1]
  abort "capped migrate turn1 count" unless m["files_changed_turn1"] == 0
' "$M/migrate-candidate-with-skill-run51.metrics.json"

# HOME contains decoy tools: only mise may enter PATH, through a one-link directory.
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/mise" <<'STUB'
#!/bin/bash
set -eu
shim=${PATH%%:*}
[ "$(ls -A "$shim")" = mise ]
[ -L "$shim/mise" ]
[ "$(readlink "$shim/mise")" = "$HOME/.local/bin/mise" ]
echo 'preferred mise' >> "$LOG"
case "$*" in
  'exec -- tuist generate --no-open') mkdir Renamed.xcworkspace ;;
  'exec -- tuist version') echo '4.206.0' ;;
  *) exit 99 ;;
esac
STUB
for tool in claude xcodebuild; do
  printf '#!/bin/bash\nexit 98\n' > "$HOME/.local/bin/$tool"
done
chmod +x "$HOME/.local/bin/"*
CHECK_SHIM=1 "$RUNNER" bootstrap 60 > /dev/null
[ "$(grep -c '^preferred mise$' "$LOG")" -eq 2 ]
[ -z "$(find "$TMPDIR" -name 'skill-bench-mise.*' -print)" ]
rm "$HOME/.local/bin/mise"
# No HOME mise is normal in CI; existing PATH tools must still work.
"$RUNNER" bootstrap 61 > /dev/null
echo 'ok   - mise-only shim and missing HOME mise fallback'
