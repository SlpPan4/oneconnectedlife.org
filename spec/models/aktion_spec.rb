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
#  user_id          :integer          not null
#  verb_id          :integer
#
# Indexes
#
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#  index_aktions_on_verb_id               (verb_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#  verb_id  (verb_id => verbs.id)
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
end
