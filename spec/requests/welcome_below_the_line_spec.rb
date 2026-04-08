require "rails_helper"

RSpec.describe "WelcomeBelowTheLine", type: :request do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:welcome)
    sign_in_as(user)
  end

  describe "GET /welcome/below-the-line" do
    it "renders successfully" do
      get welcome_below_the_line_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("When I'm below the line")
      expect(response.body).to include("My strategies")
      expect(response.body).to include("My resources")
    end

    it "shows existing strategies and resources" do
      create(:welcome_strategy, user: user, strategy_key: "meditation", category: "solo")
      create(:welcome_resource, user: user, title: "Alan Watts on letting go", kind: "video", url: "https://youtu.be/abc")

      get welcome_below_the_line_path

      expect(response.body).to include("Meditation")
      expect(response.body).to include("Alan Watts on letting go")
    end

    it "redirects when welcome module is not enabled" do
      other = create(:user)
      sign_in_as(other)
      get welcome_below_the_line_path
      expect(response).not_to have_http_status(:ok)
    end
  end
end
