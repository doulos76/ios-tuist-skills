# The skill map uses inline and reference-style Markdown links.
module SkillMarkdown
  SPACE = /[ \t]*(?:\r?\n[ \t]*)?/
  GAP = /(?:[ \t]+(?:\r?\n[ \t]*)?|\r?\n[ \t]*)/
  TITLE = /"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|\((?:\\.|[^()\\\n])*\)/

  # The parentheses group matches only when called from a bare destination.
  DESTINATION = /
    (?<destination><(?:\\[[:punct:]]|[^<>\n])*>|(?:\\[[:punct:]]|[^\s()<>]|\g<parentheses>)+)
    (?<parentheses>\((?:\\[[:punct:]]|[^\s()<>]|\g<parentheses>)*\)){0}
  /x

  DEFINITION = /^ {0,3}\[(?<label>[^\[\]\n]+)\]:#{SPACE}#{DESTINATION}(?:#{GAP}(?:#{TITLE}))?[ \t]*\r?$/
  LINK = /
    (?<!\\)(?<text>\[(?:\\[[:punct:]]|[^\[\]\\\r\n]|\r?\n(?![ \t]*\r?\n)|\g<text>)*\])
    (?:
      (?<inline>\(#{SPACE}(?:#{DESTINATION})?(?:#{GAP}(?:#{TITLE}))?#{SPACE}\))
      | \[(?<label>[^\[\]\n]*)\]
    )?
  /x

  def self.each_link(markdown, &block)
    references = {}
    prose = without_fences(markdown).gsub(DEFINITION) do |definition|
      match = Regexp.last_match
      references[normalize_label(match[:label])] ||= match[:destination]
      "\n" * definition.count("\n")
    end
    scan_links(prose, references, 1, &block)
  end

  def self.scan_links(prose, references, line, &block)
    previous_start = position = 0
    while (match = LINK.match(prose, position))
      start = match.begin(0)
      line += prose[previous_start...start].count("\n")
      previous_start = start
      position = match.end(0)

      text = match[:text][1...-1]
      # A link label can contain an image with its own destination.
      scan_links(text, references, line, &block) if text.include?("[")

      target = match[:destination]
      unless match[:inline]
        label = match[:label]
        label = text if label.nil? || label.empty?
        target = references[normalize_label(label)]
        # An undefined label can be the text of a following inline link.
        position = match.end(:text) unless target
      end
      next unless target

      yield target.delete_prefix("<").delete_suffix(">").gsub(/\\([[:punct:]])/, '\1'), line
    end
  end

  def self.normalize_label(label)
    label.downcase.gsub(/\s+/, " ").strip
  end

  def self.without_fences(markdown)
    fence = nil
    markdown.lines.map do |line|
      if fence
        fence = nil if line.strip.match?(/\A#{Regexp.escape(fence)}#{Regexp.escape(fence[0])}*\z/)
        "\n"
      elsif (fence = line[/\A {0,3}(`{3,}|~{3,})/, 1])
        "\n"
      else
        line
      end
    end.join
  end

  private_class_method :scan_links, :normalize_label, :without_fences
end
