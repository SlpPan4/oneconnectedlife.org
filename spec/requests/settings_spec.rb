require "rails_helper"

RSpec.describe "Settings", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /settings" do
    it "renders settings page" do
      get settings_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Settings")
    end

    it "shows module toggles for active modules" do
      enable_module_for(user, :promise_tracker)
      get settings_path
      expect(response.body).to include("Promise Tracker")
      expect(response.body).to include("My Modules")
    end

    it "shows always_display modules as non-toggleable" do
      enable_module_for(user, :friends_on_call)
      get settings_path
      expect(response.body).to include("Friends On Call")
      expect(response.body).to include("Always shown")
    end
  end

  describe "PATCH /settings with module visibility" do
    before do
      enable_module_for(user, :promise_tracker)
      enable_module_for(user, :action_game)
    end

    it "hides a module" do
      patch settings_path, params: {
        user: { name: user.name },
        module_visibility: { "promise_tracker" => "0", "action_game" => "1" }
      }
      expect(user.module_registrations.find_by(module_key: "promise_tracker").visible).to be false
      expect(user.module_registrations.find_by(module_key: "action_game").visible).to be true
    end

    it "shows a hidden module again" do
      user.module_registrations.where(module_key: "promise_tracker").update_all(visible: false)
      patch settings_path, params: {
        user: { name: user.name },
        module_visibility: { "promise_tracker" => "1", "action_game" => "1" }
      }
      expect(user.module_registrations.find_by(module_key: "promise_tracker").visible).to be true
    end

    it "cannot hide always_display modules" do
      enable_module_for(user, :friends_on_call)
      patch settings_path, params: {
        user: { name: user.name },
        module_visibility: { "friends_on_call" => "0" }
      }
      expect(user.module_registrations.find_by(module_key: "friends_on_call").visible).to be true
    end
  end
end
