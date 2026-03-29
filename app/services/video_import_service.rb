class VideoImportService
  DATE_PATTERNS = [
    /\A(\d{4})\s+(\d{2})\s+(\d{2})\b/,
    /\A(\d{4})-(\d{2})-(\d{2})\b/,
    /\A(\d{4})\.(\d{2})\.(\d{2})\b/
  ].freeze

  def self.call(json_path:, module_key: "education")
    data = JSON.parse(File.read(json_path))
    created = 0
    skipped = 0

    data.each do |entry|
      video = Video.find_or_initialize_by(youtube_id: entry["id"])
      was_new = video.new_record?

      video.assign_attributes(
        title: entry["title"],
        description: entry["description"],
        published_at: entry["published_at"]
      )
      video.recorded_on ||= parse_recorded_on(entry["title"])

      if video.save
        if was_new
          created += 1
          video.video_modules.find_or_create_by!(module_key: module_key) if module_key
        end
      else
        skipped += 1
      end
    end

    { total: data.size, created: created, skipped: skipped }
  end

  def self.parse_recorded_on(title)
    DATE_PATTERNS.each do |pattern|
      if (match = title.match(pattern))
        return Date.new(match[1].to_i, match[2].to_i, match[3].to_i)
      end
    end
    nil
  rescue Date::Error
    nil
  end
end
