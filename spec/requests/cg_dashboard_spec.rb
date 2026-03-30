require "rails_helper"

RSpec.describe "CG Dashboard", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /cgames/dashboard" do
    it "renders the dashboard" do
      get cg_dashboard_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Connection Games")
    end

    it "shows participant data when available" do
      participant = create(:participant, user: user, working_on: "Being more vulnerable")
      get cg_dashboard_path
      expect(response.body).to include("Being more vulnerable")
    end

    it "shows coach name when assigned" do
      coach = create(:user, name: "Adriel")
      user.update!(coach: coach)
      get cg_dashboard_path
      expect(response.body).to include("Adriel")
    end
  end
end
