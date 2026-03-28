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

  describe "POST /session" do
    context "with valid credentials" do
      it "signs in the user" do
        sign_in_as(user)
        expect(response).to redirect_to(root_path)
      end
    end

    context "with invalid credentials" do
      it "redirects back with alert" do
        post session_path, params: { email_address: user.email_address, password: "wrong" }
        expect(response).to redirect_to(new_session_path)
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
