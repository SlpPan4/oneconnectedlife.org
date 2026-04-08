require "rails_helper"

RSpec.describe "WelcomeCheckIns", type: :request do
  let(:user) { create(:user) }
  let(:check_in) { create(:welcome_check_in, user: user) }

  describe "PATCH /welcome/check_in/:token with welcomed step" do
    it "sets welcomed and welcomed_at" do
      freeze_time do
        patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
        check_in.reload
        expect(check_in.welcomed).to be true
        expect(check_in.welcomed_at).to eq(Time.current)
      end
    end

    it "sets responded_at if not already set" do
      freeze_time do
        patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
        expect(check_in.reload.responded_at).to eq(Time.current)
      end
    end

    it "does not overwrite existing welcomed_at" do
      earlier = 1.hour.ago
      check_in.update!(welcomed: true, welcomed_at: earlier)
      patch "/welcome/check_in/#{check_in.token}", params: { step: "welcomed" }
      expect(check_in.reload.welcomed_at).to be_within(1.second).of(earlier)
    end
  end

  describe "GET /welcome/check_in/:token reflection section on completed check-in" do
    let(:check_in) { create(:welcome_check_in, user: user, welcomed: true, responded_at: 1.hour.ago) }

    it "shows the reflection form when signed in as the check-in's user" do
      sign_in_as(user)
      get welcome_check_in_path(token: check_in.token)
      expect(response.body).to include("A conscious look inside")
      expect(response.body).to include("What is here, really?")
    end

    it "renders existing reflections on the check-in" do
      create(:reflection, user: user, reflectable: check_in, content: "I noticed grief.")
      sign_in_as(user)
      get welcome_check_in_path(token: check_in.token)
      expect(response.body).to include("I noticed grief.")
    end

    it "shows a sign-in prompt when not authenticated" do
      get welcome_check_in_path(token: check_in.token)
      expect(response.body).to include("Sign in")
      expect(response.body).not_to include("What is here, really?")
    end

    it "does not show the form to a different signed-in user" do
      sign_in_as(create(:user))
      get welcome_check_in_path(token: check_in.token)
      expect(response.body).not_to include("What is here, really?")
    end
  end
end
