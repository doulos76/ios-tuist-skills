#!/bin/bash
# Timeline intervals use message timestamps and pair tool results by ID.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
FIX="$ROOT/tests/harness/fixtures/stream-timeline.jsonl"
TIMELINE="$ROOT/scripts/bench-turn-timeline.sh"
"$TIMELINE" "$FIX" > "$T/timeline.tsv"
ruby -e '
  lines = File.readlines(ARGV[0]).map { |line| line.chomp.split("\t", -1) }
  abort "header" unless lines.shift == %w[file seq kind name detail start seconds]
  abort "TSV columns" unless lines.all? { |row| row.size == 7 }
  abort "file" unless lines.all? { |row| row[0] == File.basename(ARGV[1]) }
  rows = lines.map { |row| row.drop(1) }
  bash = rows.find { |row| row[1] == "tool" && row[2] == "Bash" }
  abort "Bash duration" unless bash && bash[5] == "2.500"
  after_bash = rows[rows.index(bash) + 1]
  abort "model thinking gap" unless after_bash[1..2] == %w[model think] && after_bash[5] == "1.000"
  unmatched = rows.find { |row| row[1] == "tool" && row[3] == "unfinished" }
  abort "unmatched tool duration" unless unmatched && unmatched[5] == ""
  expected = [
    ["1", "model", "tool_use", "", "2026-12-14T10:40:20.000Z", "0.000"],
    ["2", "tool", "Skill", "example:inspect", "2026-12-14T10:40:20.000Z", "0.500"],
    ["3", "model", "tool_use", "", "2026-12-14T10:40:20.500Z", "0.500"],
    ["4", "tool", "Bash", "printf fixture", "2026-12-14T10:40:21.000Z", "2.500"],
    ["5", "model", "think", "", "2026-12-14T10:40:23.500Z", "1.000"],
    ["6", "tool", "Read", "/example/fixture.txt", "2026-12-14T10:40:24.500Z", "0.500"],
    ["7", "model", "tool_use", "", "2026-12-14T10:40:25.000Z", "0.250"],
    ["8", "tool", "Grep", "unfinished", "2026-12-14T10:40:25.250Z", ""]
  ]
  abort "intervals: #{rows.inspect}" unless rows == expected
' "$T/timeline.tsv" "$FIX"
echo 'ok   - header, tool durations, thinking gap and unmatched tool'
# Reused IDs across files must not leak pending tools or sequence numbers.
cp "$FIX" "$T/turn2.jsonl"
"$TIMELINE" "$FIX" "$T/turn2.jsonl" "$FIX" > "$T/multiple.tsv"
ruby -e '
  one = File.readlines(ARGV[0]).drop(1)
  many = File.readlines(ARGV[1])
  abort "single header" unless many.shift == "file\tseq\tkind\tname\tdetail\tstart\tseconds\n"
  second = one.map { |line| line.sub(File.basename(ARGV[2]), File.basename(ARGV[3])) }
  abort "independent files" unless many == one + second + one
' "$T/timeline.tsv" "$T/multiple.tsv" "$FIX" "$T/turn2.jsonl"
echo 'ok   - multiple files have independent intervals and sequence numbers'
# A plain-string message.content (a user prompt) and non-object blocks must not crash the parser.
printf "%s\n" '{"type":"user","timestamp":"2026-12-14T10:00:00.000Z","message":{"content":"plain prompt"}}' '{"type":"user","timestamp":"2026-12-14T10:00:00.500Z","message":{"content":["bare string block"]}}' '{"type":"assistant","timestamp":"2026-12-14T10:00:01.000Z","message":{"content":[{"type":"text","text":"hi"}]}}' > "$T/string-content.jsonl"
"$TIMELINE" "$T/string-content.jsonl" > "$T/string-content.tsv"
[ "$(sed -n 2p "$T/string-content.tsv" | cut -f3-4,7)" = "$(printf "model\ttext\t1.000")" ]
echo 'ok   - string and non-object content blocks are skipped without crashing'
status=0
"$TIMELINE" "$T/missing.jsonl" > "$T/missing.out" 2> "$T/missing.err" || status=$?
[ "$status" -eq 1 ]
grep -Fq "$T/missing.jsonl" "$T/missing.err"
echo 'ok   - missing file exits 1 with a message'
status=0
"$TIMELINE" > "$T/usage.out" 2> "$T/usage.err" || status=$?
[ "$status" -eq 2 ]
grep -q '^Usage: ' "$T/usage.err"
echo 'ok   - no arguments exits 2 with usage'
