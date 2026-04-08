require "rails_helper"

RSpec.describe "Videos", type: :request do
  let(:user) { create(:user) }
  let(:admin) { create(:user, :admin) }
  let(:participant) { create(:participant, user: user) }
  let(:video) { create(:video) }
  let!(:link) { VideoParticipant.create!(video: video, participant: participant, role: "guest") }

  describe "GET /videos (access control)" do
    it "redirects unauthenticated users to login" do
      get videos_path
      expect(response).to redirect_to(new_session_path)
    end

    it "shows only videos the user participates in" do
      other_video = create(:video, title: "Someone Else's Video")
      sign_in_as(user)

      get videos_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(video.title)
      expect(response.body).not_to include(other_video.title)
    end

    it "shows all videos for admins" do
      other_video = create(:video, title: "Admin Visible Video")
      sign_in_as(admin)

      get videos_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(video.title)
      expect(response.body).to include(other_video.title)
    end

    it "shows empty list for user with no participant record" do
      user_without_participant = create(:user)
      sign_in_as(user_without_participant)

      get videos_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("No videos found")
    end

    it "shows videos uploaded by the current user" do
      uploader = create(:user)
      uploaded_video = create(:video, title: "My Upload", uploader: uploader)
      sign_in_as(uploader)

      get videos_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("My Upload")
    end
  end

  describe "GET /videos (search)" do
    before { sign_in_as(admin) }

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

  describe "GET /videos/:id" do
    it "redirects unauthenticated users to login" do
      get video_path(video)
      expect(response).to redirect_to(new_session_path)
    end

    it "allows participants to view their video" do
      sign_in_as(user)
      get video_path(video)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(video.title)
    end

    it "returns 404 for non-participants" do
      other_user = create(:user)
      sign_in_as(other_user)

      get video_path(video)
      expect(response).to have_http_status(:not_found)
    end

    it "allows admins to view any video" do
      sign_in_as(admin)
      get video_path(video)
      expect(response).to have_http_status(:ok)
    end

    it "allows uploaders to view their video" do
      uploader = create(:user)
      uploaded_video = create(:video, uploader: uploader)
      sign_in_as(uploader)

      get video_path(uploaded_video)
      expect(response).to have_http_status(:ok)
    end

    it "shows the reflections section to authenticated viewers" do
      sign_in_as(user)
      get video_path(video)
      expect(response.body).to include("Reflections")
      expect(response.body).to include("What landed for you?")
    end

    it "renders existing reflections on the video" do
      create(:reflection, user: user, reflectable: video, content: "I felt seen.")
      sign_in_as(user)
      get video_path(video)
      expect(response.body).to include("I felt seen.")
    end

    it "shows the transcript section when transcript is present" do
      video.update!(transcript: "[0:00] Hello everyone.\n[0:15] T-group facilitation.")
      sign_in_as(user)

      get video_path(video)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Transcript")
      expect(response.body).to include("T-group facilitation")
    end

    it "does not show transcript section when transcript is absent" do
      sign_in_as(user)

      get video_path(video)
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Transcript")
    end
  end
end
