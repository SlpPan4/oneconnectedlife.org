require "rails_helper"

RSpec.describe "Magic Links", type: :request do
  let(:user) { create(:user) }

  describe "POST /magic_links" do
    it "sends a login link email and renders the sent partial" do
      expect {
        post magic_links_path, params: { email_address: user.email_address }
      }.to have_enqueued_mail(MagicLinkMailer, :login_link).with(user)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("We sent a login link")
      expect(response.body).to include(user.email_address)
    end

    it "renders the sent partial even for unknown emails (no enumeration)" do
      post magic_links_path, params: { email_address: "nobody@example.com" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("We sent a login link")
    end

    it "does not send an email for unknown addresses" do
      expect {
        post magic_links_path, params: { email_address: "nobody@example.com" }
      }.not_to have_enqueued_mail(MagicLinkMailer)
    end

    context "with SMS delivery" do
      let(:user_with_phone) { create(:user, phone_number: "+31612345678") }
      let(:sms_service) { instance_double(SmsDeliveryService, deliver: true) }

      before do
        allow(SmsDeliveryService).to receive(:new).and_return(sms_service)
      end

      it "sends via SMS when delivery_method is sms" do
        post magic_links_path, params: { email_address: user_with_phone.email_address, delivery_method: "sms" }

        expect(SmsDeliveryService).to have_received(:new).with(hash_including(to: "+31612345678", channel: :sms))
        expect(response.body).to include("text message")
      end

      it "sends via WhatsApp when delivery_method is whatsapp" do
        post magic_links_path, params: { email_address: user_with_phone.email_address, delivery_method: "whatsapp" }

        expect(SmsDeliveryService).to have_received(:new).with(hash_including(to: "+31612345678", channel: :whatsapp))
        expect(response.body).to include("WhatsApp")
      end
    end
  end

  describe "GET /magic_links/:id" do
    context "with a valid token" do
      it "signs in the user and redirects" do
        token = user.generate_token_for(:magic_login)

        get magic_link_path(token)

        expect(response).to redirect_to(root_path)
        expect(user.sessions.count).to eq(1)
      end
    end

    context "with an expired or invalid token" do
      it "redirects to login with an error" do
        get magic_link_path("invalid-token")

        expect(response).to redirect_to(new_session_path)
        follow_redirect!
        expect(response.body).to include("expired")
      end
    end

    context "with an already-used token" do
      it "redirects to login with an error" do
        token = user.generate_token_for(:magic_login)

        # First use — succeeds
        get magic_link_path(token)
        expect(response).to redirect_to(root_path)

        # Second use — token invalidated because updated_at changed
        get magic_link_path(token)
        expect(response).to redirect_to(new_session_path)
      end
    end
  end
end
