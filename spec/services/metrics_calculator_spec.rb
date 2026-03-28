require "rails_helper"

RSpec.describe MetricsCalculator do
  let(:user) { create(:user) }
  let(:customer) { create(:user) }

  describe "#satisfaction_rate" do
    it "returns nil when no resolved promises" do
      expect(MetricsCalculator.new(user).satisfaction_rate).to be_nil
    end

    it "calculates correctly" do
      create(:promise, :satisfied, performer: user, customer: customer)
      create(:promise, :cancelled, performer: user, customer: customer)
      create(:promise, :lapsed, performer: user, customer: customer)

      expect(MetricsCalculator.new(user).satisfaction_rate).to eq(66.7)
    end
  end

  describe "#recovery_rate" do
    it "returns nil when no renegotiations or lapses" do
      create(:promise, :satisfied, performer: user, customer: customer)
      expect(MetricsCalculator.new(user).recovery_rate).to be_nil
    end

    it "calculates renegotiated / (renegotiated + lapsed)" do
      renegotiated = create(:promise, :satisfied, performer: user, customer: customer)
      create(:promise_version, promise: renegotiated, actor: customer, action: "renegotiation_confirmed", version_number: 2)
      create(:promise, :lapsed, performer: user, customer: customer)

      # 1 renegotiated / (1 renegotiated + 1 lapsed) = 50%
      expect(MetricsCalculator.new(user).recovery_rate).to eq(50.0)
    end

    it "returns 100% when all troubled promises were renegotiated" do
      renegotiated = create(:promise, :satisfied, performer: user, customer: customer)
      create(:promise_version, promise: renegotiated, actor: customer, action: "renegotiation_confirmed", version_number: 2)

      expect(MetricsCalculator.new(user).recovery_rate).to eq(100.0)
    end
  end

  describe "#active_count" do
    it "counts active promises" do
      create(:promise, :active, performer: user, customer: customer)
      create(:promise, :active, performer: user, customer: customer)
      create(:promise, :satisfied, performer: user, customer: customer)

      expect(MetricsCalculator.new(user).active_count).to eq(2)
    end
  end

  describe "#streak_to_target" do
    it "returns nil when no resolved promises" do
      expect(MetricsCalculator.new(user).streak_to_target(85)).to be_nil
    end

    it "returns 0 when already at or above target" do
      create(:promise, :satisfied, performer: user, customer: customer)
      expect(MetricsCalculator.new(user).streak_to_target(85)).to eq(0)
    end

    it "calculates how many consecutive satisfied promises needed" do
      # 2 satisfied, 1 lapsed = 66.7%. Target 85%.
      # Need n where (2+n)/(3+n) >= 0.85 → n >= (0.85*3 - 2)/(1-0.85) = 3.67 → 4
      create(:promise, :satisfied, performer: user, customer: customer)
      create(:promise, :satisfied, performer: user, customer: customer)
      create(:promise, :lapsed, performer: user, customer: customer)
      expect(MetricsCalculator.new(user).streak_to_target(85)).to eq(4)
    end
  end

  describe "#awaiting_action_as_customer" do
    it "returns promises needing customer action" do
      offered = create(:promise, performer: create(:user), customer: user)
      create(:promise, :active, performer: create(:user), customer: user)

      result = MetricsCalculator.new(user).awaiting_action_as_customer
      expect(result).to include(offered)
    end
  end
end
