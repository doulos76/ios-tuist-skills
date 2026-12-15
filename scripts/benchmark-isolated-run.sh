#!/bin/bash
# Prep an isolated fixture copy, then collect metrics after a manual session.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)" || exit 1

usage() {
  echo "Usage: $0 prep <fixture> <baseline|with-skill> <run-N> [--plugin-dir DIR] [--agent claude|codex]" >&2
  echo "       $0 collect <fixture> <baseline|with-skill> <run-N>" >&2
  echo "Run number: N or run-N (positive integer). collect requires BENCH_DIR=<date>-<name>." >&2
  echo "Collect overrides: BENCH_WORKSPACE, BENCH_SCHEME (default App), BENCH_TEST_SCHEMES, BENCH_RESOLVE_CMD." >&2
  echo "Optional for collect: BENCH_TRANSCRIPT=<saved final response> parses its ios-tuist-result block." >&2
  echo "--agent codex with-skill copies the plugin's skills into <workdir>/.agents/skills (Codex project skills)." >&2
  exit 2
}

[ "$#" -ge 4 ] || usage
command="$1"
fixture="$2"
condition="$3"
run="${4#run-}"
shift 4
case "$command" in prep|collect) ;; *) usage ;; esac
case "$fixture" in ""|*[!a-zA-Z0-9_-]*) usage ;; esac
case "$condition" in baseline|with-skill) ;; *) usage ;; esac
case "$run" in ""|*[!0-9]*|0*) usage ;; esac
PLUGIN_DIR="${PLUGIN_DIR:-}"
AGENT=claude
if [ "$command" = prep ]; then
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --plugin-dir) [ "$#" -ge 2 ] || usage; PLUGIN_DIR="$2"; shift 2 ;;
      --agent) [ "$#" -ge 2 ] || usage; AGENT="$2"; shift 2 ;;
      *) usage ;;
    esac
  done
fi
[ "$#" -eq 0 ] || usage
case "$AGENT" in claude|codex) ;; *) usage ;; esac
SRC="$REPO_ROOT/tests/fixtures/$fixture"
[ -d "$SRC" ] || { echo "No such fixture: tests/fixtures/$fixture" >&2; exit 2; }
if [ "$command" = collect ]; then
  [ -n "${BENCH_DIR:-}" ] || usage
  case "$BENCH_DIR" in .|..|*[!a-zA-Z0-9._-]*) usage ;; esac
fi
if [ "$command" = prep ] && [ "$condition" = with-skill ]; then
  [ -n "$PLUGIN_DIR" ] || usage
  PLUGIN_DIR="$(cd "$PLUGIN_DIR" && pwd -P)" || exit 2
fi
TMP_ROOT="$(cd "${TMPDIR:-/tmp}" && pwd -P)" || exit 1
STATE="$TMP_ROOT/state-$fixture-$condition-run$run"

isolation_guard() {
  local path
  WORKDIR="$(cd "$WORKDIR" && pwd -P)" || return 1
  case "$WORKDIR" in
    "$REPO_ROOT"|"$REPO_ROOT"/*)
      echo "ISOLATION VIOLATION: $WORKDIR" >&2
      return 1 ;;
  esac
  path="$WORKDIR"
  while :; do
    if { [ -d "$path/skills" ] && [ -d "$path/references" ]; } || [ -e "$path/CLAUDE.md" ]; then
      echo "ISOLATION VIOLATION: $path" >&2
      return 1
    fi
    [ "$path" = / ] && break
    path="$(dirname "$path")"
  done
}

# Relative, sorted paths keep snapshots comparable; Ruby avoids GNU grep flags.
snapshot_edges() {
  ruby -e '
    Dir.chdir(ARGV[0]) do
      Dir.glob("**/{Project,Tuist,Package}.swift", File::FNM_DOTMATCH).sort.each do |path|
        next if path.split("/").include?(".git") || path.start_with?(".agents/") || !File.file?(path)
        File.foreach(path).with_index(1) do |line, number|
          puts "#{path}:#{number}:#{line.chomp}" if line.match?(/dependencies|\.target\(|\.project\(|\.external\(/)
        end
      end
    end
  ' "$WORKDIR"
}

if [ "$command" = prep ]; then
  [ ! -e "$STATE" ] || { echo "State already exists: $STATE; use a fresh run number." >&2; exit 2; }
  WORKDIR_PARENT="$(mktemp -d "$TMP_ROOT/tuist-bench.XXXXXX")" || exit 1
  WORKDIR="$WORKDIR_PARENT/$fixture"
  cp -R "$SRC" "$WORKDIR" || exit 1
  # EXPECTATIONS.md is the grader's answer key; an agent that reads it is no longer measured.
  rm -f -- "$WORKDIR/EXPECTATIONS.md"
  if ! isolation_guard; then
    rm -rf -- "$WORKDIR_PARENT"
    exit 1
  fi
  if [ "$AGENT" = codex ] && [ "$condition" = with-skill ]; then
    # Codex reads project skills from .agents/skills; each skill folder is self-contained (v0.9 WS-B).
    mkdir -p "$WORKDIR/.agents/skills" && cp -R "$PLUGIN_DIR/skills/." "$WORKDIR/.agents/skills/" || exit 1
  fi
  git -C "$WORKDIR" init -q &&
    git -C "$WORKDIR" add -A &&
    git -C "$WORKDIR" -c user.name=bench -c user.email=bench@example.invalid commit -qm baseline || exit 1
  snapshot_edges > "$WORKDIR/../edges-before.txt" || exit 1
  printf '%s\n' "$WORKDIR" > "$STATE" || exit 1
  printf '%s\n' "${PLUGIN_DIR:-$REPO_ROOT}" > "$STATE.plugin-dir" || exit 1
  printf '%s\n' "$AGENT" > "$STATE.agent" || exit 1
  echo "Workdir: $WORKDIR"
  echo "Agent: $AGENT"
  if [ "$AGENT" = codex ]; then
    # Both conditions disable plugins, so the only difference is the project skills above.
    printf 'cd %q && codex --disable plugins' "$WORKDIR"
  else
    # The user-scope installed plugin would otherwise leak into the baseline.
    printf 'cd %q && claude --setting-sources project' "$WORKDIR"
    if [ "$condition" = with-skill ]; then
      printf ' --plugin-dir %q' "$PLUGIN_DIR"
    fi
  fi
  printf '\nCollect (from another terminal, with BENCH_DIR set):\n'
  printf '%q collect %q %q %q\n' "$REPO_ROOT/scripts/benchmark-isolated-run.sh" "$fixture" "$condition" "$run"
  exit 0
fi

[ -f "$STATE" ] && [ -f "$STATE.plugin-dir" ] || { echo "No saved prep state: $STATE" >&2; exit 2; }
IFS= read -r WORKDIR < "$STATE" || exit 1
IFS= read -r PLUGIN_DIR < "$STATE.plugin-dir" || exit 1
# States written before --agent existed have no .agent file; they were Claude runs.
AGENT=claude
[ ! -f "$STATE.agent" ] || IFS= read -r AGENT < "$STATE.agent" || exit 1
isolation_guard || exit 1
MATRIX_FILE="$REPO_ROOT/tests/fixtures/ci-matrix.json"
MATRIX_TSV="$(ruby -rjson -e '
  JSON.parse(File.read(ARGV[0])).each do |entry|
    next unless entry.fetch("fixture") == ARGV[1]
    puts [
      entry.fetch("fixture"),
      entry.fetch("tuist").to_s,
      entry.fetch("workspace"),
      entry.fetch("resolve_cmd"),
      entry.fetch("test_schemes"),
    ].join("\t")
  end
' "$MATRIX_FILE" "$fixture")" || exit 1
workspace=
resolve_cmd=
test_schemes=
if [ -n "$MATRIX_TSV" ]; then
  IFS=$'\t' read -r fixture tuist_version workspace resolve_cmd test_schemes <<< "$MATRIX_TSV"
fi
workspace="${BENCH_WORKSPACE-$workspace}"
resolve_cmd="${BENCH_RESOLVE_CMD-$resolve_cmd}"
test_schemes="${BENCH_TEST_SCHEMES-$test_schemes}"
build_scheme="${BENCH_SCHEME:-App}"
OUTPUT_DIR="$REPO_ROOT/docs/superpowers/benchmarks/$BENCH_DIR/raw"
mkdir -p "$OUTPUT_DIR" || exit 1
REPORT="$OUTPUT_DIR/$fixture-$condition-run$run.md"
cd "$WORKDIR" || exit 1
resolve=skipped
generate=skipped
build=skipped
test=skipped
tests_executed=unknown
changed_raw=unknown
changed_filtered=unknown
{
  echo "# $fixture — $condition — run$run"
  echo
  echo "Date: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  echo "Condition: $condition"
  echo "Agent: $AGENT"
  if [ "$AGENT" = codex ]; then
    echo "Codex: $(codex --version 2>&1)"
  else
    echo "Claude: $(claude --version 2>&1)"
  fi
  echo "Model: ${BENCH_MODEL:-unrecorded}"
  echo "Tuist: $(mise exec -- tuist version 2>&1)"
  echo "Workdir: $WORKDIR"
  if [ "$condition" = baseline ]; then
    echo 'Plugin repo: none (baseline)'
    echo 'Plugin revision: n/a'
  else
    echo "Plugin repo: $PLUGIN_DIR"
    echo "Plugin revision: $(git -C "$PLUGIN_DIR" rev-parse HEAD 2>&1)"
  fi
  echo
  echo '```text'
  echo '--- git diff --stat HEAD ---'
  git diff --stat HEAD
  # -uall lists files inside untracked dirs; generated Tuist/Xcode output is counted separately.
  git status --porcelain --untracked-files=all > "$WORKDIR/../status-after.txt"
  read -r changed_raw changed_filtered < <("$REPO_ROOT/scripts/bench-summarize.sh" changed "$WORKDIR/../status-after.txt")
  echo '--- changed files (untracked files listed individually) ---'
  cat "$WORKDIR/../status-after.txt"
  echo "Excluded as generated: $("$REPO_ROOT/scripts/bench-summarize.sh" patterns | tr '\n' ' ')"
  snapshot_edges > "$WORKDIR/../edges-after.txt" || exit 1
  echo '--- dependency edges (before / after) ---'
  diff "$WORKDIR/../edges-before.txt" "$WORKDIR/../edges-after.txt"
  edge_status="$?"
  [ "$edge_status" -le 1 ] || exit 1
  if [ -n "$resolve_cmd" ]; then
    echo "--- mise exec -- tuist $resolve_cmd ---"
    resolve=fail
    if mise exec -- tuist "$resolve_cmd"; then
      resolve=pass
    fi
  else
    echo 'Resolve skipped: fixture has no CI matrix entry.'
  fi
  if [ "$resolve" = fail ]; then
    echo 'Generate/build/test skipped: dependency resolution failed.'
  elif {
    echo '--- mise exec -- tuist generate --no-open ---'
    generate=fail
    mise exec -- tuist generate --no-open
  }; then
    generate=pass
    if [ -n "$workspace" ]; then
      echo "--- xcodebuild build (scheme $build_scheme) ---"
      xcodebuild -workspace "$workspace.xcworkspace" -scheme "$build_scheme" \
        -destination 'generic/platform=iOS Simulator' build \
        | tail -20
      if [ "${PIPESTATUS[0]}" -eq 0 ]; then
        build=pass
        if [ -n "$test_schemes" ]; then
          SIMULATOR_ID="$(xcrun simctl list devices available --json | ruby -rjson -e '
            devices = JSON.parse(STDIN.read).fetch("devices").values.flatten
            iphone = devices.find { |device| device["isAvailable"] && device["name"].start_with?("iPhone") }
            abort "No available iPhone simulator found" unless iphone
            print iphone.fetch("udid")
          ')"
          if [ -n "$SIMULATOR_ID" ]; then
            test=pass
            tests_executed=0
            for scheme in $test_schemes; do
              echo "--- xcodebuild test (scheme $scheme) ---"
              # The full log is needed to count executed tests; the report keeps only its tail.
              test_log="$WORKDIR/../xcodebuild-test-$scheme.log"
              xcodebuild test \
                -workspace "$workspace.xcworkspace" \
                -scheme "$scheme" \
                -destination "id=$SIMULATOR_ID" \
                > "$test_log" 2>&1
              test_status=$?
              tail -20 "$test_log"
              echo "Full log: $test_log"
              scheme_count="$("$REPO_ROOT/scripts/bench-summarize.sh" tests "$test_log")"
              echo "Tests executed (scheme $scheme): $scheme_count"
              if [ "$test_status" -ne 0 ]; then
                test=fail
              elif [ "$scheme_count" = 0 ] && [ "$test" = pass ]; then
                # Exit 0 with nothing executed is not evidence that tests passed.
                test=pass-empty
              fi
              if [ "$scheme_count" = unknown ] || [ "$tests_executed" = unknown ]; then
                tests_executed=unknown
              else
                tests_executed=$((tests_executed + scheme_count))
              fi
            done
          else
            echo 'Tests skipped: no available iPhone simulator.'
          fi
        fi
      else
        build=fail
      fi
    else
      echo 'Build/test skipped: fixture has no CI matrix entry; no workspace/schemes invented.'
    fi
  fi
  echo '```'
  echo
  echo "Resolve: $resolve"
  echo "Generate: $generate"
  echo "Build: $build"
  echo "Test: $test"
  echo "Tests executed: $tests_executed"
  echo "Changed files (raw): $changed_raw"
  echo "Changed files (excluding generated): $changed_filtered"
} > "$REPORT" 2>&1
# WS-E: the skill's own ios-tuist-result claims next to what this harness measured.
if [ -n "${BENCH_TRANSCRIPT:-}" ]; then
  RESULT_JSON="$OUTPUT_DIR/$fixture-$condition-run$run.result.json"
  {
    echo
    echo "## Skill result (ios-tuist-result)"
    echo
    echo "Transcript: $BENCH_TRANSCRIPT"
    if "$REPO_ROOT/scripts/parse-skill-result.sh" "$BENCH_TRANSCRIPT" > "$RESULT_JSON" 2> "$RESULT_JSON.err"; then
      echo "Block: valid"
      "$REPO_ROOT/scripts/skill/check-consumer-edges.sh" --json --before HEAD "$WORKDIR" > "$RESULT_JSON.edges" 2> /dev/null ||
        : > "$RESULT_JSON.edges"
      "$REPO_ROOT/scripts/compare-skill-result.sh" "$RESULT_JSON" "$REPORT" "$RESULT_JSON.edges"
    else
      case "$?" in
        2) echo "Block: missing" ;;
        3) echo "Block: malformed (YAML)" ;;
        4) echo "Block: invalid (schema)" ;;
        *) echo "Block: not parsed" ;;
      esac
      sed 's/^/  /' "$RESULT_JSON.err"
      rm -f "$RESULT_JSON"
    fi
    rm -f "$RESULT_JSON.err" "$RESULT_JSON.edges"
  } >> "$REPORT"
else
  printf '\nSkill result: not collected (set BENCH_TRANSCRIPT to parse the ios-tuist-result block)\n' >> "$REPORT"
fi
echo "Report: $REPORT"
if [ "$resolve" = fail ] || [ "$generate" = fail ] || [ "$build" = fail ] || [ "$test" = fail ]; then
  exit 1
fi
