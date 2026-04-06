# == Schema Information
#
# Table name: welcome_partnerships
#
#  id         :integer          not null, primary key
#  status     :string           default("pending"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  partner_id :integer          not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_welcome_partnerships_on_partner_id  (partner_id)
#  index_welcome_partnerships_on_user_id     (user_id)
#
# Foreign Keys
#
#  partner_id  (partner_id => users.id)
#  user_id     (user_id => users.id)
#
require "rails_helper"

RSpec.describe WelcomePartnership, type: :model do
  it { is_expected.to belong_to(:user) }
  it { is_expected.to belong_to(:partner) }
  it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending active ended]) }

  describe "#partner_for" do
    it "returns the other person" do
      user = create(:user)
      partner = create(:user)
      partnership = create(:welcome_partnership, user: user, partner: partner)

      expect(partnership.partner_for(user)).to eq(partner)
      expect(partnership.partner_for(partner)).to eq(user)
    end
  end

  describe "#accept!" do
    it "changes status to active" do
      partnership = create(:welcome_partnership)
      partnership.accept!
      expect(partnership.reload.status).to eq("active")
    end
  end
end
