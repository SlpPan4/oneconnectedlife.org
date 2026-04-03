require "rails_helper"

RSpec.describe YoutubeChaptersService do
  let(:video) { create(:video, :summarized) }
  let(:mock_service) { instance_double(Google::Apis::YoutubeV3::YouTubeService) }

  let(:yt_snippet) { Google::Apis::YoutubeV3::VideoSnippet.new(title: video.title, description: "Original description") }
  let(:yt_video) { Google::Apis::YoutubeV3::Video.new(snippet: yt_snippet) }
  let(:list_result) { double("ListResult", items: [ yt_video ]) }

  before do
    allow(YoutubeCredentials).to receive(:youtube_service).and_return(mock_service)
    allow(mock_service).to receive(:list_videos).and_return(list_result)
    allow(mock_service).to receive(:update_video)
  end

  describe "#call" do
    it "appends chapters to the YouTube description" do
      described_class.new(video).call

      expect(mock_service).to have_received(:update_video).with("snippet", having_attributes(
        snippet: having_attributes(description: including("0:00 Intro"))
      ))
    end

    it "preserves the existing description" do
      described_class.new(video).call

      expect(mock_service).to have_received(:update_video).with("snippet", having_attributes(
        snippet: having_attributes(description: starting_with("Original description"))
      ))
    end

    it "replaces existing chapters if description already has them" do
      yt_snippet.description = "Some text\n\n0:00 Old intro\n5:00 Old topic"

      described_class.new(video).call

      expect(mock_service).to have_received(:update_video).with("snippet", having_attributes(
        snippet: having_attributes(description: satisfying { |d|
          d.include?("0:00 Intro") && !d.include?("Old intro")
        })
      ))
    end

    it "does nothing if video has no chapters" do
      video.update!(chapters: nil)

      described_class.new(video).call

      expect(mock_service).not_to have_received(:update_video)
    end

    it "raises Error if video not found on YouTube" do
      allow(mock_service).to receive(:list_videos).and_return(double("ListResult", items: []))

      expect {
        described_class.new(video).call
      }.to raise_error(YoutubeChaptersService::Error, /not found/)
    end
  end
end
