require "rails_helper"

RSpec.describe ZoomRecordingDownloaderService do
  let(:client) { instance_double(ZoomClient) }
  let(:download_dir) { described_class::DOWNLOAD_DIR }

  let(:recording_data) do
    {
      "topic" => "CG Weekly",
      "start_time" => "2026-04-01T20:00:00Z",
      "recording_files" => [
        {
          "id" => "video1",
          "file_type" => "MP4",
          "file_name" => "recording.mp4",
          "download_url" => "https://zoom.us/rec/download/video1",
          "status" => "completed"
        },
        {
          "id" => "transcript1",
          "file_type" => "TRANSCRIPT",
          "file_name" => "transcript.vtt",
          "download_url" => "https://zoom.us/rec/download/transcript1",
          "status" => "completed"
        },
        {
          "id" => "chat1",
          "file_type" => "CHAT",
          "file_name" => "chat.txt",
          "download_url" => "https://zoom.us/rec/download/chat1",
          "status" => "completed"
        }
      ]
    }
  end

  after do
    FileUtils.rm_rf(download_dir) if download_dir.exist?
  end

  describe "#call with recording_data" do
    before do
      allow(client).to receive(:download_file)
        .with("https://zoom.us/rec/download/video1")
        .and_return("fake_mp4_content")
      allow(client).to receive(:download_file)
        .with("https://zoom.us/rec/download/transcript1")
        .and_return("WEBVTT\n\n00:00:00.000 --> 00:00:05.000\nHello everyone")
      allow(client).to receive(:download_file)
        .with("https://zoom.us/rec/download/chat1")
        .and_return("20:05:30 From Mihai: --- Game: Noticing ---\n20:15:00 From Mihai: --- Game: Appreciation ---")
    end

    it "downloads video, transcript, and chat files" do
      result = described_class.new(recording_data: recording_data, client: client).call

      expect(result.videos.size).to eq(1)
      expect(result.transcripts.size).to eq(1)
      expect(result.chat_files.size).to eq(1)
      expect(result.meeting_topic).to eq("CG Weekly")
    end

    it "chat file contains the chat content" do
      result = described_class.new(recording_data: recording_data, client: client).call

      expect(File.read(result.chat_files.first)).to include("Game: Noticing")
    end

    it "writes files to the download directory" do
      result = described_class.new(recording_data: recording_data, client: client).call

      expect(File.exist?(result.videos.first)).to be true
      expect(File.read(result.videos.first)).to eq("fake_mp4_content")
      expect(File.read(result.transcripts.first)).to include("WEBVTT")
    end
  end

  describe "#call with meeting_id" do
    before do
      allow(client).to receive(:get_meeting_recordings).with("meeting_abc").and_return(recording_data)
      allow(client).to receive(:download_file).and_return("content")
    end

    it "fetches recording data from Zoom API" do
      result = described_class.new(meeting_id: "meeting_abc", client: client).call

      expect(client).to have_received(:get_meeting_recordings).with("meeting_abc")
      expect(result.meeting_topic).to eq("CG Weekly")
    end
  end

  describe "#call with zip file" do
    let(:zip_recording_data) do
      {
        "topic" => "Multi-Session",
        "start_time" => "2026-04-01T20:00:00Z",
        "recording_files" => [
          {
            "id" => "zip1",
            "file_type" => "MP4",
            "file_name" => "recordings.mp4",
            "download_url" => "https://zoom.us/rec/download/zip1",
            "status" => "completed"
          }
        ]
      }
    end

    it "extracts videos from zip files" do
      zip_content = create_test_zip("session1.mp4" => "video1", "session2.mp4" => "video2", "transcript.vtt" => "WEBVTT\nHello")

      allow(client).to receive(:download_file).and_return(zip_content)

      result = described_class.new(recording_data: zip_recording_data, client: client).call

      expect(result.videos.size).to eq(2)
      expect(result.transcripts.size).to eq(1)
    end
  end

  describe "skips incomplete recordings" do
    let(:incomplete_data) do
      {
        "topic" => "Incomplete",
        "start_time" => "2026-04-01T20:00:00Z",
        "recording_files" => [
          { "id" => "v1", "file_type" => "MP4", "download_url" => "https://zoom.us/dl/1", "status" => "processing" }
        ]
      }
    end

    it "skips files with non-completed status" do
      result = described_class.new(recording_data: incomplete_data, client: client).call

      expect(result.videos).to be_empty
      expect(result.transcripts).to be_empty
    end
  end

  private

  def create_test_zip(files)
    buffer = StringIO.new
    Zip::OutputStream.write_buffer(buffer) do |zip|
      files.each do |name, content|
        zip.put_next_entry(name)
        zip.write(content)
      end
    end
    buffer.string
  end
end
