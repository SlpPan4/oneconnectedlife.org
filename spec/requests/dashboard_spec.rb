require "rails_helper"

RSpec.describe "Home", type: :request do
  describe "GET /" do
    context "when signed in" do
      let(:user) { create(:user) }

      it "shows the home page" do
        sign_in_as(user)
        get root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("One Connected Life")
      end
    end

    context "when not signed in" do
      it "shows the landing page" do
        get root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("One Connected Life")
      end
    end
  end

  describe "GET /promises" do
    let(:user) { create(:user) }

    it "shows the promise dashboard when module is enabled" do
      enable_module_for(user, :promise_tracker)
      sign_in_as(user)
      get promises_root_path
      expect(response).to have_http_status(:ok)
    end

    it "redirects to modules when module is not enabled" do
      sign_in_as(user)
      get promises_root_path
      expect(response).to redirect_to(modules_path)
    end
  end
end
