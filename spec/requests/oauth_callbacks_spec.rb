require "rails_helper"

RSpec.describe "OAuth Callbacks", type: :request do
  before do
    OmniAuth.config.test_mode = true
  end

  after do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
  end

  def mock_google_auth(email: "oauth@example.com", name: "OAuth User", uid: "123456789")
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2",
      uid: uid,
      info: { email: email, name: name }
    )
  end

  describe "GET /auth/google_oauth2/callback" do
    context "with a new user" do
      before { mock_google_auth }

      it "creates a user and signs them in" do
        expect {
          get "/auth/google_oauth2/callback"
        }.to change(User, :count).by(1)

        user = User.last
        expect(user.email_address).to eq("oauth@example.com")
        expect(user.name).to eq("OAuth User")
        expect(user.provider).to eq("google_oauth2")
        expect(user.uid).to eq("123456789")
        expect(user.password_digest).to be_nil
        expect(response).to redirect_to(root_path)
      end
    end

    context "with an existing user matched by provider and uid" do
      let!(:user) { create(:user, :oauth_only, email_address: "oauth@example.com", uid: "123456789") }

      before { mock_google_auth(email: "oauth@example.com", uid: "123456789") }

      it "signs in the existing user" do
        expect {
          get "/auth/google_oauth2/callback"
        }.not_to change(User, :count)

        expect(response).to redirect_to(root_path)
      end
    end

    context "with an existing user matched by email (account linking)" do
      let!(:user) { create(:user, email_address: "existing@example.com") }

      before { mock_google_auth(email: "existing@example.com", uid: "new-uid-999") }

      it "links the OAuth provider and signs them in" do
        expect {
          get "/auth/google_oauth2/callback"
        }.not_to change(User, :count)

        user.reload
        expect(user.provider).to eq("google_oauth2")
        expect(user.uid).to eq("new-uid-999")
        expect(response).to redirect_to(root_path)
      end
    end

    context "when OAuth fails" do
      before do
        OmniAuth.config.mock_auth[:google_oauth2] = :invalid_credentials
      end

      it "redirects to login with the failure alert message" do
        get "/auth/failure"
        expect(response).to redirect_to(new_session_path)
        expect(flash[:alert]).to eq("Authentication failed. Please try again.")
      end
    end
  end
end
