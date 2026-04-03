require "rails_helper"

RSpec.describe "Friends Dashboard", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /friends" do
    context "with module enabled" do
      before { enable_module_for(user, :friends_on_call) }

      it "renders the dashboard" do
        get friends_root_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("My Circle")
      end

      it "shows the user's friends" do
        create(:friendship, user: user, friend_name: "Alice", status: "active")
        get friends_root_path
        expect(response.body).to include("Alice")
      end

      it "shows empty state when no friends" do
        get friends_root_path
        expect(response.body).to include("You haven't added any Friends on Call yet")
      end
    end

    context "without module enabled" do
      it "redirects to modules page" do
        get friends_root_path
        expect(response).to redirect_to(modules_path)
      end
    end
  end
end
