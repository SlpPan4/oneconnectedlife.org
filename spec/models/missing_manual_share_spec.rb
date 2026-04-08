# == Schema Information
#
# Table name: missing_manual_shares
#
#  id           :integer          not null, primary key
#  context      :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :integer          not null
#  recipient_id :integer          not null
#
# Indexes
#
#  index_missing_manual_shares_on_owner_id      (owner_id)
#  index_missing_manual_shares_on_recipient_id  (recipient_id)
#  index_mm_shares_on_owner_recipient_context   (owner_id,recipient_id,context) UNIQUE
#
# Foreign Keys
#
#  owner_id      (owner_id => users.id)
#  recipient_id  (recipient_id => users.id)
#
require "rails_helper"

RSpec.describe MissingManualShare, type: :model do
  describe "validations" do
    it "requires a valid context" do
      expect(build(:missing_manual_share, context: "nonsense")).not_to be_valid
    end

    it "rejects sharing with yourself" do
      user = create(:user)
      share = build(:missing_manual_share, owner: user, recipient: user)
      expect(share).not_to be_valid
      expect(share.errors[:recipient]).to include("cannot be yourself")
    end

    it "is unique on (owner, recipient, context)" do
      a = create(:user); b = create(:user)
      create(:missing_manual_share, owner: a, recipient: b, context: "dating")
      dup = build(:missing_manual_share, owner: a, recipient: b, context: "dating")
      expect(dup).not_to be_valid
    end

    it "allows the same owner+recipient with a different context" do
      a = create(:user); b = create(:user)
      create(:missing_manual_share, owner: a, recipient: b, context: "dating")
      expect(build(:missing_manual_share, owner: a, recipient: b, context: "work")).to be_valid
    end
  end
end
