require "rails_helper"

RSpec.describe "Manual fill-out flow", type: :request do
  let(:user) { create(:user) }
  let!(:q1)  { create(:missing_manual_question, category: "Aaa", text: "How do you give feedback?", position: 1) }
  let!(:q2)  { create(:missing_manual_question, category: "Aaa", text: "Voice or text?", position: 2) }
  let!(:q3)  { create(:missing_manual_question, category: "Bbb", text: "How will I know I am not okay?", position: 1) }

  before { sign_in_as(user) }

  describe "GET /manual/answer" do
    it "shows the next unanswered batch (default 1)" do
      get manual_answer_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("How do you give feedback?")
      expect(response.body).not_to include("Voice or text?")
    end

    it "respects questions_per_page from the profile" do
      user.missing_manual_profile!.update!(questions_per_page: 2)
      get manual_answer_path
      expect(response.body).to include("How do you give feedback?")
      expect(response.body).to include("Voice or text?")
    end

    it "redirects to /manual when nothing left to answer" do
      [q1, q2, q3].each do |q|
        user.missing_manual_entries.create!(missing_manual_question: q, answer: "yep", importance: :clear_yes)
      end
      get manual_answer_path
      expect(response).to redirect_to(manual_root_path)
    end
  end

  describe "GET /manual/answer/:question_id" do
    it "loads the chosen question regardless of order" do
      get manual_answer_question_path(question_id: q3.id)
      expect(response.body).to include("How will I know I am not okay?")
    end
  end

  describe "POST /manual/answer" do
    it "creates an entry and advances to the next" do
      expect {
        post manual_save_answer_path, params: {
          question_id: q1.id,
          missing_manual_entry: {
            answer: "Direct, with care.",
            importance: "hell_yes",
            privacy: "private",
            contexts: ["work", ""]
          }
        }
      }.to change { user.missing_manual_entries.count }.by(1)

      entry = user.missing_manual_entries.last
      expect(entry.answer).to eq("Direct, with care.")
      expect(entry.importance).to eq("hell_yes")
      expect(entry.contexts).to eq(["work"])
      expect(response).to redirect_to(manual_answer_path)
    end

    it "skip writes nothing and just advances" do
      expect {
        post manual_save_answer_path, params: { question_id: q1.id, skip: "1" }
      }.not_to change { user.missing_manual_entries.count }
      expect(response).to redirect_to(manual_answer_path)
    end

    it "rejects a blank answer when not skipping" do
      post manual_save_answer_path, params: {
        question_id: q1.id,
        missing_manual_entry: { answer: "  ", importance: "clear_yes", privacy: "private" }
      }
      expect(user.missing_manual_entries).to be_empty
      expect(flash[:alert]).to be_present
    end
  end

  describe "GET /manual/questions" do
    it "lists all questions grouped by category with answered/not-yet status" do
      user.missing_manual_entries.create!(missing_manual_question: q1, answer: "x", importance: :clear_yes)
      get manual_questions_path
      expect(response.body).to include("Aaa")
      expect(response.body).to include("Bbb")
      expect(response.body).to include("answered")
    end
  end

  describe "PATCH /manual/profile" do
    it "updates questions_per_page" do
      patch manual_profile_path, params: { missing_manual_profile: { questions_per_page: "3" } }
      expect(user.missing_manual_profile.reload.questions_per_page).to eq(3)
    end
  end
end
