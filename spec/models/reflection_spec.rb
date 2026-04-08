# == Schema Information
#
# Table name: reflections
#
#  id               :integer          not null, primary key
#  author_type      :string           default("participant"), not null
#  content          :text             not null
#  reflectable_type :string
#  submitted_at     :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer
#  participant_id   :integer
#  reflectable_id   :integer
#  user_id          :integer          not null
#
# Indexes
#
#  index_reflections_on_event_session_id  (event_session_id)
#  index_reflections_on_participant_id    (participant_id)
#  index_reflections_on_reflectable       (reflectable_type,reflectable_id)
#  index_reflections_on_user_id           (user_id)
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#  user_id           (user_id => users.id)
#
require "rails_helper"

RSpec.describe Reflection, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }

    it "validates reflectable_type is in the whitelist" do
      r = build(:reflection, reflectable_type: "Bogus", reflectable_id: 1)
      expect(r).not_to be_valid
      expect(r.errors[:reflectable_type]).to be_present
    end

    it "allows nil reflectable_type" do
      r = build(:reflection, reflectable: nil)
      expect(r).to be_valid
    end
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:participant).optional }
    it { is_expected.to belong_to(:reflectable).optional }
    it { is_expected.to belong_to(:event_session).optional }
  end

  describe "polymorphic reflectable" do
    let(:user) { create(:user) }

    it "can attach to an EventSession" do
      session = create(:event_session)
      r = create(:reflection, user: user, reflectable: session)
      expect(r.reflectable).to eq(session)
      expect(r.reflectable_type).to eq("EventSession")
    end

    it "can attach to a Video" do
      video = create(:video)
      r = create(:reflection, user: user, reflectable: video)
      expect(r.reflectable).to eq(video)
    end

    it "can attach to a GamePlay" do
      gp = create(:game_play)
      r = create(:reflection, user: user, reflectable: gp)
      expect(r.reflectable).to eq(gp)
    end

    it "can attach to a WelcomeCheckIn" do
      check_in = create(:welcome_check_in, user: user)
      r = create(:reflection, user: user, reflectable: check_in)
      expect(r.reflectable).to eq(check_in)
    end
  end

  describe "user / participant derivation" do
    it "derives participant from user when not provided" do
      user = create(:user)
      participant = create(:participant, user: user)
      r = create(:reflection, user: user, participant: nil)
      expect(r.participant).to eq(participant)
    end

    it "allows nil participant for users without one" do
      user = create(:user)
      r = build(:reflection, user: user, participant: nil)
      expect(r).to be_valid
    end
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let(:participant) { create(:participant, user: user) }
    let!(:by_participant) { create(:reflection, user: user, participant: participant, author_type: "participant") }
    let!(:by_coach) { create(:reflection, :by_coach, user: user, participant: participant) }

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
      user = create(:user)
      reflection = create(:reflection, user: user, participant: create(:participant, user: user))
      expect(reflection.submitted_at).to be_present
    end
  end
end
