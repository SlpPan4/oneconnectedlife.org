require "rails_helper"

RSpec.describe ZoomClient do
  let(:client) { described_class.new }

  let(:token_response) do
    { access_token: "test_token", expires_in: 3600, token_type: "bearer" }.to_json
  end

  before do
    ENV["ZOOM_ACCOUNT_ID"] ||= "test_account"
    ENV["ZOOM_CLIENT_ID"] ||= "test_client"
    ENV["ZOOM_CLIENT_SECRET"] ||= "test_secret"

    stub_request(:post, "https://zoom.us/oauth/token")
      .to_return(status: 200, body: token_response, headers: { "Content-Type" => "application/json" })
  end

  describe "#access_token" do
    it "fetches an access token using server-to-server OAuth" do
      expect(client.access_token).to eq("test_token")

      expect(WebMock).to have_requested(:post, "https://zoom.us/oauth/token")
        .with(body: hash_including("grant_type" => "account_credentials"))
    end

    it "caches the token on subsequent calls" do
      client.access_token
      client.access_token

      expect(WebMock).to have_requested(:post, "https://zoom.us/oauth/token").once
    end

    it "raises AuthenticationError on failure" do
      stub_request(:post, "https://zoom.us/oauth/token")
        .to_return(status: 401, body: '{"error":"invalid_client"}')

      expect { described_class.new.access_token }.to raise_error(ZoomClient::AuthenticationError)
    end
  end

  describe "#list_recordings" do
    let(:recordings_response) do
      { meetings: [ { id: "123", topic: "Team Meeting" } ] }.to_json
    end

    before do
      stub_request(:get, %r{api\.zoom\.us/v2/users/me/recordings})
        .to_return(status: 200, body: recordings_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns recordings for the date range" do
      result = client.list_recordings(from: Date.new(2026, 4, 1), to: Date.new(2026, 4, 3))

      expect(result["meetings"]).to be_an(Array)
      expect(result["meetings"].first["topic"]).to eq("Team Meeting")
    end
  end

  describe "#get_meeting_recordings" do
    let(:meeting_response) do
      {
        topic: "CG Session",
        start_time: "2026-04-01T20:00:00Z",
        recording_files: [
          { id: "file1", file_type: "MP4", download_url: "https://zoom.us/rec/download/abc", status: "completed" }
        ]
      }.to_json
    end

    before do
      stub_request(:get, "https://api.zoom.us/v2/meetings/123/recordings")
        .to_return(status: 200, body: meeting_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns recording data for a meeting" do
      result = client.get_meeting_recordings("123")

      expect(result["topic"]).to eq("CG Session")
      expect(result["recording_files"].first["file_type"]).to eq("MP4")
    end
  end

  describe "#download_file" do
    it "downloads file content" do
      stub_request(:get, %r{zoom\.us/rec/download/abc\?access_token=test_token})
        .to_return(status: 200, body: "video_content")

      content = client.download_file("https://zoom.us/rec/download/abc")
      expect(content).to eq("video_content")
    end

    it "follows redirects" do
      stub_request(:get, %r{zoom\.us/rec/download/abc})
        .to_return(status: 302, headers: { "Location" => "https://cdn.zoom.us/actual-file" })
      stub_request(:get, %r{cdn\.zoom\.us/actual-file})
        .to_return(status: 200, body: "redirected_content")

      content = client.download_file("https://zoom.us/rec/download/abc")
      expect(content).to eq("redirected_content")
    end
  end
end
