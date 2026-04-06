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
