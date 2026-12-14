#!/bin/bash
# Emits the fenced Mermaid block used in README.md or checks a saved block.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

exec ruby -roptparse -rset -ryaml -r "$REPO_ROOT/scripts/lib/skill-markdown" - "$REPO_ROOT" "$@" <<'RUBY'
root = ARGV.shift
check_file = nil
options = OptionParser.new do |parser|
  parser.banner = "Usage: scripts/gen-skill-graph.sh [--root DIR] [--check FILE]"
  parser.on("--root DIR", "Read skill inputs from DIR") { |path| root = path }
  parser.on("--check FILE", "Verify the generated block in FILE") { |path| check_file = path }
end
begin
  options.parse!
  raise OptionParser::InvalidArgument, ARGV.join(" ") unless ARGV.empty?
rescue OptionParser::ParseError => error
  abort "#{error.message}\n#{options}"
end

RESOURCE_TYPES = {
  "ref" => %r{\Areferences/[\w.()-]+\.md\z},
  "script" => %r{\Ascripts/skill/[\w.-]+\z},
  "template" => %r{\Atemplates/[\w.-]+/\z}
}.freeze

def resource_type(path)
  RESOURCE_TYPES.keys.find { |kind| RESOURCE_TYPES.fetch(kind).match?(path) }
end

skills = Dir.glob("skills/*/SKILL.md", base: root).sort.to_h do |path|
  [File.basename(File.dirname(path)), File.join(root, path)]
end
abort "no skills under #{File.join(root, 'skills')}" if skills.empty?

resource_edges = Hash.new { |edges, pair| edges[pair] = Set.new }
manifest = File.join(root, "scripts", "skill-resources.manifest")
File.foreach(manifest, encoding: "UTF-8").with_index(1) do |raw, line_number|
  line = raw.sub(/#.*/, "").strip
  next if line.empty?

  skill, source, extra = line.split
  abort "#{manifest}:#{line_number}: expected '<skill> <source>'" unless source && !extra
  abort "#{manifest}:#{line_number}: unknown skill #{skill}" unless skills.key?(skill)
  abort "#{manifest}:#{line_number}: unsupported resource #{source}" unless resource_type(source)

  resource_edges[[skill, source]].add("copy")
end

handoffs = Set.new
skills.each do |skill, file|
  markdown = File.read(file, encoding: "UTF-8")
  frontmatter = markdown.match(/\A---[ \t]*\r?\n(.*?)^---[ \t]*(?:\r?\n|\z)/m)
  abort "#{file}: missing YAML frontmatter" unless frontmatter

  begin
    metadata = YAML.safe_load(frontmatter[1])
  rescue Psych::Exception => error
    abort "#{file}: #{error.message}"
  end
  unless metadata.is_a?(Hash) && metadata["name"] == skill && metadata["description"].is_a?(String)
    abort "#{file}: expected name #{skill} and a description"
  end

  metadata.fetch("description").scan(/\buse\s+`?(ios-tuist-[a-z0-9-]+)\b/i).flatten.each do |target|
    abort "#{file}: unknown handoff skill #{target}" unless skills.key?(target)

    handoffs.add([skill, target])
  end
  SkillMarkdown.each_link(frontmatter.post_match) do |target|
    reference = target.sub(/[?#].*\z/m, "").delete_prefix("./")
    resource_edges[[skill, reference]].add("link") if RESOURCE_TYPES.fetch("ref").match?(reference)
  end
end

nodes_by_type = { "skill" => skills.keys }
resources = resource_edges.keys.map(&:last).uniq.sort
RESOURCE_TYPES.each_key do |kind|
  nodes_by_type[kind] = resources.select { |path| resource_type(path) == kind }
end

common_resources = resource_edges.keys.group_by(&:last).select do |_resource, edges|
  edges.size == skills.size
end.keys.to_set

ids = {}
common_nodes = []
graph = ["```mermaid", "flowchart LR"]
nodes_by_type.each do |kind, nodes|
  nodes.each.with_index(1) do |node, index|
    id = "#{kind}#{index}"
    ids[node] = id
    if common_resources.include?(node)
      common_nodes << %(    #{id}["#{node}"])
    else
      graph << %(  #{id}["#{node}"])
    end
  end
end

unless common_nodes.empty?
  graph << '  subgraph all_skills["All skills include"]'
  graph.concat(common_nodes)
  graph << "  end"
end

resource_edges.sort.each do |(skill, resource), sources|
  next if common_resources.include?(resource)

  label = sources.size == 2 ? "linked copy" : sources.first
  graph << "  #{ids.fetch(skill)} -->|#{label}| #{ids.fetch(resource)}"
end
handoffs.sort.each do |source, target|
  graph << "  #{ids.fetch(source)} -. handoff .-> #{ids.fetch(target)}"
end
graph << "```"
generated = graph.join("\n") + "\n"

unless check_file
  print generated
  exit
end

abort "no such file: #{check_file}" unless File.file?(check_file)
lines = File.binread(check_file).lines
markers = lines.each_index.select do |index|
  lines[index].match?(/<!--\s*(?:BEGIN|END)\s+generated:skill-graph\b/i)
end
first, last = markers
unless markers.size == 2 &&
       lines[first] == "<!-- BEGIN generated:skill-graph -->\n" &&
       lines[last].delete_suffix("\n") == "<!-- END generated:skill-graph -->"
  abort "#{check_file}: expected exactly one BEGIN/END generated:skill-graph block"
end
unless lines[(first + 1)...last].join == generated
  abort "#{check_file}: generated skill graph is out of date; refresh it with scripts/gen-skill-graph.sh"
end
RUBY
