require "rails_helper"

RSpec.describe SyncAktionToCalendarJob do
  let(:admin) { create(:user, :admin, timezone: "America/Los_Angeles") }
  let(:non_admin) { create(:user, timezone: "America/Los_Angeles") }
  let(:calendar_service) { instance_double(GoogleCalendarService) }

  before do
    allow(GoogleCalendarService).to receive(:new).and_return(calendar_service)
  end

  describe "upsert" do
    it "creates a new event and stores the returned id when none exists" do
      aktion = create(:aktion, user: admin, google_event_id: nil)
      created_event = double("Event", id: "evt-123")
      allow(calendar_service).to receive(:create_event).and_return(created_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).to have_received(:create_event).with(an_instance_of(Aktion), timezone: "America/Los_Angeles")
      expect(aktion.reload.google_event_id).to eq("evt-123")
    end

    it "updates the existing event when google_event_id is set" do
      aktion = create(:aktion, user: admin, google_event_id: "evt-existing")
      allow(calendar_service).to receive(:update_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).to have_received(:update_event).with("evt-existing", an_instance_of(Aktion), timezone: "America/Los_Angeles")
    end

    it "recreates the event if Google returns 404 on update" do
      aktion = create(:aktion, user: admin, google_event_id: "evt-stale")
      err = Google::Apis::ClientError.new("not found", status_code: 404)
      created_event = double("Event", id: "evt-new")
      allow(calendar_service).to receive(:update_event).and_raise(err)
      allow(calendar_service).to receive(:create_event).and_return(created_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(aktion.reload.google_event_id).to eq("evt-new")
    end

    it "raises on non-404 ClientError" do
      aktion = create(:aktion, user: admin, google_event_id: "evt-existing")
      err = Google::Apis::ClientError.new("forbidden", status_code: 403)
      allow(calendar_service).to receive(:update_event).and_raise(err)

      expect {
        described_class.new.perform(aktion.id, action: :upsert)
      }.to raise_error(Google::Apis::ClientError)
    end

    it "no-ops when the aktion does not exist" do
      described_class.new.perform(99_999, action: :upsert)
      expect(calendar_service).not_to have_received(:create_event) if calendar_service.respond_to?(:create_event)
    end

    it "no-ops when the user is not admin" do
      aktion = create(:aktion, user: non_admin)
      allow(calendar_service).to receive(:create_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).not_to have_received(:create_event)
    end
  end

  describe "delete" do
    it "deletes the event when event_id is provided" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: "evt-gone")

      expect(calendar_service).to have_received(:delete_event).with("evt-gone")
    end

    it "no-ops when event_id is blank" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: nil)

      expect(calendar_service).not_to have_received(:delete_event)
    end

    it "swallows 404 errors gracefully" do
      err = Google::Apis::ClientError.new("not found", status_code: 404)
      allow(calendar_service).to receive(:delete_event).and_raise(err)

      expect {
        described_class.new.perform(123, action: :delete, event_id: "evt-gone")
      }.not_to raise_error
    end
  end
end
