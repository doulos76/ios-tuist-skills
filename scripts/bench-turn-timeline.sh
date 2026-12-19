#!/bin/bash
# Show model gaps and tool durations from Claude stream-json message timestamps.
set -euo pipefail
[ "$#" -ge 1 ] || { echo "Usage: $0 <run.jsonl> [<turn2.jsonl>...]" >&2; exit 2; }
for path in "$@"; do
  [ -f "$path" ] || { echo "Missing file: $path" >&2; exit 1; }
done
ruby -rjson -e '
  require "time"

  puts %w[file seq kind name detail start seconds].join("\t")
  ARGV.each do |path|
    rows = []
    pending = {}
    first_message = true
    model_start = nil
    File.foreach(path) do |line|
      begin
        event = JSON.parse(line)
      rescue JSON::ParserError
        next
      end
      next unless event.is_a?(Hash) && %w[assistant user].include?(event["type"])
      timestamp = event["timestamp"]
      next unless timestamp
      time = Time.iso8601(timestamp)
      if first_message
        model_start = [timestamp, time]
        first_message = false
      end
      message = event["message"]
      blocks = message.is_a?(Hash) ? message["content"] : nil
      blocks = blocks.is_a?(Array) ? blocks.select { |block| block.is_a?(Hash) } : []
      if event["type"] == "assistant"
        if model_start
          name = if blocks.any? { |block| block["type"] == "thinking" }
                   "think"
                 elsif blocks.any? { |block| block["type"] == "text" }
                   "text"
                 else
                   "tool_use"
                 end
          rows << [File.basename(path), rows.size + 1, "model", name, "", model_start[0],
                   format("%.3f", time - model_start[1])]
          model_start = nil
        end
        blocks.each do |block|
          next unless block["type"] == "tool_use"
          input = block.fetch("input", {})
          detail = if block["name"] == "Bash"
                     input["command"]
                   else
                     input["file_path"] || input["skill"] || input["pattern"]
                   end
          detail = detail.to_s.split(/\r?\n/, 2).first.to_s.gsub(/[\t\r\n]/, " ")[0, 100]
          row = [File.basename(path), rows.size + 1, "tool", block["name"], detail, timestamp, ""]
          rows << row
          pending[block["id"]] = [row, time]
        end
      else
        blocks.each do |block|
          next unless block["type"] == "tool_result"
          tool = pending.delete(block["tool_use_id"])
          tool[0][6] = format("%.3f", time - tool[1]) if tool
          model_start = [timestamp, time]
        end
      end
    end
    rows.each { |row| puts row.join("\t") }
  end
' "$@"
