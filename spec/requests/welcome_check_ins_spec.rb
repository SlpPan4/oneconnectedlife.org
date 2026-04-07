require "rails_helper"

RSpec.describe "WelcomeCheckIns", type: :request do
  let(:user) { create(:user) }
  let(:check_in) { create(:welcome_check_in, user: user) }

  describe "PATCH /welcome/check_in/:token with welcomed step" do
    it "sets welcomed and welcomed_at" do
      freeze_time do
        patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
        check_in.reload
        expect(check_in.welcomed).to be true
        expect(check_in.welcomed_at).to eq(Time.current)
      end
    end

    it "sets responded_at if not already set" do
      freeze_time do
        patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
        expect(check_in.reload.responded_at).to eq(Time.current)
      end
    end

    it "does not overwrite existing welcomed_at" do
      earlier = 1.hour.ago
      check_in.update!(welcomed: true, welcomed_at: earlier)
      patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
      expect(check_in.reload.welcomed_at).to be_within(1.second).of(earlier)
    end
  end
end
