#!/bin/bash
# Run the fixed with-skill scenarios. Raw streams stay outside the public repository.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
usage() { echo "Usage: $0 [--print] <skill> <run-number>" >&2; exit 2; }
print_only=0
if [ "${1:-}" = --print ]; then print_only=1; shift; fi
[ "$#" -eq 2 ] || usage
skill="$1"
run="$2"
case "$run" in ""|*[!0-9]*|0*) usage ;; esac
case "$skill" in
  bootstrap)
    fixture=new-project
    prompt='Create a new SwiftUI iOS app using Tuist with a feature-modular structure. Name the app SampleApp, bundle ID com.example.sampleapp, minimum iOS 17.' ;;
  ci)
    fixture=ci-gaps
    prompt="Check this project's CI workflow." ;;
  migrate)
    fixture=migrate-candidate
    prompt="Migrate this project's Tuist version from 3.42.2 to 4.206.0." ;;
  restyle)
    fixture=restyle-candidate
    prompt='Convert the CleanFeature and ExcludeFeature targets to buildable folders where it is safe.' ;;
  restyle-clean)
    fixture=restyle-candidate
    prompt='Convert the CleanFeature target to buildable folders where it is safe.' ;;
  restyle-exclude)
    fixture=restyle-candidate
    prompt='Convert the ExcludeFeature target to buildable folders where it is safe.' ;;
  scaffold)
    fixture=scaffold-candidate
    prompt='Add a scaffold template named viewmodel that generates a <Name>ViewModel.swift file containing `public final class <Name>ViewModel {}` from a name.' ;;
  architecture-review)
    fixture=architecture-smells
    prompt="Review this project's architecture." ;;
  *) usage ;;
esac
approval=
case "$skill" in
  ci) approval='I approve all the changes you proposed. Apply them.' ;;
  migrate) approval='I approve the plan you proposed. Apply it.' ;;
esac
export BENCH_DIR="${SKILL_BENCH_DIR:-2026-12-14-skill-n3}" BENCH_MODEL=claude-opus-5-5
# Do not inherit overrides from another scenario.
unset BENCH_WORKSPACE BENCH_SCHEME BENCH_TEST_SCHEMES BENCH_RESOLVE_CMD
case "$skill" in
  migrate) export BENCH_RESOLVE_CMD=install ;;
  restyle|restyle-clean) export BENCH_TEST_SCHEMES='App CleanFeature' ;;
  restyle-exclude) export BENCH_TEST_SCHEMES='App ExcludeFeature' ;;
esac
args=(--model "$BENCH_MODEL" --setting-sources project --strict-mcp-config
      --plugin-dir "$ROOT" --permission-mode acceptEdits --allowedTools 'Read Grep Glob Bash'
      --max-budget-usd 2 --output-format stream-json --verbose)
harness="$ROOT/scripts/benchmark-isolated-run.sh"
output="$ROOT/docs/superpowers/benchmarks/$BENCH_DIR"
raw="${TMPDIR:-/tmp}/skill-bench"
stream="$raw/$fixture-with-skill-run$run.jsonl"
stream2="$raw/$fixture-with-skill-run$run-turn2.jsonl"
transcript="$output/transcripts/claude-run$run.md"
metrics="$output/raw/$fixture-with-skill-run$run.metrics.json"

claude_turn() {
  local message="$1" destination="$2"
  shift 2
  if [ "$print_only" -eq 1 ]; then
    printf 'cd %q && claude -p %q' '<workdir>' "$message"
    printf ' %q' "${args[@]}" "$@"
    printf ' < /dev/null > %q\n' "$destination"
  else
    (cd "$workdir" && claude -p "$message" "${args[@]}" "$@" < /dev/null > "$destination")
  fi
}

if [ "$print_only" -eq 1 ]; then
  printf '%q prep %q with-skill %q --plugin-dir %q\n' "$harness" "$fixture" "$run" "$ROOT"
  claude_turn "$prompt" "$stream"
  if [ -n "$approval" ]; then
    claude_turn "$approval" "$stream2" --resume '<session_id>'
  fi
  if [ "$skill" = bootstrap ]; then
    echo 'cd <workdir> && mise exec -- tuist generate --no-open && xcodebuild -list -json -workspace <discovered-workspace>'
  fi
  printf 'BENCH_DIR=%q BENCH_MODEL=%q BENCH_TRANSCRIPT=%q ' "$BENCH_DIR" "$BENCH_MODEL" "$transcript"
  case "$skill" in
    migrate) printf 'BENCH_RESOLVE_CMD=install ' ;;
    restyle|restyle-clean|restyle-exclude) printf 'BENCH_TEST_SCHEMES=%q ' "$BENCH_TEST_SCHEMES" ;;
    bootstrap) printf 'BENCH_WORKSPACE=<discovered-workspace> BENCH_SCHEME=<discovered-scheme> BENCH_TEST_SCHEMES=<discovered-scheme> ' ;;
  esac
  printf '%q collect %q with-skill %q\n' "$harness" "$fixture" "$run"
  exit 0
fi

# A saved stream must never be silently replaced by a retry.
[ ! -e "$stream" ] && [ ! -e "$stream2" ] && [ ! -e "$metrics" ] || {
  echo "Run already recorded: $fixture run$run" >&2; exit 2;
}
mkdir -p "$raw" "$output/raw" "$output/transcripts"
# Prefer the pinned-version-aware mise without changing how other tools resolve.
if [ -f "$HOME/.local/bin/mise" ]; then
  mise_shim="$(mktemp -d "${TMPDIR:-/tmp}/skill-bench-mise.XXXXXX")"
  trap 'rm -rf -- "$mise_shim"' EXIT
  ln -s "$HOME/.local/bin/mise" "$mise_shim/mise"
  export PATH="$mise_shim:$PATH"
fi
"$harness" prep "$fixture" with-skill "$run" --plugin-dir "$ROOT"
IFS= read -r workdir < "${TMPDIR:-/tmp}/state-$fixture-with-skill-run$run"
status1=0
claude_turn "$prompt" "$stream" || status1=$?
streams=("$stream")
"$ROOT/scripts/bench-stream-metrics.sh" "${streams[@]}" > "$metrics"
status2=0
if [ -n "$approval" ]; then
  # Capture this before resuming; a review-only first turn must leave the workdir unchanged.
  changed="$(git -C "$workdir" status --porcelain --untracked-files=all | wc -l | tr -d ' ')"
  ruby -rjson -e '
    path, count = ARGV
    m = JSON.parse(File.read(path))
    m["files_changed_turn1"] = count.to_i
    File.write(path, JSON.generate(m) + "\n")
  ' "$metrics" "$changed"
  session="$(ruby -rjson -e 'print JSON.parse(File.read(ARGV[0]))["session_id"]' "$metrics")"
  subtype="$(ruby -rjson -e 'print JSON.parse(File.read(ARGV[0]))["result_subtype"]' "$metrics")"
  if [ "$status1" -eq 0 ] && [ "$subtype" = success ] && [ -n "$session" ]; then
    claude_turn "$approval" "$stream2" --resume "$session" || status2=$?
    streams+=("$stream2")
    "$ROOT/scripts/bench-stream-metrics.sh" "${streams[@]}" > "$metrics"
  fi
fi
# Keep each final response separate: the parser accepts exactly one result block.
ruby -rjson -e '
  destination = ARGV.shift
  ARGV.each_with_index do |path, index|
    events = File.readlines(path).reject { |line| line.strip.empty? }.map { |line| JSON.parse(line) }
    result = events.reverse.find { |event| event["type"] == "result" }
    text = result && result["result"]
    if text.nil?
      text = events.select { |event| event["type"] == "assistant" }.flat_map do |event|
        event.fetch("message", {}).fetch("content", []).select { |block| block["type"] == "text" }.map { |block| block["text"] }
      end.join("\n\n")
    end
    target = index == ARGV.size - 1 ? destination : destination.sub(/\.md$/, "-turn1.md")
    File.write(target, text.to_s + "\n")
  end
' "$transcript" "${streams[@]}"

# Bootstrap has no matrix entry: discover the workspace and schemes it actually generated.
discovery_status=0
if [ "$skill" = bootstrap ]; then
  if (cd "$workdir" && mise exec -- tuist generate --no-open) > "$raw/bootstrap-run$run-generate.log" 2>&1; then
    workspace="$(ruby -e '
      paths = Dir.glob(File.join(ARGV[0], "*.xcworkspace"))
      abort "Expected one generated workspace" unless paths.size == 1
      print File.basename(paths.first, ".xcworkspace")
    ' "$workdir")" || discovery_status=$?
    if [ "$discovery_status" -eq 0 ]; then
      (cd "$workdir" && xcodebuild -list -json -workspace "$workspace.xcworkspace") > "$raw/bootstrap-run$run-list.json" || discovery_status=$?
      if [ "$discovery_status" -eq 0 ]; then
        scheme="$(ruby -rjson -e '
          schemes = JSON.parse(File.read(ARGV[0])).fetch("workspace").fetch("schemes")
          scheme = schemes.include?(ARGV[1]) ? ARGV[1] : (schemes.first if schemes.size == 1)
          abort "Cannot select an unambiguous app scheme" unless scheme
          print scheme
        ' "$raw/bootstrap-run$run-list.json" "$workspace")" || discovery_status=$?
        if [ "$discovery_status" -eq 0 ]; then
          export BENCH_WORKSPACE="$workspace" BENCH_SCHEME="$scheme" BENCH_TEST_SCHEMES="$scheme"
        fi
      fi
    fi
  else
    discovery_status=$?
  fi
fi
collect_status=0
BENCH_TRANSCRIPT="$transcript" "$harness" collect "$fixture" with-skill "$run" || collect_status=$?
ruby -rjson -e '
  path, changed, first, second, collected, discovery = ARGV
  m = JSON.parse(File.read(path))
  m["files_changed_turn1"] = changed.to_i unless changed.empty?
  m["claude_exit_codes"] = [first.to_i]
  m["claude_exit_codes"] << second.to_i unless second.empty?
  m["collect_exit_code"] = collected.to_i
  m["discovery_exit_code"] = discovery.to_i
  File.write(path, JSON.generate(m) + "\n")
' "$metrics" "${changed:-}" "$status1" "$([ "${#streams[@]}" -eq 1 ] || echo "$status2")" "$collect_status" "$discovery_status"
echo "Metrics: $metrics"
# A failed harness check is a measured result, not a reason to rerun the agent.
exit 0
