# == Schema Information
#
# Table name: event_sessions
#
#  id                     :integer          not null, primary key
#  ends_at                :datetime
#  location               :string
#  starts_at              :datetime         not null
#  status                 :string           default("scheduled")
#  title                  :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  event_id               :integer          not null
#  hipsy_event_id         :string
#  ticket_tailor_event_id :string
#
# Indexes
#
#  index_event_sessions_on_event_id  (event_id)
#
# Foreign Keys
#
#  event_id  (event_id => events.id)
#
require "rails_helper"

RSpec.describe EventSession, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:starts_at) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:event) }
  end

  describe "scopes" do
    let(:event) { create(:event) }
    let!(:future) { create(:event_session, event: event, starts_at: 3.days.from_now) }
    let!(:past) { create(:event_session, :past, event: event) }

    describe ".upcoming" do
      it "returns future sessions ordered by starts_at" do
        expect(EventSession.upcoming).to include(future)
        expect(EventSession.upcoming).not_to include(past)
      end
    end

    describe ".past" do
      it "returns past sessions" do
        expect(EventSession.past).to include(past)
        expect(EventSession.past).not_to include(future)
      end
    end
  end

  describe "#display_title" do
    it "returns session title when present" do
      session = build(:event_session, title: "Week 3: Trust Games")
      expect(session.display_title).to eq("Week 3: Trust Games")
    end

    it "falls back to event title" do
      event = build(:event, title: "Tuesday Zoom Games")
      session = build(:event_session, event: event, title: nil)
      expect(session.display_title).to eq("Tuesday Zoom Games")
    end
  end

  describe "#display_location" do
    it "returns session location when present" do
      session = build(:event_session, location: "Rotterdam")
      expect(session.display_location).to eq("Rotterdam")
    end

    it "falls back to event location" do
      event = build(:event, location: "Amsterdam")
      session = build(:event_session, event: event, location: nil)
      expect(session.display_location).to eq("Amsterdam")
    end
  end

  describe "#on_ticket_tailor?" do
    it "returns true when ticket_tailor_event_id is present" do
      expect(build(:event_session, :with_ticket_tailor)).to be_on_ticket_tailor
    end
  end

  describe "#on_hipsy?" do
    it "returns true when hipsy_event_id is present" do
      expect(build(:event_session, :with_hipsy)).to be_on_hipsy
    end
  end
end
