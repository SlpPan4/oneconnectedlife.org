class ZoomToYoutubeJob < ApplicationJob
  queue_as :default

  def perform(meeting_id: nil, recording_data: nil, download_token: nil)
    Rails.logger.info("[ZoomToYoutubeJob] Starting pipeline for meeting #{meeting_id || 'from webhook data'}")

    # Step 1: Download recordings from Zoom
    downloader = ZoomRecordingDownloaderService.new(
      meeting_id: meeting_id,
      recording_data: recording_data,
      download_token: download_token
    )
    result = downloader.call

    if result.videos.empty?
      Rails.logger.warn("[ZoomToYoutubeJob] No videos found for meeting #{meeting_id}")
      return
    end

    # Read Zoom transcripts (VTT files) if available
    zoom_transcript = result.transcripts.map { |path| parse_vtt(File.read(path)) }.join("\n")

    # Read Zoom chat transcript if available
    chat_transcript = result.chat_files.map { |path| File.read(path) }.join("\n").presence

    # Step 2: Process each video
    success_count = 0
    result.videos.each_with_index do |video_path, index|
      process_video(
        video_path: video_path,
        topic: result.meeting_topic,
        start_time: result.start_time,
        meeting_id: meeting_id,
        transcript: zoom_transcript.presence,
        chat_transcript: chat_transcript,
        participants: result.participants,
        index: index,
        total: result.videos.size
      )
      success_count += 1
    rescue => e
      Rails.logger.error("[ZoomToYoutubeJob] Failed to process video #{video_path}: #{e.message}")
      next
    end

    # Step 3: Delete Zoom cloud recording only if ALL videos uploaded successfully
    if meeting_id.present? && success_count == result.videos.size
      delete_zoom_recording(meeting_id)
    elsif success_count < result.videos.size
      Rails.logger.warn("[ZoomToYoutubeJob] Skipping Zoom recording deletion — #{result.videos.size - success_count} video(s) failed")
    end
  ensure
    cleanup_temp_files
  end

  private

  def process_video(video_path:, topic:, start_time:, meeting_id:, transcript:, chat_transcript:, participants:, index:, total:)
    title = build_title(topic, start_time, index, total)

    # Step 2a: Upload to YouTube
    Rails.logger.info("[ZoomToYoutubeJob] Uploading to YouTube: #{title}")
    youtube_id = YoutubeUploadService.new(
      video_path,
      title: title,
      description: "Recorded via Zoom on #{format_date(start_time)}",
      privacy: "unlisted"
    ).call

    Rails.logger.info("[ZoomToYoutubeJob] Uploaded as #{youtube_id}")

    # Step 2b: Create/update Video record
    video = Video.find_or_initialize_by(youtube_id: youtube_id)
    video.assign_attributes(
      title: title,
      transcript: transcript,
      chat_transcript: chat_transcript,
      zoom_meeting_id: meeting_id,
      recorded_on: parse_date(start_time),
      uploader: User.find_by(email_address: "one.connected.life@gmail.com"),
      status: "draft"
    )
    video.save!

    # Step 2c: Link participants if we have names
    link_participants(video, participants) if participants.any?

    # Step 2d: Summarize (tightly coupled — runs immediately)
    Rails.logger.info("[ZoomToYoutubeJob] Summarizing video #{video.id}")
    SummarizeVideoJob.perform_now(video)

    # Step 2e: Push chapters to YouTube
    if video.reload.chapters.present?
      Rails.logger.info("[ZoomToYoutubeJob] Pushing chapters to YouTube for #{youtube_id}")
      YoutubeChaptersService.new(video).call
    end
  end

  def build_title(topic, start_time, index, total)
    date_str = format_date(start_time)
    clean_topic = topic.present? ? topic.gsub(/[<>]/, "-") : nil
    base = clean_topic.present? ? "#{date_str}: #{clean_topic}" : "#{date_str}: Zoom Recording"
    title = total > 1 ? "#{base} (Part #{index + 1}/#{total})" : base
    title.truncate(100)
  end

  def format_date(start_time)
    return "Unknown date" unless start_time.present?
    Time.parse(start_time).strftime("%a, %b %-d, %Y")
  end

  def parse_date(start_time)
    return nil unless start_time.present?
    Time.parse(start_time).to_date
  end

  def parse_vtt(vtt_content)
    lines = []
    vtt_content.scan(/(\d{2}):(\d{2}):(\d{2})\.\d+ --> .*?\n(.*?)(?:\n\n|\z)/m).each do |h, m, s, text|
      h, m, s = h.to_i, m.to_i, s.to_i
      ts = h > 0 ? "#{h}:#{format('%02d', m)}:#{format('%02d', s)}" : "#{m}:#{format('%02d', s)}"
      clean = text.strip.gsub("\n", " ")
      lines << "[#{ts}] #{clean}" if clean.present?
    end
    lines.join("\n")
  end

  PARTICIPANT_ALIASES = VideoSummarizerService::PARTICIPANT_ALIASES

  def link_participants(video, participant_names)
    participant_names.map { |name| PARTICIPANT_ALIASES[name] || name }.uniq.each do |name|
      participant = Participant.find_or_create_by!(name: name)
      VideoParticipant.find_or_create_by!(video: video, participant: participant)
    end
  end

  def delete_zoom_recording(meeting_id)
    ZoomClient.new.delete_meeting_recordings(meeting_id)
    Rails.logger.info("[ZoomToYoutubeJob] Deleted Zoom recording for meeting #{meeting_id}")
  rescue ZoomClient::Error => e
    Rails.logger.warn("[ZoomToYoutubeJob] Failed to delete Zoom recording: #{e.message}")
  end

  def cleanup_temp_files
    dir = ZoomRecordingDownloaderService::DOWNLOAD_DIR
    FileUtils.rm_rf(dir) if dir.exist?
  end
end
