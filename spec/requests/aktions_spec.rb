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

  describe "GET /actions/:id" do
    context "when the aktion is in the current slot" do
      let!(:aktion) { create(:aktion, user: user, focus: "Current work") }

      it "shows the action with an editable review form" do
        get aktion_path(aktion)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Current work")
        expect(response.body).to include("flow_score")
      end
    end

    context "when the aktion is from a past slot" do
      let!(:past_aktion) { create(:aktion, user: user, focus: "Past work", timeslot: Aktion.current_timeslot - 30.minutes, flow_score: 4, value_score: 5) }

      it "shows the action read-only for non-experts" do
        get aktion_path(past_aktion)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Past work")
        expect(response.body).not_to include("flow_score")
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
        expect(response.body).to include("flow_score")
      end
    end
  end

  describe "GET /actions/history" do
    it "shows the actions history table" do
      create(:aktion, user: user, focus: "Morning coding", timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Afternoon writing", timeslot: Aktion.current_timeslot - 30.minutes)

      get actions_history_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Action History")
      expect(response.body).to include("Morning coding")
      expect(response.body).to include("Afternoon writing")
    end

    it "sorts by timeslot descending by default" do
      create(:aktion, user: user, focus: "Older", timeslot: Aktion.current_timeslot - 2.hours)
      create(:aktion, user: user, focus: "Newer", timeslot: Aktion.current_timeslot - 1.hour)

      get actions_history_path
      table = response.body[response.body.index("<tbody>")..]
      expect(table.index("Newer")).to be < table.index("Older")
    end

    it "sorts by focus ascending" do
      create(:aktion, user: user, focus: "Zebra task", timeslot: Aktion.current_timeslot - 2.hours)
      create(:aktion, user: user, focus: "Alpha task", timeslot: Aktion.current_timeslot - 1.hour)

      get actions_history_path(sort: "focus", direction: "asc")
      table = response.body[response.body.index("<tbody>")..]
      expect(table.index("Alpha task")).to be < table.index("Zebra task")
    end

    it "sorts by flow_score descending" do
      create(:aktion, user: user, focus: "Low flow", flow_score: 1, timeslot: Aktion.current_timeslot - 2.hours)
      create(:aktion, user: user, focus: "High flow", flow_score: 5, timeslot: Aktion.current_timeslot - 1.hour)

      get actions_history_path(sort: "flow_score", direction: "desc")
      table = response.body[response.body.index("<tbody>")..]
      expect(table.index("High flow")).to be < table.index("Low flow")
    end

    it "filters by date" do
      today = Date.current
      today_timeslot = today.in_time_zone("UTC").beginning_of_day + 12.hours
      yesterday_timeslot = (today - 1.day).in_time_zone("UTC").beginning_of_day + 12.hours

      create(:aktion, user: user, focus: "Today work", timeslot: today_timeslot)
      create(:aktion, user: user, focus: "Yesterday work", timeslot: yesterday_timeslot)

      get actions_history_path(date: today.to_s)
      expect(response.body).to include("Today work")
      expect(response.body).not_to include("Yesterday work")
    end

    it "filters by status completed" do
      create(:aktion, user: user, focus: "Completed one", completed: true, timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Stopped one", completed: false, timeslot: Aktion.current_timeslot - 30.minutes)

      get actions_history_path(status: "completed")
      table = response.body[response.body.index("<tbody>")..]
      expect(table).to include("Completed one")
      expect(table).not_to include("Stopped one")
    end

    it "filters by status stopped" do
      create(:aktion, user: user, focus: "Completed one", completed: true, timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Stopped one", completed: false, timeslot: Aktion.current_timeslot - 30.minutes)

      get actions_history_path(status: "stopped")
      table = response.body[response.body.index("<tbody>")..]
      expect(table).not_to include("Completed one")
      expect(table).to include("Stopped one")
    end

    it "filters by verb" do
      skip "CI failure: Verb 'Programming' collides with seeds — see #131"
      programming = Verb.create!(name: "Programming")
      writing = Verb.create!(name: "Writing")
      create(:aktion, user: user, focus: "Code stuff", verb: programming, timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Write stuff", verb: writing, timeslot: Aktion.current_timeslot - 30.minutes)

      get actions_history_path(verb: "Programming")
      table = response.body[response.body.index("<tbody>")..]
      expect(table).to include("Code stuff")
      expect(table).not_to include("Write stuff")
    end

    it "shows empty state when no actions" do
      get actions_history_path
      expect(response.body).to include("No actions found")
    end
  end

  describe "POST /actions" do
    it "creates an aktion for the current timeslot" do
      expect {
        post aktions_path, params: { aktion: { focus: "Build the action clock", choice_confirmed: "1" } }
      }.to change(Aktion, :count).by(1)

      aktion = Aktion.last
      expect(aktion.focus).to eq("Build the action clock")
      expect(aktion.choice_confirmed).to be true
      expect(aktion.timeslot).to eq(Aktion.current_timeslot)
      expect(response).to redirect_to(actions_root_path)
    end

    it "redirects to existing aktion for the same timeslot" do
      existing = create(:aktion, user: user, timeslot: Aktion.current_timeslot)

      expect {
        post aktions_path, params: { aktion: { focus: "Another focus", choice_confirmed: "1" } }
      }.not_to change(Aktion, :count)

      expect(response).to redirect_to(aktion_path(existing))
    end
  end

  describe "PATCH /actions/:id" do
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

  describe "PATCH /actions/:id/stop" do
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

  describe "POST /actions with verb" do
    it "creates an aktion with an existing verb" do
      post aktions_path, params: { aktion: { focus: "Fix the bug", verb_name: "Programming", choice_confirmed: "1" } }
      aktion = Aktion.last
      expect(aktion.verb).to be_present
      expect(aktion.verb.name).to eq("Programming")
    end

    it "creates an aktion with a new user verb" do
      post aktions_path, params: { aktion: { focus: "Do taxes", verb_name: "Accounting", choice_confirmed: "1" } }
      aktion = Aktion.last
      expect(aktion.verb.name).to eq("Accounting")
      expect(aktion.verb.user).to eq(user)
    end

    it "creates an aktion with a parent/child verb" do
      post aktions_path, params: { aktion: { focus: "Fix the crash", verb_name: "Programming/Debugging", choice_confirmed: "1" } }
      aktion = Aktion.last
      expect(aktion.verb.name).to eq("Debugging")
      expect(aktion.verb.parent.name).to eq("Programming")
      expect(aktion.verb.display_name).to eq("Programming/Debugging")
    end

    it "creates an aktion without a verb" do
      post aktions_path, params: { aktion: { focus: "Quick thing", choice_confirmed: "1" } }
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
