require "rails_helper"

RSpec.describe ZoomToYoutubeJob do
  let(:video_path) { Rails.root.join("tmp", "zoom_recordings", "test.mp4").to_s }
  let(:transcript_path) { Rails.root.join("tmp", "zoom_recordings", "test.vtt").to_s }
  let(:chat_path) { Rails.root.join("tmp", "zoom_recordings", "chat.txt").to_s }

  let(:download_result) do
    ZoomRecordingDownloaderService::Result.new(
      videos: [ video_path ],
      transcripts: [ transcript_path ],
      chat_files: [ chat_path ],
      meeting_topic: "CG Weekly",
      start_time: "2026-04-01T20:00:00Z",
      participants: [ "Mihai", "Sierra" ]
    )
  end

  before do
    FileUtils.mkdir_p(Rails.root.join("tmp", "zoom_recordings"))
    File.write(video_path, "fake video")
    File.write(transcript_path, "WEBVTT\n\n00:00:00.000 --> 00:00:05.000\nHello everyone\n\n00:00:05.000 --> 00:00:10.000\nWelcome to the meeting")
    File.write(chat_path, "20:05:30 From Mihai: --- Game: Noticing ---\n20:15:00 From Mihai: --- Game: Appreciation ---")

    allow(ZoomRecordingDownloaderService).to receive(:new).and_return(double(call: download_result))
    allow(YoutubeUploadService).to receive_message_chain(:new, :call).and_return("yt_new_123")
    allow(SummarizeVideoJob).to receive(:perform_now)
    allow(YoutubeChaptersService).to receive_message_chain(:new, :call)
    allow(ZoomClient).to receive(:new).and_return(instance_double(ZoomClient, delete_meeting_recordings: true))
  end

  after do
    FileUtils.rm_rf(Rails.root.join("tmp", "zoom_recordings"))
  end

  describe "#perform" do
    it "creates a Video record with the youtube_id" do
      expect {
        described_class.perform_now(meeting_id: "meeting_abc")
      }.to change(Video, :count).by(1)

      video = Video.last
      expect(video.youtube_id).to eq("yt_new_123")
      expect(video.zoom_meeting_id).to eq("meeting_abc")
      expect(video.title).to include("CG Weekly")
      expect(video.recorded_on).to eq(Date.new(2026, 4, 1))
    end

    it "stores the Zoom transcript on the video" do
      described_class.perform_now(meeting_id: "meeting_abc")

      video = Video.last
      expect(video.transcript).to include("Hello everyone")
      expect(video.transcript).to include("Welcome to the meeting")
    end

    it "stores the Zoom chat transcript on the video" do
      described_class.perform_now(meeting_id: "meeting_abc")

      video = Video.last
      expect(video.chat_transcript).to include("Game: Noticing")
      expect(video.chat_transcript).to include("Game: Appreciation")
    end

    it "triggers summarization" do
      described_class.perform_now(meeting_id: "meeting_abc")

      expect(SummarizeVideoJob).to have_received(:perform_now).with(an_instance_of(Video))
    end

    it "uploads to YouTube as unlisted" do
      described_class.perform_now(meeting_id: "meeting_abc")

      expect(YoutubeUploadService).to have_received(:new).with(
        video_path,
        title: including("CG Weekly"),
        description: including("Recorded via Zoom"),
        privacy: "unlisted"
      )
    end

    it "links participants from Zoom metadata" do
      described_class.perform_now(meeting_id: "meeting_abc")

      video = Video.last
      expect(video.participants.pluck(:name)).to contain_exactly("Mihai", "Sierra")
    end

    it "continues processing other videos if one fails" do
      multi_result = ZoomRecordingDownloaderService::Result.new(
        videos: [ video_path, "/nonexistent/bad.mp4" ],
        transcripts: [],
        chat_files: [],
        meeting_topic: "Multi Session",
        start_time: "2026-04-01T20:00:00Z",
        participants: []
      )
      allow(ZoomRecordingDownloaderService).to receive(:new).and_return(double(call: multi_result))

      # First upload succeeds, second will fail (YoutubeUploadService gets a bad path)
      call_count = 0
      allow(YoutubeUploadService).to receive(:new) do |path, **_opts|
        call_count += 1
        if call_count == 1
          double(call: "yt_ok_1")
        else
          raise YoutubeUploadService::Error, "file not found"
        end
      end

      expect {
        described_class.perform_now(meeting_id: "multi_meeting")
      }.to change(Video, :count).by(1)
    end
  end

  describe "multi-session title" do
    it "adds part numbers for multiple videos" do
      multi_result = ZoomRecordingDownloaderService::Result.new(
        videos: [ video_path, video_path ],
        transcripts: [],
        chat_files: [],
        meeting_topic: "Workshop",
        start_time: "2026-04-01T20:00:00Z",
        participants: []
      )
      allow(ZoomRecordingDownloaderService).to receive(:new).and_return(double(call: multi_result))

      call_count = 0
      allow(YoutubeUploadService).to receive(:new) do |_path, title:, **_opts|
        call_count += 1
        expect(title).to include("Part #{call_count}/2")
        double(call: "yt_part_#{call_count}")
      end

      described_class.perform_now(meeting_id: "workshop_123")
    end
  end

  describe "Zoom recording deletion" do
    let(:mock_zoom_client) { instance_double(ZoomClient, delete_meeting_recordings: true) }

    before do
      allow(ZoomClient).to receive(:new).and_return(mock_zoom_client)
    end

    it "deletes Zoom recording after all videos succeed and are summarized" do
      allow(SummarizeVideoJob).to receive(:perform_now) do |video|
        video.update!(status: "published", tldr: "ok")
      end

      described_class.perform_now(meeting_id: "meeting_abc")

      expect(mock_zoom_client).to have_received(:delete_meeting_recordings).with("meeting_abc")
    end

    it "does not delete recording when a video is awaiting transcript" do
      allow(SummarizeVideoJob).to receive(:perform_now) do |video|
        video.update!(status: "awaiting_transcript")
      end

      described_class.perform_now(meeting_id: "meeting_abc")

      expect(mock_zoom_client).not_to have_received(:delete_meeting_recordings)
    end

    it "schedules a RefreshVideoTranscriptJob when video is awaiting transcript" do
      allow(SummarizeVideoJob).to receive(:perform_now) do |video|
        video.update!(status: "awaiting_transcript")
      end

      expect {
        described_class.perform_now(meeting_id: "meeting_abc")
      }.to have_enqueued_job(RefreshVideoTranscriptJob).at_least(:once)
    end

    it "does not delete if any video fails" do
      multi_result = ZoomRecordingDownloaderService::Result.new(
        videos: [ video_path, "/nonexistent/bad.mp4" ],
        transcripts: [], chat_files: [],
        meeting_topic: "Partial Fail",
        start_time: "2026-04-01T20:00:00Z",
        participants: []
      )
      allow(ZoomRecordingDownloaderService).to receive(:new).and_return(double(call: multi_result))

      call_count = 0
      allow(YoutubeUploadService).to receive(:new) do |_path, **_opts|
        call_count += 1
        raise YoutubeUploadService::Error, "fail" if call_count > 1
        double(call: "yt_ok")
      end

      described_class.perform_now(meeting_id: "partial_fail")

      expect(mock_zoom_client).not_to have_received(:delete_meeting_recordings)
    end
  end

  describe "with no videos" do
    it "logs a warning and returns" do
      empty_result = ZoomRecordingDownloaderService::Result.new(
        videos: [], transcripts: [], chat_files: [], meeting_topic: "Empty", start_time: nil, participants: []
      )
      allow(ZoomRecordingDownloaderService).to receive(:new).and_return(double(call: empty_result))

      expect {
        described_class.perform_now(meeting_id: "empty_meeting")
      }.not_to change(Video, :count)
    end
  end
end
