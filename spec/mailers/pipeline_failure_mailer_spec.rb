require "rails_helper"

RSpec.describe PipelineFailureMailer do
  describe "#summary_failed" do
    let(:video) { create(:video, title: "CG Weekly", zoom_meeting_id: "meeting_xyz", status: "summary_failed") }
    let(:mail) { described_class.summary_failed(video) }

    it "sends to the webmaster" do
      expect(mail.to).to eq([ "webmaster@oneconnectedlife.org" ])
    end

    it "has a meaningful subject" do
      expect(mail.subject).to include("summary failed")
      expect(mail.subject).to include(video.id.to_s)
    end

    it "includes the video URL and Zoom meeting id in the body" do
      text_body = mail.body.parts.find { |p| p.content_type.include?("text/plain") }.body.decoded
      expect(text_body).to include(video.youtube_url)
      expect(text_body).to include("meeting_xyz")
      expect(text_body).to include("/videos/#{video.id}")
    end
  end
end
