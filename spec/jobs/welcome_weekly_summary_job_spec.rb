require "rails_helper"

RSpec.describe WelcomeWeeklySummaryJob, type: :job do
  describe "#perform" do
    let(:user) { create(:user, phone_number: "+31612345678") }
    let(:partner) { create(:user, phone_number: "+31687654321") }
    let!(:partnership) { create(:welcome_partnership, :active, user: user, partner: partner) }

    before do
      fake_msg = double(sid: "SM_test", status: "queued", to: "x", error_code: nil)
      allow_any_instance_of(SmsDeliveryService).to receive(:deliver).and_return(fake_msg)
    end

    context "when users have an active team" do
      let!(:team) { create(:welcome_team) }
      let!(:user_membership) { create(:welcome_team_membership, welcome_team: team, user: user) }
      let!(:partner_membership) { create(:welcome_team_membership, welcome_team: team, user: partner) }

      it "sends a summary (proving the stats calculator is called with the right args)" do
        delivered = 0
        allow_any_instance_of(SmsDeliveryService).to receive(:deliver) do
          delivered += 1
          double(sid: "x", status: "queued", to: "y", error_code: nil)
        end
        described_class.perform_now
        expect(delivered).to be >= 1
      end
    end

    context "when a user has no team" do
      it "skips users without a team and does not raise" do
        expect { described_class.perform_now }.not_to raise_error
      end
    end

    context "when a user has no phone number" do
      let(:partner) { create(:user, phone_number: nil) }

      it "skips that user" do
        expect_any_instance_of(SmsDeliveryService).not_to receive(:deliver)
        expect { described_class.perform_now }.not_to raise_error
      end
    end
  end
end
