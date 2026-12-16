#!/bin/bash
# Report body-size estimates against already-extracted benchmark run totals.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

exec ruby -rjson -ropen3 -roptparse - "$ROOT" "$@" <<'RUBY'
repo = ARGV.shift
skill_root = repo
options = OptionParser.new do |parser|
  parser.banner = "Usage: scripts/bench-size-vs-usage.sh [--root DIR] <benchmark-dir>"
  parser.on("--root DIR", "Read skill inputs from DIR via skill-metrics.sh") { |path| skill_root = path }
end
begin
  options.parse!
  raise OptionParser::InvalidArgument, "expected one benchmark directory" unless ARGV.size == 1
rescue OptionParser::ParseError => error
  abort "#{error.message}\n#{options}"
end
benchmark = File.expand_path(ARGV.first)
abort "benchmark directory does not exist: #{benchmark}" unless File.directory?(benchmark)
raw = File.directory?(File.join(benchmark, "raw")) ? File.join(benchmark, "raw") : benchmark

table, status = Open3.capture2(File.join(repo, "scripts/skill-metrics.sh"), "--root", skill_root)
abort "skill-metrics.sh failed" unless status.success?
lines = table.lines.map { |line| line.split("|").map(&:strip) }
header = lines.find { |cells| cells[1] == "Skill" }
body_index = header&.index("Body words")
abort "skill-metrics.sh table has no Body words column" unless body_index
skills = lines.select { |cells| cells[1]&.match?(/\A`ios-tuist-[^`]+`\z/) }.map do |cells|
  abort "invalid body words in skill-metrics.sh table" unless cells[body_index]&.match?(/\A\d+\z/)
  [cells[1].delete("`"), cells[body_index].to_i]
end
abort "skill-metrics.sh table has no skill rows" if skills.empty?

fixtures = {
  "bootstrap" => "new-project", "ci" => "ci-gaps", "migrate" => "migrate-candidate",
  "restyle" => "restyle-candidate", "scaffold" => "scaffold-candidate",
  "architecture-review" => "architecture-smells"
}.freeze
fields = %w[num_turns duration_ms cost_usd cache_read_tokens cache_creation_tokens output_tokens].freeze
ratio = 1.9

def median(values)
  values.sort[1] # Only complete N=3 sets reach this function.
end

puts "Size versus usage (report only; no performance gate)."
puts "Estimated body tokens = body words × 1.9 tokens per word, rounded up; estimates, not tokenizer counts. The body is assumed to be re-read on every turn, which overstates slightly because the body enters context after the first turn."
puts "Limits: N=3 only, one model, one fixture per skill; six points cannot establish a correlation."
puts "Uses extracted run totals as stored, including final cumulative cost; no turn aggregation."
puts "n/a: missing metrics, incomplete/invalid runs, a run count other than N=3, or a zero cache-read denominator."
puts
puts "| Skill | Body words | Estimated body tokens | Median turns | Median cache-read tokens | Median cost (USD) | Median seconds | Body re-read share |"
puts "| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |"
skills.each do |skill, words|
  fixture = fixtures[skill.sub(/\Aios-tuist-/, "")]
  paths = fixture ? Dir.glob(File.join(raw, "#{fixture}-with-skill-run*.metrics.json")) : []
  runs = paths.map do |path|
    begin
      data = JSON.parse(File.read(path))
      next unless data.is_a?(Hash) && fields.all? { |field|
        value = data[field]
        value.is_a?(Numeric) && value.finite? && value >= 0
      }
      data
    rescue JSON::ParserError, SystemCallError
      nil
    end
  end
  tokens = (words * ratio).ceil
  values = Array.new(5, "n/a")
  if runs.size == 3 && runs.none?(&:nil?)
    turns, cache, cost, seconds = %w[num_turns cache_read_tokens cost_usd duration_ms].map do |field|
      median(runs.map { |run| run.fetch(field) })
    end
    values = [turns, cache, format("%.6f", cost), format("%.3f", seconds / 1000.0),
              cache.positive? ? format("%.2f%%", tokens * turns * 100.0 / cache) : "n/a"]
  end
  puts "| #{[skill, words, tokens, *values].join(' | ')} |"
end
RUBY
