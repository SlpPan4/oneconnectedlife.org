require "rails_helper"

RSpec.describe "ActionTeams", type: :request do
  let(:user) { create(:user) }

  before do
    enable_module_for(user, :action_game)
    sign_in_as(user)
  end

  describe "GET /actions/teams" do
    it "renders the team management page" do
      create(:action_team, user: user, name: "OCL", color: "blue-500")
      get action_teams_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("OCL")
    end
  end

  describe "POST /actions/teams" do
    it "creates a team" do
      expect {
        post action_teams_path, params: { action_team: { name: "Saxion", color: "amber-500" } }
      }.to change { user.action_teams.count }.by(1)
      expect(response).to redirect_to(action_teams_path)
    end

    it "rejects invalid colors" do
      expect {
        post action_teams_path, params: { action_team: { name: "X", color: "not-a-color" } }
      }.not_to change { user.action_teams.count }
    end
  end

  describe "PATCH /actions/teams/:id" do
    let!(:team) { create(:action_team, user: user, name: "OCL", color: "blue-500") }
    let!(:verb) { Verb.create!(name: "Programming", user: user) }

    it "assigns selected verbs to the team" do
      patch action_team_path(team), params: { action_team: { name: "OCL", color: "blue-500", verb_ids: [ verb.id.to_s ] } }
      expect(verb.reload.action_team_id).to eq(team.id)
    end

    it "detaches verbs that are no longer selected" do
      verb.update!(action_team: team)
      patch action_team_path(team), params: { action_team: { name: "OCL", color: "blue-500", verb_ids: [ "" ] } }
      expect(verb.reload.action_team_id).to be_nil
    end
  end

  describe "POST /actions/teams/:id/retag" do
    let!(:team) { create(:action_team, user: user, name: "OCL", color: "blue-500") }
    let!(:verb) { Verb.create!(name: "Programming", user: user, action_team: team) }
    let!(:aktion) do
      a = create(:aktion, user: user, verb: verb, timeslot: 2.hours.ago.beginning_of_hour)
      a.update_columns(action_team_id: nil) # bypass inference for setup
      a
    end

    it "retags past aktions and redirects" do
      post retag_action_team_path(team)
      expect(aktion.reload.action_team_id).to eq(team.id)
      expect(response).to redirect_to(action_teams_path)
    end
  end

  describe "DELETE /actions/teams/:id" do
    let!(:team) { create(:action_team, user: user, name: "OCL", color: "blue-500") }

    it "removes the team" do
      expect {
        delete action_team_path(team)
      }.to change { user.action_teams.count }.by(-1)
    end
  end
end
