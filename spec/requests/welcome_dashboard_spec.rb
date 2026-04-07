require "rails_helper"

RSpec.describe "WelcomeDashboard", type: :request do
  let(:user) { create(:user, phone_number: "+31612345678") }
  let(:teammate) { create(:user, phone_number: "+31687654321") }
  let(:stranger) { create(:user, phone_number: "+31611111111") }

  before do
    user.enable_module!(:welcome)
    create(:phone_verification, user: user, phone_number: user.phone_number, verified_at: Time.current)
    sign_in_as(user)
    fake_msg = double(sid: "SM_test", status: "queued", to: "x", error_code: nil)
    allow_any_instance_of(SmsDeliveryService).to receive(:deliver).and_return(fake_msg)
  end

  describe "POST /welcome/test_check_in/:user_id" do
    context "when target is a teammate" do
      let!(:team) { create(:welcome_team) }
      let!(:user_membership) { create(:welcome_team_membership, welcome_team: team, user: user) }
      let!(:teammate_membership) { create(:welcome_team_membership, welcome_team: team, user: teammate) }

      it "creates a new welcome_check_in for the teammate" do
        expect {
          post welcome_test_check_in_path(teammate)
        }.to change { teammate.welcome_check_ins.count }.by(1)
        expect(response).to redirect_to(welcome_root_path)
      end

      it "is additive — does not modify other check-ins" do
        existing = create(:welcome_check_in, user: teammate, sent_at: 1.hour.from_now)
        post welcome_test_check_in_path(teammate)
        expect(existing.reload).to be_persisted
        expect(teammate.welcome_check_ins.count).to eq(2)
      end
    end

    context "when target is a legacy partner" do
      let!(:partnership) { create(:welcome_partnership, :active, user: user, partner: teammate) }

      it "creates a check-in for the partner" do
        expect {
          post welcome_test_check_in_path(teammate)
        }.to change { teammate.welcome_check_ins.count }.by(1)
      end
    end

    context "when target is not a teammate" do
      it "rejects with an alert" do
        post welcome_test_check_in_path(stranger)
        expect(response).to redirect_to(welcome_root_path)
        expect(flash[:alert]).to eq("Not a teammate.")
        expect(stranger.welcome_check_ins.count).to eq(0)
      end
    end

    context "when teammate has no phone number" do
      let(:phoneless) { create(:user, phone_number: nil) }
      let!(:team) { create(:welcome_team) }
      let!(:user_membership) { create(:welcome_team_membership, welcome_team: team, user: user) }
      let!(:phoneless_membership) { create(:welcome_team_membership, welcome_team: team, user: phoneless) }

      it "rejects with an alert" do
        post welcome_test_check_in_path(phoneless)
        expect(flash[:alert]).to include("no phone number")
      end
    end
  end
end
