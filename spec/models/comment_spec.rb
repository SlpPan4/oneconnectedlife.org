require "rails_helper"

RSpec.describe Comment, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }

    it "rejects bogus commentable types" do
      reflection = create(:reflection, user: create(:user))
      c = build(:comment, commentable: reflection)
      c.commentable_type = "User"
      expect(c).not_to be_valid
    end
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:commentable) }
  end

  describe "#by_coach_of?" do
    let(:coach) { create(:user, coach_approved: true) }
    let(:participant_user) { create(:user, coach: coach) }
    let(:reflection) { create(:reflection, user: participant_user) }

    it "is true when comment author is the reflection user's coach" do
      comment = create(:comment, user: coach, commentable: reflection)
      expect(comment.by_coach_of?(participant_user)).to be true
    end

    it "is false when comment author is the reflection user themselves" do
      comment = create(:comment, user: participant_user, commentable: reflection)
      expect(comment.by_coach_of?(participant_user)).to be false
    end
  end
end
