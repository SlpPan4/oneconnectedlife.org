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

    describe "sorting" do
      let!(:alice) { create(:user, name: "Alice") }
      let!(:zach)  { create(:user, name: "Zach") }

      it "sorts by name ascending" do
        get admin_users_path(sort: "name", dir: "asc")
        expect(response.body.index("Alice")).to be < response.body.index("Zach")
      end

      it "sorts by name descending" do
        get admin_users_path(sort: "name", dir: "desc")
        expect(response.body.index("Zach")).to be < response.body.index("Alice")
      end

      it "ignores bogus sort columns and falls back to created_at" do
        get admin_users_path(sort: "password_digest")
        expect(response).to have_http_status(:ok)
      end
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

  describe "PATCH /admin/users/:id/ban" do
    it "bans a non-admin user" do
      patch ban_admin_user_path(user)
      expect(user.reload).to be_banned
      expect(response).to redirect_to(admin_user_path(user))
    end

    it "refuses to ban an admin" do
      other_admin = create(:user, :admin)
      patch ban_admin_user_path(other_admin)
      expect(other_admin.reload).not_to be_banned
      expect(response).to redirect_to(admin_user_path(other_admin))
    end
  end

  describe "PATCH /admin/users/:id/unban" do
    it "unbans a banned user" do
      banned_user = create(:user, :banned)
      patch unban_admin_user_path(banned_user)
      expect(banned_user.reload).not_to be_banned
      expect(response).to redirect_to(admin_user_path(banned_user))
    end
  end

  describe "PATCH /admin/users/:id" do
    it "toggles coach_approved on" do
      expect {
        patch admin_user_path(user), params: { user: { coach_approved: "1" } }
      }.to change { user.reload.coach_approved? }.from(false).to(true)
      expect(response).to redirect_to(admin_user_path(user))
    end

    it "toggles coach_approved off" do
      user.update!(coach_approved: true)
      patch admin_user_path(user), params: { user: { coach_approved: "0" } }
      expect(user.reload.coach_approved?).to be false
    end
  end

  describe "DELETE /admin/users/:id" do
    it "deletes a non-admin user" do
      user # create
      expect {
        delete admin_user_path(user)
      }.to change(User, :count).by(-1)
      expect(response).to redirect_to(admin_users_path)
    end

    it "refuses to delete an admin" do
      other_admin = create(:user, :admin)
      expect {
        delete admin_user_path(other_admin)
      }.not_to change(User, :count)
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
