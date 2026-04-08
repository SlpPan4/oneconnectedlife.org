require "rails_helper"

RSpec.describe "Missing Manual custom questions", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "POST /manual/custom-questions" do
    it "creates a private question when not shared" do
      expect {
        post missing_manual_questions_path, params: {
          missing_manual_question: { text: "How do you handle silence?", category: "Communication", default_importance: "clear_yes" }
        }
      }.to change(MissingManualQuestion, :count).by(1)

      q = MissingManualQuestion.last
      expect(q.visibility).to eq("private")
      expect(q.creator).to eq(user)
      expect(response).to redirect_to(manual_answer_question_path(question_id: q.id))
    end

    it "creates a pending question when share_with_community is checked" do
      post missing_manual_questions_path, params: {
        share_with_community: "1",
        missing_manual_question: { text: "Pet peeves?", category: "Care", default_importance: "sure" }
      }
      q = MissingManualQuestion.last
      expect(q.visibility).to eq("pending")
    end
  end
end
