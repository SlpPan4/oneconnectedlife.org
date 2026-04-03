class VideoSummarizerService
  MODEL = "claude-sonnet-4-6"

  def initialize(video)
    @video = video
  end

  def call
    @video.update!(status: "processing")

    transcript = fetch_transcript
    raise "Could not fetch transcript for #{@video.youtube_id}" if transcript.blank?

    @video.update!(transcript: transcript)

    result = summarize(transcript)

    @video.update!(
      tldr: result[:tldr],
      summary: result[:summary],
      chapters: result[:chapters],
      status: "published"
    )
  rescue => e
    @video.update!(status: "error")
    Rails.logger.error("VideoSummarizerService failed for Video##{@video.id}: #{e.message}")
    raise
  end

  private

  def fetch_transcript
    fetch_via_youtube_api || fetch_via_python
  end

  def fetch_via_youtube_api
    require "net/http"
    require "json"

    api_key = ENV["GOOGLE_API_KEY"]
    return nil unless api_key.present?

    # Step 1: List caption tracks
    list_url = "https://www.googleapis.com/youtube/v3/captions?videoId=#{@video.youtube_id}&part=snippet&key=#{api_key}"
    list_response = Net::HTTP.get_response(URI(list_url))
    return nil unless list_response.is_a?(Net::HTTPSuccess)

    captions = JSON.parse(list_response.body)["items"]
    return nil if captions.blank?

    # Prefer English, fall back to first available
    caption = captions.find { |c| c.dig("snippet", "language")&.start_with?("en") } || captions.first
    caption_id = caption["id"]

    # Step 2: Download caption track (requires OAuth for third-party videos)
    # For videos we own, use the Google Calendar OAuth credentials
    service = Google::Apis::YoutubeV3::YouTubeService.new
    service.authorization = build_youtube_credentials

    srt = service.download_caption(caption_id, tfmt: "srt")

    # Parse SRT to timestamped lines
    parse_srt(srt)
  rescue Google::Apis::Error => e
    Rails.logger.warn("YouTube API transcript fetch failed: #{e.message}")
    nil
  rescue => e
    Rails.logger.warn("YouTube API transcript fetch failed: #{e.message}")
    nil
  end

  def fetch_via_python
    venv = "/Users/mihai/coding/ocl/youtube-chapters/.venv/bin/python3"
    python = File.exist?(venv) ? venv : "python3"

    script = <<~PYTHON
      from youtube_transcript_api import YouTubeTranscriptApi
      api = YouTubeTranscriptApi()
      transcript = api.fetch('#{@video.youtube_id}')
      for snippet in transcript:
          m, s = divmod(int(snippet.start), 60)
          h, m = divmod(m, 60)
          ts = f'{h}:{m:02d}:{s:02d}' if h else f'{m}:{s:02d}'
          print(f'[{ts}] {snippet.text}')
    PYTHON

    output = `#{python} -c #{Shellwords.escape(script)} 2>/dev/null`
    output.presence
  rescue => e
    Rails.logger.warn("Python transcript fetch failed: #{e.message}")
    nil
  end

  def build_youtube_credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      refresh_token: ENV["GOOGLE_CALENDAR_REFRESH_TOKEN"],
      scope: "https://www.googleapis.com/auth/youtube.force-ssl"
    )
  end

  def parse_srt(srt)
    lines = []
    srt.scan(/(\d{2}):(\d{2}):(\d{2}),\d{3} --> .*?\n(.*?)(?:\n\n|\z)/m).each do |h, m, s, text|
      h, m, s = h.to_i, m.to_i, s.to_i
      ts = h > 0 ? "#{h}:#{format('%02d', m)}:#{format('%02d', s)}" : "#{m}:#{format('%02d', s)}"
      clean = text.strip.gsub("\n", " ")
      lines << "[#{ts}] #{clean}" if clean.present?
    end
    lines.any? ? lines.join("\n") : nil
  end

  def summarize(transcript)
    client = Anthropic::Client.new

    prompt = <<~PROMPT
      You are summarizing a YouTube video transcript. The video title is: "#{@video.title}"

      Provide your response in exactly this format (use these exact headers):

      TLDR:
      [One sentence summary — what is this video about and why should someone watch it?]

      SUMMARY:
      [2-4 paragraph summary covering the main topics, key arguments, and notable moments. Include approximate timestamps for major topics.]

      CHAPTERS:
      [YouTube-format chapter list with timestamps, one per line, starting with 0:00. Example:
      0:00 Intro
      2:15 Topic one
      5:30 Topic two]

      Here is the transcript:

      #{transcript.truncate(100_000)}
    PROMPT

    response = client.messages.create(
      model: MODEL,
      max_tokens: 4096,
      messages: [{ role: "user", content: prompt }]
    )

    text = response.content.first.text
    parse_response(text)
  end

  def parse_response(text)
    tldr = text[/TLDR:\s*\n(.*?)(?:\n\n|\nSUMMARY:)/m, 1]&.strip
    summary = text[/SUMMARY:\s*\n(.*?)(?:\n\nCHAPTERS:)/m, 1]&.strip
    chapters = text[/CHAPTERS:\s*\n(.*)/m, 1]&.strip

    { tldr: tldr, summary: summary, chapters: chapters }
  end
end
