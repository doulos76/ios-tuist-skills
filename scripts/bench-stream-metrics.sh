#!/bin/bash
# Summarize Claude stream-json without counting assistant usage again on top of result totals.
set -euo pipefail
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { echo "Usage: $0 <run.jsonl> [<turn2.jsonl>]" >&2; exit 2; }
ruby -rjson -rshellwords -e '
  def command_segments(command)
    segments = []
    segment = +""
    quote = nil
    escaped = false
    i = 0
    while i < command.length
      char = command[i]
      if escaped
        segment << char
        escaped = false
      elsif char == "\\"
        segment << char
        escaped = true
      elsif quote
        segment << char
        quote = nil if char == quote
      elsif char == "\x27" || char == "\""
        segment << char
        quote = char
      elsif char == ";" || char == "\n" || char == "|" || command[i, 2] == "&&"
        segments << segment
        segment = +""
        i += 1 if command[i, 2] == "&&" || command[i, 2] == "||"
      else
        segment << char
      end
      i += 1
    end
    segments << segment
  end

  metrics = {"skill"=>"none", "references_read"=>[], "num_turns"=>0, "duration_ms"=>0,
             "cost_usd"=>0, "input_tokens"=>0, "output_tokens"=>0,
             "cache_read_tokens"=>0, "cache_creation_tokens"=>0,
             "result_subtype"=>"missing", "session_id"=>nil, "turn_outcomes"=>[]}
  skills = []
  ARGV.each do |path|
    result = nil
    File.foreach(path) do |line|
      next if line.strip.empty?
      event = JSON.parse(line)
      metrics["session_id"] = event["session_id"] if event["session_id"]
      if event["type"] == "assistant"
        event.fetch("message", {}).fetch("content", []).each do |block|
          next unless block["type"] == "tool_use"
          input = block.fetch("input", {})
          case block["name"]
          when "Skill"
            skills << input["skill"] if input["skill"]
          when "Read", "Bash"
            text = block["name"] == "Read" ? input["file_path"] : input["command"]
            metrics["references_read"].concat(text.to_s.scan(%r{(?:^|[\s/"\x27])references/([^\s/"\x27;|&<>]+\.md)}).flatten)
            if block["name"] == "Bash"
              in_references = false
              command_segments(text.to_s).each do |segment|
                begin
                  tokens = Shellwords.split(segment)
                rescue ArgumentError
                  next # An incomplete quoted segment cannot supply reliable tokens.
                end
                if tokens.first == "cd"
                  in_references = tokens[1] && File.basename(tokens[1]) == "references"
                elsif in_references
                  tokens.each do |token|
                    next unless token.match?(%r{\A[^\s/]+\.md\z})
                    metrics["references_read"] << (token == "*.md" ? "(all)" : token)
                  end
                end
              end
            end
          end
        end
      end
      result = event if event["type"] == "result"
    end
    # A successful CLI result can still be a question rather than completed work.
    text = result ? result.fetch("result", "").to_s.rstrip : ""
    # Ignore only the final contract block, without interpreting its YAML.
    text = text.sub(/^```ios-tuist-result[ \t]*\r?\n(?:(?!^```[ \t]*\r?$).)*^```[ \t]*\z/m, "").rstrip
    metrics["turn_outcomes"] << (text.end_with?("?") ? "asked" : (result ? result.fetch("subtype", "missing") : "missing"))
    if result
      %w[num_turns duration_ms].each { |key| metrics[key] += result.fetch(key, 0) }
      # Resumed results report cumulative session cost; usage and duration are per turn.
      metrics["cost_usd"] = result.fetch("total_cost_usd", 0)
      usage = result.fetch("usage", {})
      {"input_tokens"=>"input_tokens", "output_tokens"=>"output_tokens",
       "cache_read_tokens"=>"cache_read_input_tokens",
       "cache_creation_tokens"=>"cache_creation_input_tokens"}.each do |key, source|
        metrics[key] += usage.fetch(source, 0)
      end
    end
    # Keep an earlier capped/failed turn visible even when a later turn succeeds.
    subtype = result ? result.fetch("subtype", "missing") : "missing"
    if metrics["result_subtype"] == "missing" || metrics["result_subtype"] == "success" || subtype != "success"
      metrics["result_subtype"] = subtype
    end
  end
  metrics["skill"] = skills.uniq.join(", ") unless skills.empty?
  metrics["references_read"].uniq!
  metrics["references_read"].sort!
  puts JSON.generate(metrics)
' "$@"
