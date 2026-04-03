require "rails_helper"

RSpec.describe "Profiles", type: :request do
  describe "GET /whois/:handle" do
    let(:user) { create(:user, name: "Test User", handle: "test-u") }

    it "is accessible without authentication" do
      get whois_path(handle: user.handle)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Test User")
      expect(response.body).to include("@test-u")
    end

    it "returns 404 for unknown handle" do
      get whois_path(handle: "nobody")
      expect(response).to have_http_status(:not_found)
    end

    context "when viewing own profile" do
      before { sign_in_as(user) }

      it "shows edit link" do
        get whois_path(handle: user.handle)
        expect(response.body).to include("Edit")
        expect(response.body).to include(edit_profile_path)
      end
    end

    context "when viewing another user's profile" do
      let(:other_user) { create(:user, name: "Other Person", handle: "other-p") }

      before { sign_in_as(other_user) }

      it "does not show edit link" do
        get whois_path(handle: user.handle)
        expect(response.body).not_to include("Edit profile")
      end
    end

    context "with enabled widgets" do
      before do
        user.profile_widgets.create!(widget_key: "life_updates", enabled: true, position: 0)
      end

      it "renders the widget" do
        get whois_path(handle: user.handle)
        expect(response.body).to include("Life Updates")
      end
    end

    context "with disabled widgets" do
      before do
        user.profile_widgets.create!(widget_key: "life_updates", enabled: false, position: 0)
      end

      it "does not render the widget" do
        get whois_path(handle: user.handle)
        expect(response.body).not_to include("Life Updates")
      end
    end
  end

  describe "GET /profile/edit" do
    it "requires authentication" do
      get edit_profile_path
      expect(response).to redirect_to(new_session_path)
    end

    context "when authenticated" do
      let(:user) { create(:user, handle: "test-u") }

      before { sign_in_as(user) }

      it "shows widget toggles" do
        get edit_profile_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Life Updates")
      end
    end
  end

  describe "PATCH /profile" do
    let(:user) { create(:user, handle: "test-u") }

    before { sign_in_as(user) }

    it "enables a widget" do
      patch profile_path, params: { widgets: { life_updates: "1" } }
      expect(response).to redirect_to(whois_path(handle: "test-u"))
      expect(user.profile_widgets.find_by(widget_key: "life_updates")).to be_enabled
    end

    it "disables a widget" do
      user.profile_widgets.create!(widget_key: "life_updates", enabled: true, position: 0)
      patch profile_path, params: { widgets: { life_updates: "0" } }
      expect(user.profile_widgets.find_by(widget_key: "life_updates")).not_to be_enabled
    end
  end
end
