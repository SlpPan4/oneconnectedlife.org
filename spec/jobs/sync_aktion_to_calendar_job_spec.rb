require "rails_helper"

RSpec.describe SyncAktionToCalendarJob do
  let(:connected_user) do
    user = create(:user, timezone: "America/Los_Angeles")
    create(:google_calendar_connection, user: user)
    user
  end
  let(:unconnected_user) { create(:user, timezone: "America/Los_Angeles") }
  let(:calendar_service) { instance_double(GoogleCalendarService) }

  before do
    allow(GoogleCalendarService).to receive(:for_user).and_return(calendar_service)
  end

  describe "upsert" do
    it "creates a new event and stores the returned id when none exists" do
      aktion = create(:aktion, user: connected_user, google_event_id: nil)
      created_event = double("Event", id: "evt-123")
      allow(calendar_service).to receive(:create_event).and_return(created_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).to have_received(:create_event).with(an_instance_of(Aktion), timezone: "America/Los_Angeles")
      expect(aktion.reload.google_event_id).to eq("evt-123")
    end

    it "updates the existing event when google_event_id is set" do
      aktion = create(:aktion, user: connected_user, google_event_id: "evt-existing")
      allow(calendar_service).to receive(:update_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).to have_received(:update_event).with("evt-existing", an_instance_of(Aktion), timezone: "America/Los_Angeles")
    end

    it "recreates the event if Google returns 404 on update" do
      aktion = create(:aktion, user: connected_user, google_event_id: "evt-stale")
      err = Google::Apis::ClientError.new("not found", status_code: 404)
      created_event = double("Event", id: "evt-new")
      allow(calendar_service).to receive(:update_event).and_raise(err)
      allow(calendar_service).to receive(:create_event).and_return(created_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(aktion.reload.google_event_id).to eq("evt-new")
    end

    it "raises on non-404 ClientError" do
      aktion = create(:aktion, user: connected_user, google_event_id: "evt-existing")
      err = Google::Apis::ClientError.new("forbidden", status_code: 403)
      allow(calendar_service).to receive(:update_event).and_raise(err)

      expect {
        described_class.new.perform(aktion.id, action: :upsert)
      }.to raise_error(Google::Apis::ClientError)
    end

    it "marks connection broken on AuthorizationError" do
      aktion = create(:aktion, user: connected_user, google_event_id: nil)
      err = Google::Apis::AuthorizationError.new("token revoked")
      allow(calendar_service).to receive(:create_event).and_raise(err)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(connected_user.reload.google_calendar_connection.sync_status).to eq("broken")
    end

    it "no-ops when the aktion does not exist" do
      expect {
        described_class.new.perform(99_999, action: :upsert)
      }.not_to raise_error
    end

    it "no-ops when the user has no active connection" do
      aktion = create(:aktion, user: unconnected_user)
      allow(calendar_service).to receive(:create_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(calendar_service).not_to have_received(:create_event)
    end

    it "updates last_synced_at on success" do
      aktion = create(:aktion, user: connected_user, google_event_id: "evt-existing")
      allow(calendar_service).to receive(:update_event)

      described_class.new.perform(aktion.id, action: :upsert)

      expect(connected_user.reload.google_calendar_connection.last_synced_at).to be_within(2.seconds).of(Time.current)
    end
  end

  describe "delete" do
    it "deletes the event when user_id + event_id are provided and user is connected" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: "evt-gone", user_id: connected_user.id)

      expect(calendar_service).to have_received(:delete_event).with("evt-gone")
    end

    it "no-ops when event_id is blank" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: nil, user_id: connected_user.id)

      expect(calendar_service).not_to have_received(:delete_event)
    end

    it "no-ops when user_id is blank" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: "evt-gone", user_id: nil)

      expect(calendar_service).not_to have_received(:delete_event)
    end

    it "no-ops when user is not connected" do
      allow(calendar_service).to receive(:delete_event)

      described_class.new.perform(123, action: :delete, event_id: "evt-gone", user_id: unconnected_user.id)

      expect(calendar_service).not_to have_received(:delete_event)
    end

    it "swallows 404 errors gracefully" do
      err = Google::Apis::ClientError.new("not found", status_code: 404)
      allow(calendar_service).to receive(:delete_event).and_raise(err)

      expect {
        described_class.new.perform(123, action: :delete, event_id: "evt-gone", user_id: connected_user.id)
      }.not_to raise_error
    end
  end
end
