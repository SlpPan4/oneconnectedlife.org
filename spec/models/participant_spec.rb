# == Schema Information
#
# Table name: participants
#
#  id                     :integer          not null, primary key
#  email                  :string
#  name                   :string           not null
#  phone                  :string
#  status                 :string           default("drop_in"), not null
#  working_on             :text
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  hipsy_order_id         :string
#  ticket_tailor_order_id :string
#  user_id                :integer
#
# Indexes
#
#  index_participants_on_email    (email)
#  index_participants_on_name     (name) UNIQUE
#  index_participants_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "rails_helper"

RSpec.describe Participant, type: :model do
  describe "validations" do
    subject { build(:participant) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:user).optional }
    it { is_expected.to have_many(:attendances).dependent(:destroy) }
    it { is_expected.to have_many(:event_sessions).through(:attendances) }
    it { is_expected.to have_many(:reflections).dependent(:destroy) }
  end

  describe "scopes" do
    let!(:drop_in) { create(:participant, status: "drop_in") }
    let!(:committed) { create(:participant, :committed) }

    it ".drop_in returns drop-in participants" do
      expect(Participant.drop_in).to include(drop_in)
      expect(Participant.drop_in).not_to include(committed)
    end

    it ".committed returns committed participants" do
      expect(Participant.committed).to include(committed)
      expect(Participant.committed).not_to include(drop_in)
    end
  end

  describe "#committed?" do
    it "returns true for committed status" do
      expect(build(:participant, :committed)).to be_committed
    end

    it "returns false for drop_in status" do
      expect(build(:participant)).not_to be_committed
    end
  end

  describe "#coach" do
    it "returns the user's coach" do
      coach = create(:user)
      user = create(:user, coach: coach)
      participant = create(:participant, user: user)
      expect(participant.coach).to eq(coach)
    end

    it "returns nil without a user" do
      expect(build(:participant).coach).to be_nil
    end
  end
end
