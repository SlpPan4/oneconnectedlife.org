require "rails_helper"

RSpec.describe "Admin::Aktions", type: :request do
  let(:admin) { create(:user, :admin) }

  before { sign_in_as(admin) }

  describe "GET /admin/aktions" do
    it "lists all actions across users" do
      alice = create(:user, name: "Alice")
      bob = create(:user, name: "Bob")
      create(:aktion, user: alice, focus: "Alice coding", timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: bob, focus: "Bob writing", timeslot: Aktion.current_timeslot - 30.minutes)

      get admin_aktions_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Alice coding")
      expect(response.body).to include("Bob writing")
      expect(response.body).to include("Alice")
      expect(response.body).to include("Bob")
    end

    it "filters by user" do
      alice = create(:user, name: "Alice")
      bob = create(:user, name: "Bob")
      create(:aktion, user: alice, focus: "Alice task", timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: bob, focus: "Bob task", timeslot: Aktion.current_timeslot - 30.minutes)

      get admin_aktions_path(user_id: alice.id)
      expect(response.body).to include("Alice task")
      expect(response.body).not_to include("Bob task")
    end

    it "filters by date" do
      user = create(:user)
      today = Date.current
      today_timeslot = today.in_time_zone("UTC").beginning_of_day + 12.hours
      yesterday_timeslot = (today - 1.day).in_time_zone("UTC").beginning_of_day + 12.hours

      create(:aktion, user: user, focus: "Today action", timeslot: today_timeslot)
      create(:aktion, user: user, focus: "Yesterday action", timeslot: yesterday_timeslot)

      get admin_aktions_path(date: today.to_s)
      expect(response.body).to include("Today action")
      expect(response.body).not_to include("Yesterday action")
    end

    it "filters by status" do
      user = create(:user)
      create(:aktion, user: user, focus: "Finished task", completed: true, timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Abandoned task", completed: false, timeslot: Aktion.current_timeslot - 30.minutes)

      get admin_aktions_path(status: "completed")
      expect(response.body).to include("Finished task")
      expect(response.body).not_to include("Abandoned task")
    end

    it "filters by verb" do
      skip "CI failure: Verb 'Programming' collides with seeds — see #131"
      user = create(:user)
      programming = Verb.create!(name: "Programming")
      writing = Verb.create!(name: "Writing")
      create(:aktion, user: user, focus: "Code", verb: programming, timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: user, focus: "Write", verb: writing, timeslot: Aktion.current_timeslot - 30.minutes)

      get admin_aktions_path(verb: "Programming")
      expect(response.body).to include("Code")
      expect(response.body).not_to include("Write")
    end

    it "sorts by user name" do
      alice = create(:user, name: "Alice")
      zara = create(:user, name: "Zara")
      create(:aktion, user: alice, focus: "Alice task", timeslot: Aktion.current_timeslot - 1.hour)
      create(:aktion, user: zara, focus: "Zara task", timeslot: Aktion.current_timeslot - 30.minutes)

      get admin_aktions_path(sort: "user", direction: "asc")
      expect(response.body.index("Alice")).to be < response.body.index("Zara")
    end

    it "sorts by timeslot descending by default" do
      user = create(:user)
      create(:aktion, user: user, focus: "Older", timeslot: Aktion.current_timeslot - 2.hours)
      create(:aktion, user: user, focus: "Newer", timeslot: Aktion.current_timeslot - 1.hour)

      get admin_aktions_path
      expect(response.body.index("Newer")).to be < response.body.index("Older")
    end

    it "requires admin access" do
      sign_in_as(create(:user))
      get admin_aktions_path
      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /admin/aktions/:id" do
    it "shows a single action with details" do
      skip "CI failure: Verb 'Programming' collides with seeds — see #131"
      user = create(:user, name: "Alice")
      verb = Verb.create!(name: "Programming")
      aktion = create(:aktion, user: user, focus: "Build API", verb: verb, flow_score: 4, value_score: 5, timeslot: Aktion.current_timeslot - 1.hour)

      get admin_aktion_path(aktion)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Alice")
      expect(response.body).to include("Build API")
      expect(response.body).to include("Programming")
    end
  end
end
