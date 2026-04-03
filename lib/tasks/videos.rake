require "shellwords"

namespace :videos do
  desc "Import videos from JSON file. Usage: rake videos:import FILE=path/to/file.json MODULE=education"
  task import: :environment do
    file = ENV.fetch("FILE", Rails.root.join("db/seeds/all_videos.json"))
    module_key = ENV.fetch("MODULE", "education")

    unless File.exist?(file)
      puts "File not found: #{file}"
      exit 1
    end

    puts "Importing videos from #{file} (module: #{module_key})..."
    result = VideoImportService.call(json_path: file, module_key: module_key)
    puts "Done. Total: #{result[:total]}, Created: #{result[:created]}, Skipped: #{result[:skipped]}"
  end

  desc "Add a YouTube video, fetch transcript, and summarize. Usage: rake videos:add URL=https://youtu.be/xxx [MODULE=education] [SUMMARIZE=1]"
  task add: :environment do
    url = ENV["URL"]
    module_key = ENV["MODULE"]
    summarize = ENV.fetch("SUMMARIZE", "1") == "1"

    if url.blank?
      puts "Usage: rake videos:add URL=<youtube_url> [MODULE=education] [SUMMARIZE=1]"
      exit 1
    end

    youtube_id = Video.extract_youtube_id(url)
    if youtube_id.blank?
      puts "Could not extract YouTube ID from: #{url}"
      exit 1
    end

    video = Video.find_or_initialize_by(youtube_id: youtube_id)
    was_new = video.new_record?

    # Fetch title via oEmbed
    if video.title.blank? || was_new
      title = fetch_youtube_title(youtube_id)
      video.title = title || "Untitled Video"
    end
    video.status = "draft"
    video.recorded_on ||= VideoImportService.parse_recorded_on(video.title)

    # Fetch transcript via Python youtube_transcript_api
    if video.transcript.blank?
      puts "Fetching transcript for #{youtube_id}..."
      transcript = fetch_transcript_via_python(youtube_id)
      if transcript.present?
        video.transcript = transcript
        puts "Transcript fetched (#{transcript.lines.count} lines)"
      else
        puts "No transcript available — video will be created without one"
      end
    else
      puts "Transcript already present (#{video.transcript.lines.count} lines)"
    end

    video.save!
    puts was_new ? "Created Video##{video.id}" : "Updated Video##{video.id}"

    # Assign to module
    if module_key.present?
      video.video_modules.find_or_create_by!(module_key: module_key)
      puts "Assigned to module: #{module_key}"
    end

    # Summarize
    if summarize && video.transcript.present?
      puts "Summarizing with AI..."
      SummarizeVideoJob.perform_now(video)
      video.reload
      puts "Summary: #{video.tldr}" if video.tldr.present?
    end

    puts ""
    puts "Video##{video.id}: #{video.title}"
    puts "Status: #{video.status}"
    puts "URL: #{video.youtube_url}"
    puts "App: /videos/#{video.id}"
  end
end

def fetch_youtube_title(youtube_id)
  require "net/http"
  require "json"
  url = "https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=#{youtube_id}&format=json"
  response = Net::HTTP.get_response(URI(url))
  JSON.parse(response.body)["title"] if response.is_a?(Net::HTTPSuccess)
rescue StandardError => e
  puts "Warning: Could not fetch title: #{e.message}"
  nil
end

def fetch_transcript_via_python(youtube_id)
  venv_python = File.expand_path("~/coding/ocl/youtube-chapters/.venv/bin/python3")
  unless File.executable?(venv_python)
    puts "Warning: Python venv not found at #{venv_python}, trying system python3"
    venv_python = "python3"
  end

  script = <<~PYTHON
    from youtube_transcript_api import YouTubeTranscriptApi
    api = YouTubeTranscriptApi()
    transcript = api.fetch('#{youtube_id}')
    for snippet in transcript:
        m, s = divmod(int(snippet.start), 60)
        h, m = divmod(m, 60)
        ts = f'{h}:{m:02d}:{s:02d}' if h else f'{m}:{s:02d}'
        print(f'[{ts}] {snippet.text}')
  PYTHON

  output = `#{venv_python} -c #{Shellwords.escape(script)} 2>/dev/null`
  $?.success? && output.present? ? output : nil
rescue StandardError => e
  puts "Warning: Transcript fetch failed: #{e.message}"
  nil
end
