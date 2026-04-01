# == Schema Information
#
# Table name: attendances
#
#  id               :integer          not null, primary key
#  attended         :boolean          default(FALSE)
#  rsvp             :string           default("yes")
#  source           :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer          not null
#  participant_id   :integer          not null
#
# Indexes
#
#  index_attendances_on_event_session_id                     (event_session_id)
#  index_attendances_on_participant_id                       (participant_id)
#  index_attendances_on_participant_id_and_event_session_id  (participant_id,event_session_id) UNIQUE
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#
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
