require "rails_helper"

RSpec.describe "Videos" do
  describe "GET /videos/:id" do
    it "shows the transcript section when transcript is present" do
      video = create(:video, :with_transcript)

      get video_path(video)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Transcript")
      expect(response.body).to include("T-group facilitation")
    end

    it "does not show transcript section when transcript is absent" do
      video = create(:video)

      get video_path(video)

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Transcript")
    end
  end

  describe "GET /videos" do
    it "searches by transcript content" do
      create(:video, title: "Meeting 1", transcript: "We discussed T-group facilitation today")
      create(:video, title: "Meeting 2", transcript: "This was about promises")

      get videos_path(q: "T-group")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Meeting 1")
      expect(response.body).not_to include("Meeting 2")
    end

    it "searches by title" do
      create(:video, title: "T-group Session", transcript: "Some content")
      create(:video, title: "Promise Review", transcript: "Other content")

      get videos_path(q: "T-group")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("T-group Session")
      expect(response.body).not_to include("Promise Review")
    end
  end
end
