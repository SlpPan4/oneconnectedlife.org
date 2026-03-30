require "rails_helper"

RSpec.describe Attendance, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:participant) }
    it { is_expected.to belong_to(:event_session) }
  end

  describe "scopes" do
    let(:event) { create(:event) }
    let(:session) { create(:event_session, event: event) }
    let(:participant) { create(:participant) }
    let!(:attended) { create(:attendance, :attended, participant: participant, event_session: session) }
    let!(:not_attended) { create(:attendance, participant: create(:participant), event_session: session) }

    it ".attended returns only attended records" do
      expect(Attendance.attended).to include(attended)
      expect(Attendance.attended).not_to include(not_attended)
    end
  end
end
