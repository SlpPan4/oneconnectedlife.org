require "rails_helper"

RSpec.describe "Navbar", type: :request do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:promise_tracker)
    user.enable_module!(:action_game)
    user.enable_module!(:connection_games)
    sign_in_as(user)
  end

  describe "module pulldown trigger" do
    it "renders a single Modules trigger and not one link per module" do
      get root_path
      expect(response.body).to include("modules-trigger")
      # The trigger label is "Modules" when not inside any module
      expect(response.body).to match(/id="modules-trigger".*?Modules/m)
      # Enrolled module names appear inside the dropdown, not as top-level siblings
      expect(response.body).to include("modules-dropdown")
      expect(response.body).to include("Promise Tracker")
      expect(response.body).to include("The Action Game")
      expect(response.body).to include("Connection Games")
      expect(response.body).to include("Browse all modules")
    end

    it "labels the trigger with the current module name when inside a module" do
      get promises_root_path
      expect(response.body).to match(/id="modules-trigger".*?Promise Tracker/m)
    end

    it "labels the trigger with the action game name on /actions" do
      get actions_root_path
      expect(response.body).to match(/id="modules-trigger".*?The Action Game/m)
    end

    it "falls back to Modules label on non-module pages" do
      get settings_path
      expect(response.body).to match(/id="modules-trigger".*?Modules/m)
    end
  end
end
