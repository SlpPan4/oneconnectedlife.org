# == Schema Information
#
# Table name: events
#
#  id                      :integer          not null, primary key
#  description             :text
#  event_type              :string           default("standalone")
#  hipsy_event_slug        :string
#  image_url               :string
#  location                :string
#  module_key              :string           default("connection_games"), not null
#  status                  :string           default("draft")
#  timezone                :string
#  title                   :string           not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  ticket_tailor_series_id :string
#
require "rails_helper"

RSpec.describe Event, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:module_key) }
  end

  describe "associations" do
    it { is_expected.to have_many(:event_sessions).dependent(:destroy) }
  end

  describe "scopes" do
    let!(:published) { create(:event, status: "published") }
    let!(:draft) { create(:event, :draft) }
    let!(:cg_event) { create(:event, module_key: "connection_games") }
    let!(:poetry_event) { create(:event, module_key: "authentic_poetry") }

    describe ".published" do
      it "returns published events" do
        expect(Event.published).to include(published)
        expect(Event.published).not_to include(draft)
      end
    end

    describe ".draft" do
      it "returns draft events" do
        expect(Event.draft).to include(draft)
        expect(Event.draft).not_to include(published)
      end
    end

    describe ".for_module" do
      it "filters by module_key" do
        expect(Event.for_module(:connection_games)).to include(cg_event)
        expect(Event.for_module(:connection_games)).not_to include(poetry_event)
      end
    end

    describe ".upcoming" do
      let!(:event_with_future) { create(:event, :with_sessions) }
      let!(:event_with_past) do
        e = create(:event)
        create(:event_session, :past, event: e)
        e
      end

      it "returns events with future sessions" do
        expect(Event.upcoming).to include(event_with_future)
      end
    end
  end

  describe "#on_ticket_tailor?" do
    it "returns true when ticket_tailor_series_id is present" do
      expect(build(:event, :with_ticket_tailor)).to be_on_ticket_tailor
    end

    it "returns false when ticket_tailor_series_id is blank" do
      expect(build(:event)).not_to be_on_ticket_tailor
    end
  end

  describe "#on_hipsy?" do
    it "returns true when hipsy_event_slug is present" do
      expect(build(:event, :with_hipsy)).to be_on_hipsy
    end

    it "returns false when hipsy_event_slug is blank" do
      expect(build(:event)).not_to be_on_hipsy
    end
  end

  describe "#next_session" do
    it "returns the nearest future session" do
      event = create(:event)
      create(:event_session, :past, event: event)
      future = create(:event_session, event: event, starts_at: 5.days.from_now)
      create(:event_session, event: event, starts_at: 10.days.from_now)

      expect(event.next_session).to eq(future)
    end
  end

  describe "#branded_title" do
    it "includes 'by One Connected Life'" do
      event = build(:event, title: "Games Night")
      expect(event.branded_title).to eq("Games Night by One Connected Life")
    end
  end

  describe "#module_name" do
    it "returns the module display name" do
      event = build(:event, module_key: "connection_games")
      expect(event.module_name).to eq("Connection Games")
    end
  end
end
