require "rails_helper"

RSpec.describe RefreshVideoTranscriptJob do
  let(:video) { create(:video, status: "awaiting_transcript", zoom_meeting_id: "meeting_abc") }
  let(:transcript_path) { Rails.root.join("tmp", "zoom_recordings", "refreshed.vtt").to_s }

  let(:recording_with_transcript) do
    {
      "recording_files" => [
        { "id" => "f1", "file_type" => "TRANSCRIPT", "status" => "completed", "download_url" => "https://zoom/dl/abc" }
      ]
    }
  end

  let(:recording_without_transcript) do
    {
      "recording_files" => [
        { "id" => "f1", "file_type" => "MP4", "status" => "completed", "download_url" => "https://zoom/dl/mp4" }
      ]
    }
  end

  let(:mock_zoom_client) { instance_double(ZoomClient) }

  before do
    FileUtils.mkdir_p(Rails.root.join("tmp", "zoom_recordings"))
    File.write(transcript_path, "WEBVTT\n\n00:00:00.000 --> 00:00:05.000\nHello from refresh\n")
    allow(ZoomClient).to receive(:new).and_return(mock_zoom_client)
    allow(SummarizeVideoJob).to receive(:perform_now)
    allow(YoutubeChaptersService).to receive_message_chain(:new, :call)
  end

  after { FileUtils.rm_rf(Rails.root.join("tmp", "zoom_recordings")) }

  describe "when Zoom now has the transcript" do
    before do
      allow(mock_zoom_client).to receive(:get_meeting_recordings).with("meeting_abc").and_return(recording_with_transcript)
      allow(mock_zoom_client).to receive(:download_file).and_return(File.read(transcript_path))
      allow(mock_zoom_client).to receive(:delete_meeting_recordings)
    end

    it "saves the transcript on the video and re-runs SummarizeVideoJob" do
      allow(SummarizeVideoJob).to receive(:perform_now) do |v|
        v.update!(status: "published", tldr: "ok")
      end

      described_class.perform_now(video, attempt: 1)

      video.reload
      expect(video.transcript).to include("Hello from refresh")
      expect(SummarizeVideoJob).to have_received(:perform_now).with(video)
      expect(video.status).to eq("published")
    end

    it "deletes the Zoom recording once summary succeeds" do
      allow(SummarizeVideoJob).to receive(:perform_now) do |v|
        v.update!(status: "published", tldr: "ok")
      end

      described_class.perform_now(video, attempt: 1)

      expect(mock_zoom_client).to have_received(:delete_meeting_recordings).with("meeting_abc")
    end
  end

  describe "when Zoom still has no transcript" do
    before do
      allow(mock_zoom_client).to receive(:get_meeting_recordings).with("meeting_abc").and_return(recording_without_transcript)
    end

    it "schedules the next retry on attempt 1" do
      expect {
        described_class.perform_now(video, attempt: 1)
      }.to have_enqueued_job(RefreshVideoTranscriptJob).with(video, attempt: 2)
    end

    it "schedules the next retry on attempt 2" do
      expect {
        described_class.perform_now(video, attempt: 2)
      }.to have_enqueued_job(RefreshVideoTranscriptJob).with(video, attempt: 3)
    end

    it "gives up after max attempts and sets status to summary_failed" do
      mailer_double = double("mailer", deliver_later: true)
      allow(PipelineFailureMailer).to receive(:summary_failed).and_return(mailer_double)

      described_class.perform_now(video, attempt: 3)

      expect(video.reload.status).to eq("summary_failed")
      expect(PipelineFailureMailer).to have_received(:summary_failed).with(video)
      expect(mailer_double).to have_received(:deliver_later)
    end

    it "does not schedule another retry after max attempts" do
      allow(PipelineFailureMailer).to receive_message_chain(:summary_failed, :deliver_later)

      expect {
        described_class.perform_now(video, attempt: 3)
      }.not_to have_enqueued_job(RefreshVideoTranscriptJob)
    end
  end
end
