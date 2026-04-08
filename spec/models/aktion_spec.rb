# == Schema Information
#
# Table name: aktions
#
#  id               :integer          not null, primary key
#  break_activities :json
#  choice_confirmed :boolean          default(FALSE), not null
#  completed        :boolean          default(FALSE), not null
#  flow_notes       :text
#  flow_score       :integer
#  focus            :string
#  timeslot         :datetime         not null
#  value_notes      :text
#  value_score      :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  action_team_id   :integer
#  google_event_id  :string
#  user_id          :integer          not null
#  verb_id          :integer
#
# Indexes
#
#  index_aktions_on_action_team_id        (action_team_id)
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#  index_aktions_on_verb_id               (verb_id)
#
# Foreign Keys
#
#  action_team_id  (action_team_id => action_teams.id)
#  user_id         (user_id => users.id)
#  verb_id         (verb_id => verbs.id)
#
require "rails_helper"

RSpec.describe Aktion, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  describe ".next_timeslot" do
    it "returns 30 minutes after current timeslot" do
      travel_to Time.zone.parse("2026-03-31 10:15:00") do
        expect(Aktion.next_timeslot).to eq(Time.zone.parse("2026-03-31 10:30:00"))
      end
    end

    it "wraps across the hour boundary" do
      travel_to Time.zone.parse("2026-03-31 10:45:00") do
        expect(Aktion.next_timeslot).to eq(Time.zone.parse("2026-03-31 11:00:00"))
      end
    end
  end

  describe ".committable_timeslot" do
    it "returns current timeslot when not in last 30 seconds" do
      travel_to Time.zone.parse("2026-03-31 10:28:00") do
        expect(Aktion.committable_timeslot).to eq(Aktion.current_timeslot)
      end
    end

    it "returns next timeslot when in last 30 seconds" do
      travel_to Time.zone.parse("2026-03-31 10:29:30") do
        expect(Aktion.committable_timeslot).to eq(Time.zone.parse("2026-03-31 10:30:00"))
      end
    end

    it "returns next timeslot at exactly 29:30" do
      travel_to Time.zone.parse("2026-03-31 10:59:30") do
        expect(Aktion.committable_timeslot).to eq(Time.zone.parse("2026-03-31 11:00:00"))
      end
    end

    it "returns current timeslot at 29:29" do
      travel_to Time.zone.parse("2026-03-31 10:29:29") do
        expect(Aktion.committable_timeslot).to eq(Aktion.current_timeslot)
      end
    end
  end

  describe ".for_active_slot" do
    let(:user) { create(:user) }

    it "returns current slot aktion when one exists" do
      aktion = create(:aktion, user: user)
      expect(Aktion.for_active_slot(user)).to eq(aktion)
    end

    it "returns nil when no aktion exists and not in last 30 seconds" do
      travel_to Time.zone.parse("2026-03-31 10:15:00") do
        expect(Aktion.for_active_slot(user)).to be_nil
      end
    end

    it "returns early-committed aktion in last 30 seconds" do
      travel_to Time.zone.parse("2026-03-31 10:29:35") do
        next_slot = Time.zone.parse("2026-03-31 10:30:00")
        aktion = create(:aktion, user: user, timeslot: next_slot)
        expect(Aktion.for_active_slot(user)).to eq(aktion)
      end
    end

    it "prefers current slot aktion over early-committed one" do
      travel_to Time.zone.parse("2026-03-31 10:29:35") do
        current = create(:aktion, user: user, timeslot: Aktion.current_timeslot)
        create(:aktion, user: user, timeslot: Aktion.next_timeslot)
        expect(Aktion.for_active_slot(user)).to eq(current)
      end
    end
  end

  describe ".todays_grid" do
    it "returns 48 timeslots for a day" do
      grid = Aktion.todays_grid("America/New_York")
      expect(grid.length).to eq(48)
    end

    it "starts at midnight and ends at 23:30 in the given timezone" do
      grid = Aktion.todays_grid("America/New_York", Date.new(2026, 4, 1))
      expect(grid.first.in_time_zone("America/New_York").strftime("%H:%M")).to eq("00:00")
      expect(grid.last.in_time_zone("America/New_York").strftime("%H:%M")).to eq("23:30")
    end

    it "has 30-minute intervals" do
      grid = Aktion.todays_grid("America/New_York")
      grid.each_cons(2) do |a, b|
        expect(b - a).to eq(30.minutes)
      end
    end
  end

  describe ".day_map" do
    let(:user) { create(:user) }

    it "returns a hash of timeslot => aktion for the day" do
      travel_to Time.zone.parse("2026-04-01 10:15:00") do
        aktion = create(:aktion, user: user, timeslot: Aktion.current_timeslot)
        map = Aktion.day_map(user, "UTC")
        expect(map[aktion.timeslot]).to eq(aktion)
      end
    end

    it "does not include aktions from other days" do
      travel_to Time.zone.parse("2026-04-01 10:15:00") do
        yesterday_slot = Aktion.current_timeslot - 1.day
        create(:aktion, user: user, timeslot: yesterday_slot)
        map = Aktion.day_map(user, "UTC")
        expect(map).to be_empty
      end
    end
  end

  describe "#combined_score" do
    it "returns sum of flow and value scores" do
      aktion = build(:aktion, flow_score: 4, value_score: 5)
      expect(aktion.combined_score).to eq(9)
    end

    it "returns nil when flow_score is missing" do
      aktion = build(:aktion, flow_score: nil, value_score: 5)
      expect(aktion.combined_score).to be_nil
    end

    it "returns nil when value_score is missing" do
      aktion = build(:aktion, flow_score: 4, value_score: nil)
      expect(aktion.combined_score).to be_nil
    end
  end

  describe "calendar sync callbacks", :aggregate_failures do
    include ActiveJob::TestHelper

    let(:connected_user) do
      u = create(:user)
      create(:google_calendar_connection, user: u)
      u
    end
    let(:unconnected_user) { create(:user) }

    it "enqueues an upsert job after creation when user has an active connection" do
      connected_user # force creation outside the expect block (avoid welcome mailer noise)
      clear_enqueued_jobs

      expect {
        create(:aktion, user: connected_user)
      }.to have_enqueued_job(SyncAktionToCalendarJob)
    end

    it "does not enqueue when user has no connection" do
      unconnected_user
      clear_enqueued_jobs

      expect {
        create(:aktion, user: unconnected_user)
      }.not_to have_enqueued_job(SyncAktionToCalendarJob)
    end

    it "does not enqueue when connection is broken" do
      user = create(:user)
      create(:google_calendar_connection, :broken, user: user)
      clear_enqueued_jobs

      expect {
        create(:aktion, user: user)
      }.not_to have_enqueued_job(SyncAktionToCalendarJob)
    end

    it "enqueues an upsert when a synced field changes" do
      aktion = create(:aktion, user: connected_user)
      clear_enqueued_jobs

      expect {
        aktion.update!(focus: "Something else")
      }.to have_enqueued_job(SyncAktionToCalendarJob).with(aktion.id, action: :upsert)
    end

    it "enqueues an upsert when only flow/value scores change (autosave path)" do
      aktion = create(:aktion, user: connected_user)
      clear_enqueued_jobs

      expect {
        aktion.update!(flow_score: 4, value_score: 5)
      }.to have_enqueued_job(SyncAktionToCalendarJob).with(aktion.id, action: :upsert)
    end

    it "does not enqueue when no synced fields change" do
      aktion = create(:aktion, user: connected_user)
      clear_enqueued_jobs

      expect {
        aktion.update!(break_activities: [ "stretch" ])
      }.not_to have_enqueued_job(SyncAktionToCalendarJob)
    end

    it "enqueues a delete after destroy when google_event_id was set" do
      aktion = create(:aktion, user: connected_user)
      aktion.update_columns(google_event_id: "evt-123")
      clear_enqueued_jobs

      expect {
        aktion.destroy
      }.to have_enqueued_job(SyncAktionToCalendarJob).with(aktion.id, action: :delete, event_id: "evt-123", user_id: connected_user.id)
    end

    it "does not enqueue a delete when google_event_id is blank" do
      aktion = create(:aktion, user: connected_user)
      clear_enqueued_jobs

      expect {
        aktion.destroy
      }.not_to have_enqueued_job(SyncAktionToCalendarJob)
    end
  end

  describe "team inference from verb" do
    let(:user) { create(:user) }
    let(:team) { create(:action_team, user: user, name: "OCL", color: "blue-500") }
    let(:tagged_verb) { Verb.create!(name: "Programming", user: user, action_team: team) }

    it "auto-fills action_team_id from the verb's team on create" do
      aktion = create(:aktion, user: user, verb: tagged_verb, action_team_id: nil)
      expect(aktion.action_team_id).to eq(team.id)
    end

    it "does not overwrite an explicit team choice" do
      other = create(:action_team, user: user, name: "Saxion", color: "amber-500")
      aktion = create(:aktion, user: user, verb: tagged_verb, action_team: other)
      expect(aktion.action_team_id).to eq(other.id)
    end

    it "leaves team blank when the verb has no team" do
      untagged = Verb.create!(name: "Writing", user: user)
      aktion = create(:aktion, user: user, verb: untagged)
      expect(aktion.action_team_id).to be_nil
    end
  end
end
