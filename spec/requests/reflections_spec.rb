require "rails_helper"

RSpec.describe "Reflections", type: :request do
  let(:user) { create(:user) }
  let!(:participant) { create(:participant, user: user) }

  before { sign_in_as(user) }

  describe "GET /reflections/new" do
    it "renders the reflection form" do
      get new_reflection_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Reflect")
    end
  end

  describe "POST /reflections" do
    it "creates a reflection" do
      expect {
        post reflections_path, params: {
          reflection: { content: "I learned to be more present today." }
        }
      }.to change(Reflection, :count).by(1)

      reflection = Reflection.last
      expect(reflection.author_type).to eq("participant")
      expect(reflection.submitted_at).to be_present
      expect(response).to redirect_to(cg_dashboard_path)
    end

    it "re-renders on validation error" do
      post reflections_path, params: { reflection: { content: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
