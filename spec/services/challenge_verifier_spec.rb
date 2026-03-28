require "rails_helper"

RSpec.describe ChallengeVerifier do
  let(:user) { create(:user) }
  let(:bot) { create(:user, :bot) }

  describe "fifteen_in_seven" do
    let(:challenge) { create(:challenge, :fifteen_in_seven) }
    let(:enrollment) { create(:challenge_enrollment, user: user, challenge: challenge, accepted_at: 1.day.ago, ends_at: 6.days.from_now) }

    it "tracks progress of promises made and kept" do
      create_list(:promise, 3, :satisfied, performer: user, customer: bot, created_at: Time.current)

      result = ChallengeVerifier.check(enrollment)

      expect(result[:progress][:promises_made]).to eq(3)
      expect(result[:progress][:promises_kept]).to eq(3)
      expect(result[:met]).to be false
      expect(enrollment.reload.status).to eq("active")
    end

    it "completes when target and threshold met" do
      create_list(:promise, 13, :satisfied, performer: user, customer: bot, created_at: Time.current)
      create_list(:promise, 2, :lapsed, performer: user, customer: bot, created_at: Time.current)

      result = ChallengeVerifier.check(enrollment)

      expect(result[:met]).to be true
      expect(enrollment.reload.status).to eq("completed")
    end

    it "fails when deadline passed without meeting threshold" do
      enrollment.update!(ends_at: 1.hour.ago)
      create_list(:promise, 5, :satisfied, performer: user, customer: bot, created_at: 2.days.ago)

      ChallengeVerifier.check(enrollment)

      expect(enrollment.reload.status).to eq("failed")
    end

    it "ignores promises created outside the enrollment window" do
      create(:promise, :satisfied, performer: user, customer: bot, created_at: 3.days.ago)

      result = ChallengeVerifier.check(enrollment)

      expect(result[:progress][:promises_made]).to eq(0)
    end
  end
end
