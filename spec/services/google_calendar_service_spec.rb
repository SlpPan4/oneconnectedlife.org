require "rails_helper"

RSpec.describe GoogleCalendarService do
  let(:google_service) { instance_double(Google::Apis::CalendarV3::CalendarService) }
  let(:credentials) { instance_double(Google::Auth::UserRefreshCredentials) }
  let(:service) { described_class.new }

  before do
    allow(Google::Apis::CalendarV3::CalendarService).to receive(:new).and_return(google_service)
    allow(google_service).to receive(:authorization=)
    allow(Google::Auth::UserRefreshCredentials).to receive(:new).and_return(credentials)
  end

  def calendar_entry(summary:, id:)
    double("CalendarListEntry", summary: summary, id: id)
  end

  def calendar_list(*entries)
    double("CalendarList", items: entries)
  end

  describe "#find_or_create_actions_calendar_id" do
    it "finds an existing 'Actions' calendar" do
      cal = calendar_entry(summary: "Actions", id: "actions-cal-id")
      allow(google_service).to receive(:list_calendar_lists).and_return(calendar_list(cal))

      result = service.send(:find_or_create_actions_calendar_id)
      expect(result).to eq("actions-cal-id")
    end

    it "finds an existing 'Actions by ...' calendar for backwards compatibility" do
      cal = calendar_entry(summary: "Actions by foo@gmail.com", id: "legacy-cal-id")
      allow(google_service).to receive(:list_calendar_lists).and_return(calendar_list(cal))

      result = service.send(:find_or_create_actions_calendar_id)
      expect(result).to eq("legacy-cal-id")
    end

    it "prefers 'Actions' over 'Actions by ...' when both exist" do
      actions_cal = calendar_entry(summary: "Actions", id: "exact-id")
      legacy_cal = calendar_entry(summary: "Actions by foo@gmail.com", id: "legacy-id")
      allow(google_service).to receive(:list_calendar_lists).and_return(calendar_list(actions_cal, legacy_cal))

      result = service.send(:find_or_create_actions_calendar_id)
      expect(result).to eq("exact-id")
    end

    it "auto-creates an 'Actions' calendar when none exists" do
      created_cal = double("Calendar", id: "new-cal-id")
      allow(google_service).to receive_messages(list_calendar_lists: calendar_list, insert_calendar: created_cal)

      result = service.send(:find_or_create_actions_calendar_id)

      expect(result).to eq("new-cal-id")
      expect(google_service).to have_received(:insert_calendar) do |cal|
        expect(cal.summary).to eq("Actions")
      end
    end
  end

  describe "#create_event" do
    let(:aktion) do
      build(:aktion, timeslot: Time.zone.parse("2026-04-01 10:00:00"), focus: "Write tests",
                      flow_score: 4, value_score: 5, flow_notes: "good", value_notes: "productive")
    end

    it "auto-creates calendar if needed then creates the event" do
      created_cal = double("Calendar", id: "new-cal-id")
      created_event = double("Event", id: "event-id")
      allow(google_service).to receive_messages(list_calendar_lists: calendar_list, insert_calendar: created_cal, insert_event: created_event)

      result = service.create_event(aktion, timezone: "Europe/Amsterdam")

      expect(google_service).to have_received(:insert_calendar)
      expect(google_service).to have_received(:insert_event).with("new-cal-id", anything)
      expect(result.id).to eq("event-id")
    end
  end

  describe "#delete_event" do
    it "deletes the event from the actions calendar" do
      cal = calendar_entry(summary: "Actions", id: "actions-cal-id")
      allow(google_service).to receive(:list_calendar_lists).and_return(calendar_list(cal))
      allow(google_service).to receive(:delete_event)

      service.delete_event("event-id")

      expect(google_service).to have_received(:delete_event).with("actions-cal-id", "event-id")
    end
  end
end
