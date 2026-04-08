require "rails_helper"

RSpec.describe "CgCoaching", type: :request do
  let(:coach) { create(:user, coach_approved: true, name: "The Coach") }
  let(:participant_user) { create(:user, coach: coach, name: "Coachee One") }
  let!(:reflection) { create(:reflection, user: participant_user, content: "I noticed something.") }

  describe "GET /cgames/coaching" do
    context "as the coach" do
      before { sign_in_as(coach) }

      it "lists coachee reflections with comment forms" do
        get cg_coaching_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Coachee One")
        expect(response.body).to include("I noticed something.")
        expect(response.body).to include("Add a comment")
      end
    end

    context "as the coachee (participant)" do
      before { sign_in_as(participant_user) }

      it "shows the coaching thread with their coach" do
        get cg_coaching_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Your coaching thread with The Coach")
        expect(response.body).to include("I noticed something.")
      end
    end

    context "as a user with no coach and no coachees" do
      before { sign_in_as(create(:user)) }

      it "shows a prompt to choose a coach" do
        get cg_coaching_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Choose one in settings")
      end
    end
  end
end
