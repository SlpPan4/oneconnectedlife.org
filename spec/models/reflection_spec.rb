# == Schema Information
#
# Table name: reflections
#
#  id               :integer          not null, primary key
#  author_type      :string           default("participant"), not null
#  content          :text             not null
#  submitted_at     :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer
#  participant_id   :integer          not null
#
# Indexes
#
#  index_reflections_on_event_session_id  (event_session_id)
#  index_reflections_on_participant_id    (participant_id)
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#
require "rails_helper"

RSpec.describe Reflection, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:participant) }
    it { is_expected.to belong_to(:event_session).optional }
  end

  describe "scopes" do
    let(:participant) { create(:participant) }
    let!(:by_participant) { create(:reflection, participant: participant, author_type: "participant") }
    let!(:by_coach) { create(:reflection, :by_coach, participant: participant) }

    it ".by_participant returns participant reflections" do
      expect(Reflection.by_participant).to include(by_participant)
      expect(Reflection.by_participant).not_to include(by_coach)
    end

    it ".by_coach returns coach reflections" do
      expect(Reflection.by_coach).to include(by_coach)
      expect(Reflection.by_coach).not_to include(by_participant)
    end
  end

  describe "submitted_at" do
    it "auto-sets on create" do
      reflection = create(:reflection, participant: create(:participant))
      expect(reflection.submitted_at).to be_present
    end
  end
end
