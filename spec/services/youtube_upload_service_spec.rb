require "rails_helper"

RSpec.describe YoutubeUploadService do
  describe "#call" do
    let(:file_path) { Rails.root.join("tmp", "test_video.mp4").to_s }
    let(:mock_service) { instance_double(Google::Apis::YoutubeV3::YouTubeService) }
    let(:upload_result) { double("Video", id: "abc123xyz") }

    before do
      File.write(file_path, "fake video content")
      allow(YoutubeCredentials).to receive(:youtube_service).and_return(mock_service)
      allow(mock_service).to receive(:insert_video).and_return(upload_result)
    end

    after do
      FileUtils.rm_f(file_path)
    end

    it "uploads a video and returns the youtube_id" do
      result = described_class.new(file_path, title: "Test Video").call

      expect(result).to eq("abc123xyz")
    end

    it "passes title, description, and privacy to YouTube" do
      described_class.new(file_path, title: "My Video", description: "A description", privacy: "unlisted").call

      expect(mock_service).to have_received(:insert_video).with(
        "snippet,status",
        having_attributes(
          snippet: having_attributes(title: "My Video", description: "A description"),
          status: having_attributes(privacy_status: "unlisted")
        ),
        upload_source: file_path,
        content_type: "video/mp4"
      )
    end

    it "defaults privacy to unlisted" do
      described_class.new(file_path, title: "Test").call

      expect(mock_service).to have_received(:insert_video).with(
        "snippet,status",
        having_attributes(status: having_attributes(privacy_status: "unlisted")),
        upload_source: file_path,
        content_type: "video/mp4"
      )
    end

    it "raises Error on API failure" do
      allow(mock_service).to receive(:insert_video).and_raise(Google::Apis::Error.new("quota exceeded"))

      expect {
        described_class.new(file_path, title: "Test").call
      }.to raise_error(YoutubeUploadService::Error, /quota exceeded/)
    end
  end
end
