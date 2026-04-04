class VideoSummarizerService
  MODEL = "claude-sonnet-4-6"

  def initialize(video)
    @video = video
  end

  def call
    @video.update!(status: "processing")

    transcript = fetch_transcript

    if transcript.blank?
      Rails.logger.warn("VideoSummarizerService: No transcript available for Video##{@video.id} (#{@video.youtube_id}) — skipping summarization, can retry later")
      @video.update!(status: "published")
      return
    end

    @video.update!(transcript: transcript)

    result = summarize(transcript)

    attrs = {
      tldr: result[:tldr],
      summary: result[:summary],
      chapters: result[:chapters],
      status: "published"
    }

    # Update title if current one is a generic Zoom title
    if result[:title].present? && generic_title?(@video.title)
      attrs[:title] = result[:title]
    end

    @video.update!(attrs)

    # Link participants extracted from the transcript
    link_participants(result[:participants]) if result[:participants].present?
  rescue => e
    @video.update!(status: "error")
    Rails.logger.error("VideoSummarizerService failed for Video##{@video.id}: #{e.message}")
    raise
  end

  private

  def fetch_transcript
    return @video.transcript if @video.transcript.present?

    fetch_via_youtube_api
  end

  def fetch_via_youtube_api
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

    # Download caption track via OAuth
    service = YoutubeCredentials.youtube_service
    srt = service.download_caption(caption_id, tfmt: "srt")
    parse_srt(srt)
  rescue Google::Apis::Error => e
    Rails.logger.warn("YouTube API transcript fetch failed: #{e.message}")
    nil
  rescue => e
    Rails.logger.warn("YouTube API transcript fetch failed: #{e.message}")
    nil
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

    recorded_on = @video.recorded_on&.strftime("%a, %b %-d, %Y")

    prompt = <<~PROMPT
      You are summarizing a YouTube video transcript. The video title is: "#{@video.title}"
      #{"The video was recorded on: #{recorded_on}" if recorded_on}

      Provide your response in exactly this format (use these exact headers):

      TITLE:
      [A descriptive title in the format "Date: Participants — topic summary". Example: "Tue, Mar 30, 2026: Mihai & Rob — ensoulment, meditation, education vision". Keep it under 100 characters. Use the recording date if available, otherwise infer from context.]

      PARTICIPANTS:
      [Comma-separated list of people who are speaking in the video. Only include people who actually speak, not people merely mentioned. Use first names only unless ambiguous.]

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

    if @video.chat_transcript.present?
      prompt += <<~CHAT

        The host also typed markers in the Zoom chat during the meeting. Use these timestamps
        to create more accurate chapter boundaries. Lines like "--- Game: X ---" or "--- Break ---"
        indicate section transitions.

        Chat transcript:

        #{@video.chat_transcript.truncate(10_000)}
      CHAT
    end

    response = client.messages.create(
      model: MODEL,
      max_tokens: 4096,
      messages: [ { role: "user", content: prompt } ]
    )

    text = response.content.first.text
    parse_response(text)
  end

  def parse_response(text)
    title = text[/TITLE:\s*\n(.*?)(?:\n\n|\nPARTICIPANTS:)/m, 1]&.strip
    participants = text[/PARTICIPANTS:\s*\n(.*?)(?:\n\n|\nTLDR:)/m, 1]&.strip
    tldr = text[/TLDR:\s*\n(.*?)(?:\n\n|\nSUMMARY:)/m, 1]&.strip
    summary = text[/SUMMARY:\s*\n(.*?)(?:\n\nCHAPTERS:)/m, 1]&.strip
    chapters = text[/CHAPTERS:\s*\n(.*)/m, 1]&.strip

    { title: title, participants: participants, tldr: tldr, summary: summary, chapters: chapters }
  end

  def generic_title?(title)
    title.match?(/OneConnectedLife's (Personal Meeting Room|Zoom Meeting)/i) ||
      title.match?(/\A\d{4}-\d{2}-\d{2}T/) ||
      title.match?(/\AZoom (Team )?Meeting\z/i)
  end

  PARTICIPANT_ALIASES = {
    "iPhone" => "Adriel",
    "OneConnectedLife" => "Mihai",
    "One Connected Life" => "Mihai"
  }.freeze

  def link_participants(participants_str)
    names = participants_str.split(",").map(&:strip).reject(&:blank?)
    names = names.map { |name| PARTICIPANT_ALIASES[name] || name }.uniq
    names.each do |name|
      participant = Participant.find_or_create_by!(name: name)
      VideoParticipant.find_or_create_by!(video: @video, participant: participant)
    rescue ActiveRecord::RecordInvalid
      # Skip duplicates
    end
  end
end
