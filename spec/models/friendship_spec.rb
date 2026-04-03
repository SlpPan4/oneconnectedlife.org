# == Schema Information
#
# Table name: friendships
#
#  id               :integer          not null, primary key
#  friend_name      :string           not null
#  friend_phone     :string           not null
#  last_check_in_at :datetime
#  status           :string           default("pending"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_friendships_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "rails_helper"

RSpec.describe Friendship, type: :model do
  it { is_expected.to belong_to(:user) }

  it { is_expected.to validate_presence_of(:friend_name) }
  it { is_expected.to validate_presence_of(:friend_phone) }
  it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending active declined]) }

  describe "phone format" do
    it "accepts valid international phone numbers" do
      friendship = build(:friendship, friend_phone: "+31612345678")
      expect(friendship).to be_valid
    end

    it "rejects phone numbers without +" do
      friendship = build(:friendship, friend_phone: "31612345678")
      expect(friendship).not_to be_valid
      expect(friendship.errors[:friend_phone]).to include("must be in international format (e.g., +31612345678)")
    end
  end

  describe "defaults" do
    it "defaults status to pending" do
      friendship = Friendship.new
      expect(friendship.status).to eq("pending")
    end
  end

  describe "normalizes phone" do
    it "strips whitespace from phone" do
      friendship = create(:friendship, friend_phone: "+31 612 345 678")
      expect(friendship.friend_phone).to eq("+31612345678")
    end
  end
end
