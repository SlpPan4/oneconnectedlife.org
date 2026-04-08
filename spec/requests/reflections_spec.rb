require "rails_helper"

RSpec.describe "Reflections", type: :request do
  let(:user) { create(:user) }
  let!(:participant) { create(:participant, user: user) }

  before { sign_in_as(user) }

  describe "GET /reflections/new" do
    it "renders the standalone reflection form" do
      get new_reflection_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Reflect")
    end

    it "renders for an event session via reflectable params" do
      session = create(:event_session)
      get new_reflection_path(reflectable_type: "EventSession", reflectable_id: session.id)
      expect(response).to have_http_status(:ok)
    end

    it "renders for a legacy event_session_id param" do
      session = create(:event_session)
      get new_reflection_path(event_session_id: session.id)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /reflections" do
    context "without a reflectable" do
      it "creates a standalone reflection" do
        expect {
          post reflections_path, params: { reflection: { content: "Learning." } }
        }.to change(Reflection, :count).by(1)
        expect(Reflection.last.user).to eq(user)
        expect(Reflection.last.reflectable).to be_nil
      end

      it "re-renders on validation error" do
        post reflections_path, params: { reflection: { content: "" } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "on an EventSession" do
      let(:session) { create(:event_session) }

      it "creates and redirects to cgames dashboard" do
        post reflections_path, params: {
          reflection: { content: "Big shift.", reflectable_type: "EventSession", reflectable_id: session.id }
        }
        expect(Reflection.last.reflectable).to eq(session)
        expect(response).to redirect_to(cg_dashboard_path)
      end

      it "supports legacy event_session_id param" do
        post reflections_path, params: {
          reflection: { content: "Big shift.", event_session_id: session.id }
        }
        expect(Reflection.last.reflectable).to eq(session)
      end
    end

    context "on a GamePlay" do
      let(:game_play) { create(:game_play, participant: participant) }

      it "creates and redirects to cgames dashboard" do
        post reflections_path, params: {
          reflection: { content: "Played the mirror.", reflectable_type: "GamePlay", reflectable_id: game_play.id }
        }
        expect(Reflection.last.reflectable).to eq(game_play)
        expect(response).to redirect_to(cg_dashboard_path)
      end

      it "rejects when game_play does not belong to current user" do
        other_gp = create(:game_play)
        post reflections_path, params: {
          reflection: { content: "Nope.", reflectable_type: "GamePlay", reflectable_id: other_gp.id }
        }
        expect(response).to have_http_status(:not_found).or have_http_status(:forbidden)
      end
    end

    context "on a Video" do
      let(:video) { create(:video) }

      it "creates and redirects to the video" do
        post reflections_path, params: {
          reflection: { content: "Loved it.", reflectable_type: "Video", reflectable_id: video.id }
        }
        expect(Reflection.last.reflectable).to eq(video)
        expect(response).to redirect_to(video_path(video))
      end

      it "works for a user with no Participant record" do
        user.participant.destroy
        post reflections_path, params: {
          reflection: { content: "From a non-participant.", reflectable_type: "Video", reflectable_id: video.id }
        }
        expect(Reflection.last.reflectable).to eq(video)
        expect(Reflection.last.user).to eq(user)
        expect(Reflection.last.participant).to be_nil
      end
    end

    context "on a WelcomeCheckIn" do
      let(:check_in) { create(:welcome_check_in, user: user) }

      it "creates and redirects to the check-in" do
        post reflections_path, params: {
          reflection: { content: "Welcoming this.", reflectable_type: "WelcomeCheckIn", reflectable_id: check_in.id }
        }
        expect(Reflection.last.reflectable).to eq(check_in)
      end

      it "rejects when check-in belongs to another user" do
        other_check_in = create(:welcome_check_in, user: create(:user))
        post reflections_path, params: {
          reflection: { content: "Nope.", reflectable_type: "WelcomeCheckIn", reflectable_id: other_check_in.id }
        }
        expect(response).to have_http_status(:not_found).or have_http_status(:forbidden)
      end
    end

    context "with a bogus reflectable_type" do
      it "404s" do
        post reflections_path, params: {
          reflection: { content: "x", reflectable_type: "User", reflectable_id: user.id }
        }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
