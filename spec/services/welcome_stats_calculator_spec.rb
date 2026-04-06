require "rails_helper"

RSpec.describe WelcomeStatsCalculator, type: :service do
  let(:user) { create(:user) }
  let(:teammate) { create(:user) }
  let(:team) { create(:welcome_team) }

  before do
    create(:welcome_team_membership, welcome_team: team, user: user)
    create(:welcome_team_membership, welcome_team: team, user: teammate)
  end

  describe "#call" do
    it "returns nil when team is nil" do
      result = described_class.new(user, nil).call
      expect(result).to be_nil
    end

    it "calculates personal stats from user check-ins" do
      create(:welcome_check_in, user: user, sent_at: 1.day.ago, responded_at: 1.day.ago, score: 5)
      create(:welcome_check_in, user: user, sent_at: 2.days.ago, responded_at: 2.days.ago, score: 3)
      create(:welcome_check_in, user: user, sent_at: 3.days.ago) # not responded

      result = described_class.new(user, team).call

      expect(result[:avg_score]).to eq(4.0)
      expect(result[:check_in_count]).to eq(3)
      expect(result[:personal_response_rate]).to eq(67)
    end

    it "calculates team_response_rate from all members" do
      # User: 2 sent, 1 responded
      create(:welcome_check_in, user: user, sent_at: 1.day.ago, responded_at: 1.day.ago, score: 5)
      create(:welcome_check_in, user: user, sent_at: 2.days.ago)

      # Teammate: 2 sent, 2 responded
      create(:welcome_check_in, user: teammate, sent_at: 1.day.ago, responded_at: 1.day.ago, score: 3)
      create(:welcome_check_in, user: teammate, sent_at: 2.days.ago, responded_at: 2.days.ago, score: 7)

      result = described_class.new(user, team).call

      # 3 responded out of 4 total = 75%
      expect(result[:team_response_rate]).to eq(75)
    end

    it "excludes check-ins older than 7 days" do
      create(:welcome_check_in, user: user, sent_at: 8.days.ago, responded_at: 8.days.ago, score: 5)

      result = described_class.new(user, team).call

      expect(result[:check_in_count]).to eq(0)
    end
  end
end
