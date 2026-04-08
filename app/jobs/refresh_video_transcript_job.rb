class RefreshVideoTranscriptJob < ApplicationJob
  queue_as :default

  # Absolute offsets from the original failure (T+15min, T+30min, T+45min).
  # `attempt: 1` is the first scheduled retry; `attempt: MAX_ATTEMPT` is the
  # last try before giving up.
  RETRY_DELAYS = { 1 => 15.minutes, 2 => 15.minutes, 3 => 15.minutes }.freeze
  MAX_ATTEMPT = 3

  def perform(video, attempt: 1)
    Rails.logger.info("[RefreshVideoTranscript] Video##{video.id} attempt #{attempt}")

    if video.transcript.present?
      Rails.logger.info("[RefreshVideoTranscript] Video##{video.id} already has a transcript — re-summarizing")
      run_summarizer(video)
      return
    end

    transcript = fetch_transcript_from_zoom(video)

    if transcript.present?
      video.update!(transcript: transcript)
      run_summarizer(video)
    else
      handle_no_transcript(video, attempt)
    end
  end

  private

  def fetch_transcript_from_zoom(video)
    return nil if video.zoom_meeting_id.blank?

    client = ZoomClient.new
    data = client.get_meeting_recordings(video.zoom_meeting_id)
    files = data["recording_files"] || []

    transcript_file = files.find do |f|
      f["file_type"] == "TRANSCRIPT" && f["status"] == "completed" && f["download_url"].present?
    end
    return nil unless transcript_file

    vtt = client.download_file(transcript_file["download_url"])
    parsed = ZoomVttParser.parse(vtt)
    parsed.presence
  rescue ZoomClient::Error => e
    Rails.logger.warn("[RefreshVideoTranscript] Zoom fetch failed for Video##{video.id}: #{e.message}")
    nil
  end

  def run_summarizer(video)
    SummarizeVideoJob.perform_now(video)
    video.reload

    if video.status == "published"
      push_chapters_to_youtube(video)
      delete_zoom_recording(video)
    end
  end

  def push_chapters_to_youtube(video)
    return if video.chapters.blank?
    YoutubeChaptersService.new(video).call
  rescue => e
    Rails.logger.warn("[RefreshVideoTranscript] YouTube chapter push failed for Video##{video.id}: #{e.message}")
  end

  def delete_zoom_recording(video)
    return if video.zoom_meeting_id.blank?
    ZoomClient.new.delete_meeting_recordings(video.zoom_meeting_id)
    Rails.logger.info("[RefreshVideoTranscript] Deleted Zoom recording for meeting #{video.zoom_meeting_id}")
  rescue ZoomClient::Error => e
    Rails.logger.warn("[RefreshVideoTranscript] Failed to delete Zoom recording: #{e.message}")
  end

  def handle_no_transcript(video, attempt)
    if attempt >= MAX_ATTEMPT
      Rails.logger.error("[RefreshVideoTranscript] Giving up on Video##{video.id} after #{attempt} attempts")
      video.update!(status: "summary_failed")
      PipelineFailureMailer.summary_failed(video).deliver_later
    else
      next_attempt = attempt + 1
      delay = RETRY_DELAYS[next_attempt] || 15.minutes
      Rails.logger.info("[RefreshVideoTranscript] No transcript yet for Video##{video.id} — retry #{next_attempt} in #{delay.inspect}")
      self.class.set(wait: delay).perform_later(video, attempt: next_attempt)
    end
  end
end
