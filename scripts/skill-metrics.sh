#!/bin/bash
# Reports the source size and formatting of skills on stdout.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

exec ruby -roptparse -rset -ruri -ryaml -r "$REPO_ROOT/scripts/lib/skill-markdown" - "$REPO_ROOT" "$@" <<'RUBY'
root = ARGV.shift
options = OptionParser.new do |parser|
  parser.banner = "Usage: scripts/skill-metrics.sh [--root DIR]"
  parser.on("--root DIR", "Read skill inputs from DIR") { |path| root = path }
end
begin
  options.parse!
  raise OptionParser::InvalidArgument, ARGV.join(" ") unless ARGV.empty?
rescue OptionParser::ParseError => error
  abort "#{error.message}\n#{options}"
end

REQUIRED_HEADINGS = Set.new([
  "Core Rule", "Purpose", "Trigger Conditions", "Non-Trigger Conditions",
  "Preconditions", "Version Safety", "Workflow", "Decision Rules", "Validation",
  "Failure Handling", "Output Contract", "Machine-readable result"
]).freeze

def read_markdown(path)
  text = File.read(path, encoding: "UTF-8")
  abort "#{path}: expected UTF-8 Markdown" unless text.valid_encoding?

  text
end

def prose_and_result_example(body)
  fence = nil
  result_fence = result_content = result_example = false
  prose = body.lines.map do |line|
    if fence
      if line.match?(/\A {0,3}#{Regexp.escape(fence[0])}{#{fence.length},}[ \t]*\r?\n?\z/)
        result_example ||= result_fence && result_content
        fence = nil
      elsif result_fence && !line.strip.empty?
        result_content = true
      end
      "\n"
    elsif (opening = line.match(/\A {0,3}(`{3,}|~{3,})([^\r\n]*)/))
      fence, info = opening.captures
      result_fence = info.split.first == "ios-tuist-result"
      result_content = false
      "\n"
    else
      line
    end
  end.join
  [prose, result_example]
end

def linked_references(file, prose)
  directory = File.dirname(file)
  prefix = File.join(directory, "references") + "/"
  paths = Set.new
  SkillMarkdown.each_link(prose) do |target|
    relative = URI::DEFAULT_PARSER.unescape(target.sub(/[?#].*\z/m, ""))
    next unless relative.match?(%r{\A(?:\./)*references/.+\.md\z})

    path = File.expand_path(relative, directory)
    paths.add(path) if path.start_with?(prefix)
  end
  paths.map { |path| read_markdown(path) }
end

def yes_no(value)
  value ? "yes" : "no"
end

def word_count(content)
  content.scan(/[^[:space:]]+/).size
end

root = File.expand_path(root)
skills = Dir.glob("skills/*/SKILL.md", base: root).sort
abort "no skills under #{File.join(root, 'skills')}" if skills.empty?

begin
  rows = skills.map do |path|
    file = File.join(root, path)
    skill = File.basename(File.dirname(path))
    markdown = read_markdown(file)
    frontmatter = markdown.match(/\A---[ \t]*\r?\n(.*?)^---[ \t]*(?:\r?\n|\z)/m)
    abort "#{file}: missing YAML frontmatter" unless frontmatter

    metadata = YAML.safe_load(frontmatter[1], filename: file)
    description = metadata["description"] if metadata.is_a?(Hash)
    abort "#{file}: expected a string description" unless description.is_a?(String)

    body = frontmatter.post_match
    prose, result_example = prose_and_result_example(body)
    references = linked_references(file, prose)
    headings = prose.scan(/^ {0,3}\#{1,6}[ \t]+([^\r\n]+)/).flatten.map do |heading|
      heading.rstrip.sub(/[ \t]+#+\z/, "")
    end
    heading_count = (REQUIRED_HEADINGS & headings).size

    description_words = word_count(description)
    body_words = word_count(body)
    reference_words = references.sum { |content| word_count(content) }
    total_words = description_words + body_words + reference_words
    characters = description.length + body.length + references.sum(&:length)
    approx_tokens = (characters + 3) / 4

    ["`#{skill}`", description_words, body_words, reference_words, total_words, approx_tokens,
     "#{heading_count}/#{REQUIRED_HEADINGS.size}", yes_no(description.include?("Use when")),
     yes_no(description.include?("Not for")), yes_no(result_example)]
  end
rescue SystemCallError, IOError, Psych::Exception => error
  abort error.message
end

puts "Skill metrics (report only). Approx. tokens use Unicode characters divided by 4, rounded up."
puts
puts "| Skill | Description words | Body words | Linked reference words | Total words | Approx. tokens (chars/4) | Required headings | `Use when` | `Not for` | `ios-tuist-result` example |"
puts "| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | --- | --- |"
rows.each { |row| puts "| #{row.join(' | ')} |" }
RUBY
