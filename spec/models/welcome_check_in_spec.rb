# == Schema Information
#
# Table name: welcome_check_ins
#
#  id             :integer          not null, primary key
#  description    :text
#  responded_at   :datetime
#  score          :integer
#  sent_at        :datetime         not null
#  strategy_shown :string
#  token          :string           not null
#  welcomed       :boolean          default(FALSE), not null
#  welcomed_at    :datetime
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  user_id        :integer          not null
#
# Indexes
#
#  index_welcome_check_ins_on_token                (token) UNIQUE
#  index_welcome_check_ins_on_user_id              (user_id)
#  index_welcome_check_ins_on_user_id_and_sent_at  (user_id,sent_at)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "rails_helper"

RSpec.describe WelcomeCheckIn, type: :model do
  it { is_expected.to belong_to(:user) }

  describe "token generation" do
    it "auto-generates a token on create" do
      check_in = create(:welcome_check_in)
      expect(check_in.token).to be_present
    end

    it "generates unique tokens" do
      user = create(:user)
      tokens = 5.times.map { create(:welcome_check_in, user: user).token }
      expect(tokens.uniq.size).to eq(5)
    end
  end

  describe "score validation" do
    it "allows nil score" do
      expect(build(:welcome_check_in, score: nil)).to be_valid
    end

    it "allows scores in range" do
      expect(build(:welcome_check_in, score: -10)).to be_valid
      expect(build(:welcome_check_in, score: 0)).to be_valid
      expect(build(:welcome_check_in, score: 10)).to be_valid
    end

    it "rejects out of range scores" do
      expect(build(:welcome_check_in, score: -11)).not_to be_valid
      expect(build(:welcome_check_in, score: 11)).not_to be_valid
    end
  end

  describe ".recent" do
    it "returns check-ins from last 7 days" do
      user = create(:user)
      recent = create(:welcome_check_in, user: user, sent_at: 2.days.ago)
      old = create(:welcome_check_in, user: user, sent_at: 10.days.ago)

      expect(WelcomeCheckIn.recent).to include(recent)
      expect(WelcomeCheckIn.recent).not_to include(old)
    end
  end
end
