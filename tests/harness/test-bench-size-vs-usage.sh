#!/bin/bash
# Size reports require three complete runs and consume already-extracted totals.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd -P)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
REPORT="$ROOT/scripts/bench-size-vs-usage.sh"
FIX="$ROOT/tests/harness/fixtures/size-vs-usage"

if [ ! -x "$REPORT" ]; then
  echo 'FAIL - bench-size-vs-usage.sh is missing or not executable'
  exit 1
fi

# Build a tiny skill root from the stub table; body words still come from the
# real skill-metrics.sh, not a replacement executable or its token estimate.
ruby -e '
  File.foreach(ARGV[0]) do |line|
    cells = line.split("|").map(&:strip)
    next unless cells[1]&.start_with?("`ios-tuist-")
    skill = cells[1].delete("`")
    directory = File.join(ARGV[1], "skills", skill)
    require "fileutils"
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "SKILL.md"),
      "---\nname: #{skill}\ndescription: Use when\n---\n" + ("body " * cells[3].to_i) + "\n")
  end
' "$FIX/skill-metrics.md" "$T/root"
mkdir -p "$T/bench/raw"
cp "$FIX/"*.metrics.json "$T/bench/raw/"
"$REPORT" --root "$T/root" "$T/bench" > "$T/incomplete"
ruby -e '
  text = File.read(ARGV[0])
  %w[bootstrap ci].each do |skill|
    row = text.lines.find { |line| line.start_with?("| ios-tuist-#{skill} |") }
    abort "missing/incomplete #{skill} share must show n/a" unless row && row.split("|").map(&:strip)[8] == "n/a"
  end
' "$T/incomplete"
echo 'ok   - missing metrics and a missing third run show n/a'

# Deliberately unordered values: median differs from the mean and last run.
ruby -rjson -rfileutils -e '
  raw = ARGV[0]
  File.write(File.join(raw, "new-project-with-skill-run3.metrics.json"), JSON.generate({
    "num_turns"=>6, "duration_ms"=>3000, "cost_usd"=>0.3,
    "cache_read_tokens"=>3000, "cache_creation_tokens"=>70, "output_tokens"=>40
  }))
  %w[ci-gaps migrate-candidate restyle-candidate scaffold-candidate architecture-smells].each do |fixture|
    3.times do |index|
      FileUtils.cp(File.join(raw, "new-project-with-skill-run#{index + 1}.metrics.json"),
                   File.join(raw, "#{fixture}-with-skill-run#{index + 1}.metrics.json"))
    end
  end
' "$T/bench/raw"
"$REPORT" --root "$T/root" "$T/bench" > "$T/complete"
ruby -e '
  text = File.read(ARGV[0])
  abort "ratio must be stated" unless text.include?("1.9 tokens per word")
  ["N=3", "one model", "one fixture per skill", "six points cannot establish a correlation"].each do |limit|
    abort "missing limit: #{limit}" unless text.include?(limit)
  end
  rows = text.lines.select { |line| line.start_with?("| ios-tuist-") }
  abort "expected six skill rows" unless rows.size == 6
  rows.each do |line|
    cells = line.split("|").map(&:strip)
    want = %w[100 190 6 3000 0.300000 3.000 38.00%]
    abort "wrong median, body estimate or share: #{line}" unless cells[2..8] == want
  end
  abort "missing body re-read share column" unless text.include?("| Body re-read share |")
  abort "missing body re-read assumption" unless text.include?("body is assumed to be re-read on every turn")
  abort "missing first-turn caveat" unless text.include?("overstates slightly because the body enters context after the first turn")
' "$T/complete"
echo 'ok   - six filename mappings, N=3 medians, final totals and body estimates'

# Missing fields, malformed JSON, extra runs and zero cache totals are visible,
# report-only cases; none may be silently converted to zero or divide by zero.
cp "$T/bench/raw/new-project-with-skill-run1.metrics.json" "$T/bench/raw/new-project-with-skill-run4.metrics.json"
printf '{}\n' > "$T/bench/raw/ci-gaps-with-skill-run1.metrics.json"
printf 'invalid\n' > "$T/bench/raw/migrate-candidate-with-skill-run1.metrics.json"
ruby -rjson -e '
  Dir.glob(File.join(ARGV[0], "restyle-candidate-*.json")).each do |path|
    data = JSON.parse(File.read(path)); data["cache_read_tokens"] = 0
    File.write(path, JSON.generate(data))
  end
' "$T/bench/raw"
"$REPORT" --root "$T/root" "$T/bench/raw" > "$T/unavailable"
ruby -e '
  text = File.read(ARGV[0])
  %w[bootstrap ci migrate].each do |skill|
    row = text.lines.find { |line| line.start_with?("| ios-tuist-#{skill} |") }
    abort "invalid #{skill} share must show n/a" unless row && row.split("|").map(&:strip)[8] == "n/a"
  end
  row = text.lines.find { |line| line.start_with?("| ios-tuist-restyle |") }
  abort "zero cache share must be n/a" unless row.split("|").map(&:strip)[8] == "n/a"
' "$T/unavailable"
echo 'ok   - invalid/incomplete data stays report-only; zero denominator is n/a'

status=0
"$REPORT" "$T/missing" > "$T/out" 2> "$T/error" || status=$?
[ "$status" -eq 1 ] && [ -s "$T/error" ]
echo 'ok   - missing directory exits 1 with a diagnostic'
