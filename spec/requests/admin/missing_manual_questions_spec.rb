require "rails_helper"

RSpec.describe "Admin — Missing Manual moderation", type: :request do
  let(:admin)   { create(:user, admin: true) }
  let(:author)  { create(:user) }
  let!(:pending_q) {
    create(:missing_manual_question, visibility: :pending, creator: author,
           text: "What's a small thing that delights you?", category: "Care")
  }

  before { sign_in_as(admin) }

  describe "GET /admin/missing_manual_questions" do
    it "lists pending questions" do
      get admin_missing_manual_questions_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("small thing that delights you")
    end
  end

  describe "PATCH approve" do
    it "marks the question public and notifies the creator" do
      expect {
        patch admin_missing_manual_question_path(pending_q), params: {
          decision: "approve",
          missing_manual_question: { text: pending_q.text, category: pending_q.category, default_importance: "clear_yes" }
        }
      }.to change { pending_q.reload.visibility }.from("pending").to("public")
        .and change(author.notifications, :count).by(1)
    end
  end

  describe "PATCH reject" do
    it "drops back to private and notifies the creator" do
      expect {
        patch admin_missing_manual_question_path(pending_q), params: { decision: "reject", reason: "duplicate" }
      }.to change { pending_q.reload.visibility }.from("pending").to("private")
        .and change(author.notifications, :count).by(1)
    end
  end
end
