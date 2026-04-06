require "rails_helper"

RSpec.describe "Phone verifications", type: :request do
  let(:user) { create(:user) }
  let(:twilio_response) { Struct.new(:sid, :status).new("SM123", "queued") }

  before do
    user.enable_module!(:welcome)
    sign_in_as(user)
    allow_any_instance_of(SmsDeliveryService).to receive(:deliver).and_return(twilio_response)
  end

  describe "GET /phone_verifications/new" do
    it "shows the phone entry form" do
      get new_phone_verification_path(return_to: "/welcome")
      expect(response.body).to include("Connect Your WhatsApp")
      expect(response.body).to include("only used for check-ins")
    end
  end

  describe "POST /phone_verifications" do
    it "creates a verification and sends OTP via WhatsApp" do
      expect {
        post phone_verifications_path, params: { phone_number: "+31641522796", return_to: "/welcome" }
      }.to change(PhoneVerification, :count).by(1)

      verification = PhoneVerification.last
      expect(verification.phone_number).to eq("+31641522796")
      expect(verification.code).to match(/\A\d{6}\z/)
      expect(verification.verified_at).to be_nil
      expect(response).to redirect_to(verify_phone_verification_path(verification, return_to: "/welcome"))
    end

    it "updates the user phone number" do
      post phone_verifications_path, params: { phone_number: "+31641522796", return_to: "/welcome" }
      expect(user.reload.phone_number).to eq("+31641522796")
    end

    it "rejects invalid phone numbers" do
      post phone_verifications_path, params: { phone_number: "not-a-number", return_to: "/welcome" }
      expect(response).to redirect_to(new_phone_verification_path(return_to: "/welcome"))
      expect(flash[:alert]).to include("international format")
    end
  end

  describe "GET /phone_verifications/:id/verify" do
    it "shows the code entry form" do
      verification = create(:phone_verification, user: user)
      get verify_phone_verification_path(verification, return_to: "/welcome")
      expect(response.body).to include("Check Your WhatsApp")
      expect(response.body).to include(verification.phone_number)
    end
  end

  describe "PATCH /phone_verifications/:id/confirm" do
    let(:verification) { create(:phone_verification, user: user, phone_number: "+31641522796") }

    it "verifies with correct code and redirects to return_to" do
      patch confirm_phone_verification_path(verification), params: { code: verification.code, return_to: "/welcome" }
      expect(verification.reload).to be_verified
      expect(response).to redirect_to("/welcome")
    end

    it "rejects incorrect code" do
      patch confirm_phone_verification_path(verification), params: { code: "000000", return_to: "/welcome" }
      expect(verification.reload).not_to be_verified
      expect(response.body).to include("Invalid code")
    end

    it "rejects expired code" do
      expired = create(:phone_verification, :expired, user: user, phone_number: "+31641522796")
      patch confirm_phone_verification_path(expired), params: { code: expired.code, return_to: "/welcome" }
      expect(response).to redirect_to(new_phone_verification_path(return_to: "/welcome"))
      expect(flash[:alert]).to include("expired")
    end

    it "updates user phone_number to verified number" do
      user.update!(phone_number: nil)
      patch confirm_phone_verification_path(verification), params: { code: verification.code, return_to: "/welcome" }
      expect(user.reload.phone_number).to eq("+31641522796")
    end
  end

  describe "RequireVerifiedPhone concern" do
    it "redirects to verification when accessing Welcome without verified phone" do
      get welcome_root_path
      expect(response).to redirect_to(new_phone_verification_path(return_to: "/welcome"))
    end

    it "allows access when phone is verified" do
      user.update!(phone_number: "+31641522796")
      create(:phone_verification, :verified, user: user, phone_number: "+31641522796")
      get welcome_root_path
      expect(response).to have_http_status(:ok)
    end

    it "invalidates verification when phone number changes" do
      user.update!(phone_number: "+31641522796")
      create(:phone_verification, :verified, user: user, phone_number: "+31641522796")
      user.update!(phone_number: "+31699999999")
      get welcome_root_path
      expect(response).to redirect_to(new_phone_verification_path(return_to: "/welcome"))
    end
  end
end
