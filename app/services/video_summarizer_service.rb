class VideoSummarizerService
  VENV_PYTHON = "/Users/mihai/coding/ocl/youtube-chapters/.venv/bin/python3"
  PYTHON = File.exist?(VENV_PYTHON) ? VENV_PYTHON : "python3"
  MODEL = "claude-sonnet-4-6"

  def initialize(video)
    @video = video
  end

  def call
    @video.update!(status: "processing")

    transcript = fetch_transcript
    raise "Could not fetch transcript for #{@video.youtube_id}" if transcript.blank?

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

    output = `#{PYTHON} -c #{Shellwords.escape(script)} 2>/dev/null`
    output.presence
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
