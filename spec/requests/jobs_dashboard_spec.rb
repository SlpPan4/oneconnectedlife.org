require "rails_helper"

RSpec.describe "Mission Control Jobs dashboard", type: :request do
  describe "GET /jobs" do
    it "lets admins reach the dashboard" do
      sign_in_as(create(:user, :admin))
      get "/jobs"
      # Mission Control redirects /jobs to a default queue/page; either 200 or a 3xx into /jobs/* is fine
      expect(response.status).to satisfy { |s| s == 200 || (300..399).cover?(s) }
      if response.redirect?
        expect(response.location).to include("/jobs")
      end
    end

    it "redirects non-admin signed-in users" do
      sign_in_as(create(:user))
      get "/jobs"
      expect(response).to redirect_to("/")
      expect(flash[:alert]).to eq("Not authorized.")
    end

    it "redirects unauthenticated users to sign in" do
      get "/jobs"
      expect(response).to redirect_to("/session/new")
    end
  end
end
