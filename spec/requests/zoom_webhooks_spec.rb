require "rails_helper"

RSpec.describe "Zoom Webhooks" do
  let(:webhook_secret) { "test_webhook_secret" }
  let(:webhook_url) { "/webhooks/zoom" }

  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("ZOOM_WEBHOOK_SECRET_TOKEN").and_return(webhook_secret)
  end

  describe "URL validation challenge" do
    it "responds with the encrypted token" do
      plain_token = "test_plain_token"
      expected_encrypted = OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, plain_token)

      post webhook_url, params: {
        event: "endpoint.url_validation",
        payload: { plainToken: plain_token }
      }, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["plainToken"]).to eq(plain_token)
      expect(body["encryptedToken"]).to eq(expected_encrypted)
    end
  end

  describe "recording.completed event" do
    let(:payload) do
      {
        event: "recording.completed",
        payload: {
          object: {
            id: "123456789",
            topic: "CG Weekly",
            start_time: "2026-04-01T20:00:00Z",
            recording_files: [
              {
                id: "file1",
                file_type: "MP4",
                download_url: "https://zoom.us/rec/download/abc",
                status: "completed"
              }
            ]
          }
        }
      }
    end

    it "enqueues ZoomToYoutubeJob with valid signature" do
      timestamp = Time.current.to_i.to_s
      body_json = payload.to_json
      message = "v0:#{timestamp}:#{body_json}"
      signature = "v0=" + OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, message)

      expect {
        post webhook_url,
          params: body_json,
          headers: {
            "Content-Type" => "application/json",
            "x-zm-request-timestamp" => timestamp,
            "x-zm-signature" => signature
          }
      }.to have_enqueued_job(ZoomToYoutubeJob)

      expect(response).to have_http_status(:ok)
    end

    it "rejects requests with invalid signature" do
      post webhook_url,
        params: payload.to_json,
        headers: {
          "Content-Type" => "application/json",
          "x-zm-request-timestamp" => Time.current.to_i.to_s,
          "x-zm-signature" => "v0=invalid_signature"
        }

      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects requests with missing signature headers" do
      post webhook_url, params: payload.to_json, headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "recording.transcript_completed event" do
    let!(:video) { create(:video, zoom_meeting_id: "meeting_xyz", status: "awaiting_transcript") }

    let(:payload) do
      {
        event: "recording.transcript_completed",
        payload: {
          object: {
            id: "meeting_xyz",
            topic: "CG Weekly",
            recording_files: []
          }
        }
      }
    end

    def post_signed(payload)
      timestamp = Time.current.to_i.to_s
      body_json = payload.to_json
      message = "v0:#{timestamp}:#{body_json}"
      signature = "v0=" + OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, message)

      post webhook_url,
        params: body_json,
        headers: {
          "Content-Type" => "application/json",
          "x-zm-request-timestamp" => timestamp,
          "x-zm-signature" => signature
        }
    end

    it "enqueues RefreshVideoTranscriptJob for the matching video" do
      expect {
        post_signed(payload)
      }.to have_enqueued_job(RefreshVideoTranscriptJob).with(video, attempt: 1)

      expect(response).to have_http_status(:ok)
    end

    it "is a no-op when no matching video exists" do
      payload[:payload][:object][:id] = "unknown_meeting"

      expect {
        post_signed(payload)
      }.not_to have_enqueued_job(RefreshVideoTranscriptJob)

      expect(response).to have_http_status(:ok)
    end

    it "is a no-op when the matching video already has a transcript" do
      video.update!(transcript: "[0:00] already here", status: "published")

      expect {
        post_signed(payload)
      }.not_to have_enqueued_job(RefreshVideoTranscriptJob)
    end
  end
end
