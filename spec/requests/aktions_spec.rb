require "rails_helper"

RSpec.describe "Aktions", type: :request do
  let(:user) { create(:user) }

  before do
    enable_module_for(user, :action_game)
    sign_in_as(user)
  end

  describe "GET /actions" do
    it "shows the action dashboard" do
      get actions_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Start Clock")
    end
  end

  describe "POST /aktions" do
    it "creates an aktion for the current timeslot" do
      expect {
        post aktions_path, params: { aktion: { focus: "Build the action clock" } }
      }.to change(Aktion, :count).by(1)

      aktion = Aktion.last
      expect(aktion.focus).to eq("Build the action clock")
      expect(aktion.choice_confirmed).to be true
      expect(aktion.timeslot).to eq(Aktion.current_timeslot)
      expect(response).to redirect_to(actions_root_path)
    end

    it "prevents duplicate aktions for the same timeslot" do
      create(:aktion, user: user, timeslot: Aktion.current_timeslot)

      expect {
        post aktions_path, params: { aktion: { focus: "Another focus" } }
      }.not_to change(Aktion, :count)

      expect(response).to redirect_to(actions_root_path)
    end
  end

  describe "PATCH /aktions/:id" do
    let!(:aktion) { create(:aktion, user: user) }

    it "updates review notes" do
      patch aktion_path(aktion), params: { aktion: { review_notes: "Great session", completed: true } }
      expect(aktion.reload.review_notes).to eq("Great session")
      expect(aktion.reload.completed).to be true
      expect(response).to redirect_to(actions_root_path)
    end

    it "updates break activities" do
      patch aktion_path(aktion), params: { aktion: { break_activities: { water: "true", breaths: "10" } } }
      expect(aktion.reload.break_activities).to include("water" => "true", "breaths" => "10")
    end
  end

  describe "PATCH /aktions/:id/stop" do
    let!(:aktion) { create(:aktion, user: user) }

    it "marks the aktion as stopped early" do
      patch stop_aktion_path(aktion)
      expect(aktion.reload.completed).to be false
      expect(response).to redirect_to(actions_root_path)
      follow_redirect!
      expect(response.body).to include("showed up")
    end
  end

  describe "without module enabled" do
    it "redirects to modules page" do
      other_user = create(:user)
      sign_in_as(other_user)
      get actions_root_path
      expect(response).to redirect_to(modules_path)
    end
  end
end
