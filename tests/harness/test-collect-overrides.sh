#!/bin/bash
# Collect overrides must reach the build tools, including fixtures outside the matrix.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd -P)"
T="$(mktemp -d)"
OUT="$ROOT/docs/superpowers/benchmarks/zz-test-collect"
trap 'rm -rf "$T" "$OUT"' EXIT
export TMPDIR="$T" BENCH_DIR=zz-test-collect LOG="$T/commands"
mkdir "$T/bin"
export PATH="$T/bin:$PATH"
unset BENCH_WORKSPACE BENCH_SCHEME BENCH_TEST_SCHEMES BENCH_RESOLVE_CMD
cat > "$T/bin/mise" <<'STUB'
#!/bin/bash
echo "$*" >> "$LOG"
STUB
cat > "$T/bin/xcodebuild" <<'STUB'
#!/bin/bash
echo "$*" >> "$LOG"
echo 'Executed 1 test, with 0 failures'
STUB
cat > "$T/bin/xcrun" <<'STUB'
#!/bin/bash
echo "$*" >> "$LOG"
echo '{"devices":{"iOS":[{"isAvailable":true,"name":"iPhone Test","udid":"test-id"}]}}'
STUB
cat > "$T/bin/claude" <<'STUB'
#!/bin/bash
[ "$*" = --version ] || exit 99
echo stub
STUB
cat > "$T/bin/git" <<'STUB'
#!/bin/bash
case "$*" in
  *'rev-parse HEAD') echo synthetic-revision ;;
  'diff --stat HEAD'|'status --porcelain --untracked-files=all') ;;
  *) exit 99 ;;
esac
STUB
chmod +x "$T/bin/"*
collect() {
  local fixture="$1"
  mkdir "$T/$fixture"
  : > "$T/edges-before.txt"
  printf '%s\n' "$T/$fixture" > "$T/state-$fixture-with-skill-run991"
  printf '%s\n' "$ROOT" > "$T/state-$fixture-with-skill-run991.plugin-dir"
  : > "$LOG"
  "$ROOT/scripts/benchmark-isolated-run.sh" collect "$fixture" with-skill 991
}
BENCH_RESOLVE_CMD=install collect migrate-candidate
grep -q 'tuist install' "$LOG" && ! grep -q 'tuist fetch' "$LOG" || { echo 'FAIL - resolve override'; exit 1; }
echo 'ok   - resolve override'
BENCH_WORKSPACE=Sample BENCH_SCHEME=Sample BENCH_TEST_SCHEMES=Sample collect new-project
grep -q -- '-workspace Sample.xcworkspace -scheme Sample' "$LOG"
grep -q '^Build: pass$' "$OUT/raw/new-project-with-skill-run991.md"
grep -q '^Test: pass$' "$OUT/raw/new-project-with-skill-run991.md"
echo 'ok   - workspace and schemes without matrix'
collect modular
grep -q -- '-scheme App' "$LOG"
echo 'ok   - default scheme unchanged'
