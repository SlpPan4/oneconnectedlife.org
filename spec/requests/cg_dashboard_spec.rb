require "rails_helper"

RSpec.describe "CG Dashboard", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /cgames/dashboard" do
    it "renders the dashboard" do
      get cg_dashboard_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Connection Games")
    end

    it "shows participant data when available" do
      participant = create(:participant, user: user, working_on: "Being more vulnerable")
      get cg_dashboard_path
      expect(response.body).to include("Being more vulnerable")
    end

    it "shows coach name when assigned" do
      coach = create(:user, name: "Adriel")
      user.update!(coach: coach)
      get cg_dashboard_path
      expect(response.body).to include("Adriel")
    end

    it "shows per-game reflect links for games played in attended events" do
      participant = create(:participant, user: user)
      session = create(:event_session)
      create(:attendance, participant: participant, event_session: session, attended: true)
      game = create(:connection_game, name: "Mirror Game")
      gp = create(:game_play, participant: participant, connection_game: game, event_session: session)
      get cg_dashboard_path
      expect(response.body).to include("Mirror Game")
      expect(response.body).to match(%r{reflectable_type=GamePlay.*reflectable_id=#{gp.id}|reflectable_id=#{gp.id}.*reflectable_type=GamePlay})
    end

    it "shows reflectable_label on existing reflections" do
      participant = create(:participant, user: user)
      video = create(:video, title: "Hello Video")
      create(:reflection, user: user, reflectable: video, content: "Loved it")
      get cg_dashboard_path
      expect(response.body).to include("Hello Video")
      expect(response.body).to include("Loved it")
    end
  end
end
