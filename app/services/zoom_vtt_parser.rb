module ZoomVttParser
  module_function

  def parse(vtt_content)
    lines = []
    vtt_content.scan(/(\d{2}):(\d{2}):(\d{2})\.\d+ --> .*?\n(.*?)(?:\n\n|\z)/m).each do |h, m, s, text|
      h, m, s = h.to_i, m.to_i, s.to_i
      ts = h > 0 ? "#{h}:#{format('%02d', m)}:#{format('%02d', s)}" : "#{m}:#{format('%02d', s)}"
      clean = text.strip.gsub("\n", " ")
      lines << "[#{ts}] #{clean}" if clean.present?
    end
    lines.join("\n")
  end
end
