require "rails_helper"

RSpec.describe "Admin::Users", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:user) { create(:user) }

  before { sign_in_as(admin) }

  describe "GET /admin/users" do
    it "lists users" do
      user # create
      get admin_users_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(ERB::Util.html_escape(user.display_name))
    end
  end

  describe "POST /admin/users/:id/impersonate" do
    it "starts impersonating a user" do
      post impersonate_admin_user_path(user)
      expect(response).to redirect_to(root_path)
      # Verify we're now the impersonated user
      get root_path
      expect(response.body).to include(ERB::Util.html_escape(user.display_name))
    end

    it "prevents impersonating bots" do
      bot = create(:user, :bot)
      post impersonate_admin_user_path(bot)
      expect(response).to redirect_to(admin_users_path)
    end
  end

  describe "POST /admin/stop_impersonating" do
    it "returns to admin user" do
      post impersonate_admin_user_path(user)
      post admin_stop_impersonating_path
      # After stopping impersonation, follows redirect back to admin
      follow_redirect!
      expect(response.body).to include("Stopped impersonating")
    end
  end
end
