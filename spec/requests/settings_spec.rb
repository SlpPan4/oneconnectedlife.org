require "rails_helper"

RSpec.describe "Settings", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /settings" do
    it "defaults to the general tab" do
      get settings_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("General")
      expect(response.body).to include("Timezone")
    end

    it "renders the profile tab with name, handle, and widgets" do
      get settings_path(tab: "profile")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(user.name)
      expect(response.body).to include(user.handle)
      expect(response.body).to include("Public Profile Widgets")
    end

    it "renders action game tab for active modules" do
      enable_module_for(user, :action_game)
      get settings_path(tab: "action_game")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Ticking frequency")
      expect(response.body).to include("Alerts volume")
    end

    it "renders promise tracker tab" do
      enable_module_for(user, :promise_tracker)
      get settings_path(tab: "promise_tracker")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Satisfaction target")
      expect(response.body).to include("Promises Tutorial")
    end

    it "falls back to general for unknown tabs" do
      get settings_path(tab: "nonexistent")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Timezone")
    end

    it "falls back to general for inactive module tabs" do
      get settings_path(tab: "action_game")
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Ticking frequency")
    end

    it "shows eye icon for module visibility toggle" do
      enable_module_for(user, :action_game)
      get settings_path
      expect(response.body).to include("Hide from navigation")
    end

    context "admin user" do
      let(:user) { create(:user, admin: true) }

      it "can access any module tab via URL regardless of enrollment" do
        get settings_path(tab: "action_game")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Ticking frequency")
      end

      it "sidebar only shows joined modules, not all" do
        enable_module_for(user, :action_game)
        get settings_path
        expect(response.body).to include("The Action Game")
        expect(response.body).not_to include("Missing Manual")
      end
    end
  end

  describe "PATCH /settings (general tab)" do
    it "updates timezone" do
      patch settings_path(tab: "general"), params: { user: { timezone: "America/New_York" } }
      expect(response).to redirect_to(settings_path(tab: "general"))
      expect(user.reload.timezone).to eq("America/New_York")
    end
  end

  describe "PATCH /settings (profile tab)" do
    it "updates name and handle" do
      patch settings_path(tab: "profile"), params: { user: { name: "New Name", handle: "new-handle" } }
      expect(response).to redirect_to(settings_path(tab: "profile"))
      expect(user.reload.name).to eq("New Name")
      expect(user.reload.handle).to eq("new-handle")
    end

    it "updates phone number" do
      patch settings_path(tab: "profile"), params: { user: { phone_number: "+31612345678" } }
      expect(response).to redirect_to(settings_path(tab: "profile"))
      expect(user.reload.phone_number).to eq("+31612345678")
    end

    it "updates profile widgets" do
      patch settings_path(tab: "profile"), params: {
        user: { name: user.name },
        widgets: { life_updates: "1" }
      }
      expect(user.profile_widgets.find_by(widget_key: "life_updates").enabled).to be true
    end
  end

  describe "PATCH /settings (toggle_visibility)" do
    it "toggles module visibility via eye icon" do
      reg = enable_module_for(user, :action_game)
      expect(reg.visible).to be true

      patch settings_path(tab: "toggle_visibility"), params: { module_key: "action_game", return_tab: "general" }
      expect(response).to redirect_to(settings_path(tab: "general"))
      expect(reg.reload.visible).to be false
    end

    it "toggles hidden module back to visible" do
      reg = enable_module_for(user, :action_game)
      reg.update!(visible: false)

      patch settings_path(tab: "toggle_visibility"), params: { module_key: "action_game", return_tab: "general" }
      expect(reg.reload.visible).to be true
    end

    it "can toggle friends_on_call like any other module" do
      reg = enable_module_for(user, :friends_on_call)
      patch settings_path(tab: "toggle_visibility"), params: { module_key: "friends_on_call", return_tab: "general" }
      expect(reg.reload.visible).to be false
    end
  end

  describe "return_to referrer" do
    before { enable_module_for(user, :action_game) }

    it "redirects back to return_to path after save" do
      patch settings_path(tab: "action_game"), params: {
        action_game_profile: { ticking_frequency: 5 },
        return_to: "/actions"
      }
      expect(response).to redirect_to("/actions")
    end

    it "ignores return_to if it points to settings" do
      patch settings_path(tab: "action_game"), params: {
        action_game_profile: { ticking_frequency: 5 },
        return_to: "/settings?tab=general"
      }
      expect(response).to redirect_to(settings_path(tab: "action_game"))
    end

    it "ignores external return_to URLs" do
      patch settings_path(tab: "action_game"), params: {
        action_game_profile: { ticking_frequency: 5 },
        return_to: "https://evil.com"
      }
      expect(response).to redirect_to(settings_path(tab: "action_game"))
    end
  end

  describe "PATCH /settings (promise_tracker tab)" do
    before { enable_module_for(user, :promise_tracker) }

    it "updates satisfaction target" do
      patch settings_path(tab: "promise_tracker"), params: { user: { satisfaction_target: 90 } }
      expect(response).to redirect_to(settings_path(tab: "promise_tracker"))
      expect(user.reload.satisfaction_target).to eq(90)
    end

    it "updates end of day hour" do
      patch settings_path(tab: "promise_tracker"), params: { user: { end_of_day_hour: 20 } }
      expect(response).to redirect_to(settings_path(tab: "promise_tracker"))
      expect(user.reload.end_of_day_hour).to eq(20)
    end
  end

  describe "PATCH /settings (action_game tab)" do
    before { enable_module_for(user, :action_game) }

    it "updates action game profile settings" do
      patch settings_path(tab: "action_game"), params: {
        action_game_profile: { ticking_frequency: 5, alerts_volume: 80 }
      }
      expect(response).to redirect_to(settings_path(tab: "action_game"))
      profile = user.action_game_profile!.reload
      expect(profile.ticking_frequency).to eq(5)
      expect(profile.alerts_volume).to eq(80)
    end
  end

  describe "PATCH /settings (connection_games tab)" do
    before do
      enable_module_for(user, :connection_games)
      create(:participant, user: user)
    end

    it "updates working_on" do
      patch settings_path(tab: "connection_games"), params: { participant: { working_on: "Being present" } }
      expect(response).to redirect_to(settings_path(tab: "connection_games"))
      expect(user.participant.reload.working_on).to eq("Being present")
    end

    context "coach selection" do
      let!(:coach) { create(:user, coach_approved: true, name: "Approved Coach") }
      let!(:other_user) { create(:user, coach_approved: false) }

      it "sets the coach to an approved coach" do
        patch settings_path(tab: "connection_games"), params: { user: { coach_id: coach.id } }
        expect(response).to redirect_to(settings_path(tab: "connection_games"))
        expect(user.reload.coach).to eq(coach)
      end

      it "clears the coach when blank is submitted" do
        user.update!(coach: coach)
        patch settings_path(tab: "connection_games"), params: { user: { coach_id: "" } }
        expect(user.reload.coach).to be_nil
      end

      it "rejects setting a non-approved user as coach" do
        patch settings_path(tab: "connection_games"), params: { user: { coach_id: other_user.id } }
        expect(user.reload.coach).to be_nil
      end

      it "rejects setting yourself as your own coach" do
        patch settings_path(tab: "connection_games"), params: { user: { coach_id: user.id } }
        expect(user.reload.coach).to be_nil
      end

      it "shows the coach picker on the cgames tab" do
        get settings_path(tab: "connection_games")
        expect(response.body).to include("Your coach")
        expect(response.body).to include(coach.name)
      end

      it "works for users without a participant profile" do
        user.participant.destroy
        patch settings_path(tab: "connection_games"), params: { user: { coach_id: coach.id } }
        expect(user.reload.coach).to eq(coach)
      end
    end
  end

  describe "GET /cgames/dashboard coach banner" do
    before do
      enable_module_for(user, :connection_games)
      create(:participant, user: user)
    end

    it "shows the choose-a-coach banner when no coach is set" do
      get cg_dashboard_path
      expect(response.body).to include("Choose a coach")
    end

    it "hides the banner when a coach is set" do
      coach = create(:user, coach_approved: true, name: "My Coach")
      user.update!(coach: coach)
      get cg_dashboard_path
      expect(response.body).not_to include("Choose a coach to get personalized")
      expect(response.body).to include("My Coach")
    end
  end
end
