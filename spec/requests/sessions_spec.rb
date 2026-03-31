require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let(:user) { create(:user) }

  describe "GET /session/new" do
    it "renders the sign in form" do
      get new_session_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign in")
    end
  end

  describe "POST /session/identify" do
    context "with a known email" do
      it "renders the authenticate partial" do
        post identify_session_path, params: { email_address: user.email_address }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Signing in as")
        expect(response.body).to include(user.email_address)
      end

      it "shows the password field for users with passwords" do
        post identify_session_path, params: { email_address: user.email_address }
        expect(response.body).to include("password")
        expect(response.body).to include("Sign in")
      end
    end

    context "with an OAuth-only user" do
      let(:oauth_user) { create(:user, :oauth_only) }

      it "tells them to use Google sign-in" do
        post identify_session_path, params: { email_address: oauth_user.email_address }
        expect(response.body).to include("Google sign-in")
        expect(response.body).not_to include('type="password"')
      end
    end

    context "with an unknown email" do
      it "renders the not found partial" do
        post identify_session_path, params: { email_address: "nobody@example.com" }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No account found")
        expect(response.body).to include("Sign up")
      end

      it "pre-fills the email in the sign-up link" do
        post identify_session_path, params: { email_address: "nobody@example.com" }
        expect(response.body).to include("nobody%40example.com").or include("nobody@example.com")
      end
    end
  end

  describe "POST /session" do
    context "with valid credentials" do
      it "signs in the user" do
        sign_in_as(user)
        expect(response).to redirect_to(root_path)
      end
    end

    context "with a banned user" do
      it "rejects login with suspended message" do
        banned_user = create(:user, :banned)
        post session_path, params: { email_address: banned_user.email_address, password: "password123" }
        expect(response).to redirect_to(new_session_path)
        follow_redirect!
        expect(response.body).to include("suspended")
      end
    end

    context "with invalid credentials" do
      it "renders the authenticate partial with error" do
        post session_path, params: { email_address: user.email_address, password: "wrong" }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Invalid password")
      end
    end
  end

  describe "DELETE /session" do
    it "signs out the user" do
      sign_in_as(user)
      delete session_path
      expect(response).to redirect_to(new_session_path)
    end
  end
end
