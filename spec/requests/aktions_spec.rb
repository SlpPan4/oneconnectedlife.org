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
      expect(response.body).to include("What should I be doing?")
    end

    context "when an aktion exists for the current slot" do
      let!(:aktion) { create(:aktion, user: user, focus: "Review my code") }

      it "shows the current action instead of the commit form" do
        get actions_root_path
        expect(response.body).to include("Review my code")
        expect(response.body).to include("Stop Action")
        expect(response.body).not_to include("What should I be doing?")
      end
    end

    context "when a past aktion exists from a previous slot" do
      let!(:past_aktion) { create(:aktion, user: user, focus: "Earlier work", timeslot: Aktion.current_timeslot - 30.minutes) }

      it "shows the past action in the recent list as a clickable link" do
        get actions_root_path
        expect(response.body).to include("Earlier work")
        expect(response.body).to include(aktion_path(past_aktion))
      end
    end
  end

  describe "GET /aktions/:id" do
    context "when the aktion is in the current slot" do
      let!(:aktion) { create(:aktion, user: user, focus: "Current work") }

      it "shows the action with an editable review form" do
        get aktion_path(aktion)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Current work")
        expect(response.body).to include("Save Review")
      end
    end

    context "when the aktion is from a past slot" do
      let!(:past_aktion) { create(:aktion, user: user, focus: "Past work", timeslot: Aktion.current_timeslot - 30.minutes, flow_score: 4, value_score: 5) }

      it "shows the action read-only for non-experts" do
        get aktion_path(past_aktion)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Past work")
        expect(response.body).not_to include("Save Review")
        expect(response.body).to include("4/5")
      end

      it "shows an edit link for experts on reviewed actions" do
        create(:action_game_profile, user: user, integrity_level: "expert")
        get aktion_path(past_aktion)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Past work")
        expect(response.body).to include("Edit")
      end

      it "shows the edit form when expert clicks edit" do
        create(:action_game_profile, user: user, integrity_level: "expert")
        get aktion_path(past_aktion, edit: true)
        expect(response.body).to include("Save Review")
      end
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

    it "updates flow and value scores" do
      patch aktion_path(aktion), params: { aktion: { flow_score: 4, flow_notes: "Felt focused", value_score: 5, value_notes: "Got a lot done", completed: true } }
      aktion.reload
      expect(aktion.flow_score).to eq(4)
      expect(aktion.flow_notes).to eq("Felt focused")
      expect(aktion.value_score).to eq(5)
      expect(aktion.value_notes).to eq("Got a lot done")
      expect(aktion.completed).to be true
      expect(response).to redirect_to(actions_root_path)
    end

    it "updates break activities" do
      patch aktion_path(aktion), params: { aktion: { break_activities: { water: "true", breaths: "true" } } }
      expect(aktion.reload.break_activities).to include("water" => "true", "breaths" => "true")
    end
  end

  describe "PATCH /aktions/:id/stop" do
    let!(:aktion) { create(:aktion, user: user) }

    it "marks the aktion as stopped early" do
      patch stop_aktion_path(aktion)
      expect(aktion.reload.completed).to be false
      expect(response).to redirect_to(actions_root_path)
      follow_redirect!
      expect(response.body).to include("Action stopped")
    end
  end

  describe "GET /actions with allow_late_commit" do
    it "passes allow_late_commit true for experts" do
      create(:action_game_profile, user: user, integrity_level: "expert")
      get actions_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('data-action-clock-allow-late-commit-value="true"')
    end

    it "defaults allow_late_commit to false for non-experts" do
      get actions_root_path
      expect(response.body).to include('data-action-clock-allow-late-commit-value="false"')
    end

    it "passes allow_late_commit to the navbar clock" do
      get actions_root_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /aktions with verb" do
    it "creates an aktion with an existing verb" do
      post aktions_path, params: { aktion: { focus: "Fix the bug", verb_name: "Programming" } }
      aktion = Aktion.last
      expect(aktion.verb).to be_present
      expect(aktion.verb.name).to eq("Programming")
    end

    it "creates an aktion with a new user verb" do
      post aktions_path, params: { aktion: { focus: "Do taxes", verb_name: "Accounting" } }
      aktion = Aktion.last
      expect(aktion.verb.name).to eq("Accounting")
      expect(aktion.verb.user).to eq(user)
    end

    it "creates an aktion with a parent/child verb" do
      post aktions_path, params: { aktion: { focus: "Fix the crash", verb_name: "Programming/Debugging" } }
      aktion = Aktion.last
      expect(aktion.verb.name).to eq("Debugging")
      expect(aktion.verb.parent.name).to eq("Programming")
      expect(aktion.verb.display_name).to eq("Programming/Debugging")
    end

    it "creates an aktion without a verb" do
      post aktions_path, params: { aktion: { focus: "Quick thing" } }
      aktion = Aktion.last
      expect(aktion.verb).to be_nil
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
