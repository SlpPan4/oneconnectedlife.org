require "rails_helper"

RSpec.describe "Admin::Dashboard", type: :request do
  let(:admin) { create(:user, :admin) }

  describe "GET /admin" do
    it "shows dashboard for admins" do
      sign_in_as(admin)
      get admin_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Admin")
    end

    it "redirects non-admins" do
      sign_in_as(create(:user))
      get admin_root_path
      expect(response).to redirect_to(root_path)
    end
  end
end
