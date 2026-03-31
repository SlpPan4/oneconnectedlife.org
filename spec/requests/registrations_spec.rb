require "rails_helper"

RSpec.describe "Registrations", type: :request do
  describe "GET /registration/new" do
    it "renders the sign up form" do
      get new_registration_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign up")
    end
  end

  describe "POST /registration" do
    let(:valid_params) do
      {
        user: {
          name: "Test User",
          email_address: "test@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    context "with valid params" do
      it "creates a user and signs them in" do
        expect { post registration_path, params: valid_params }.to change(User, :count).by(1)
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("One Connected Life")
      end
    end

    context "with invalid params" do
      it "re-renders form when name is missing" do
        post registration_path, params: { user: valid_params[:user].merge(name: "") }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "re-renders form when passwords don't match" do
        post registration_path, params: { user: valid_params[:user].merge(password_confirmation: "wrong") }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "re-renders form when email is taken" do
        create(:user, email_address: "test@example.com")
        post registration_path, params: valid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "with honeypot filled" do
      it "silently redirects without creating a user" do
        expect {
          post registration_path, params: valid_params.merge(website: "http://spam.com")
        }.not_to change(User, :count)
        expect(response).to redirect_to(root_path)
      end
    end

    context "with blocked email domain" do
      it "rejects the registration" do
        params = { user: valid_params[:user].merge(email_address: "spam@mailbox.in.ua") }
        expect {
          post registration_path, params: params
        }.not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
