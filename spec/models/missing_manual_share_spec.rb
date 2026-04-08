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
