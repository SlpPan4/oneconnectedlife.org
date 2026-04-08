# == Schema Information
#
# Table name: comments
#
#  id               :integer          not null, primary key
#  commentable_type :string           not null
#  content          :text             not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  commentable_id   :bigint           not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_comments_on_commentable_type_and_commentable_id  (commentable_type,commentable_id)
#  index_comments_on_user_id                              (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
