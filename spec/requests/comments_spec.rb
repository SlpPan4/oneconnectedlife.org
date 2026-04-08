require "rails_helper"

RSpec.describe "Comments", type: :request do
  let(:coach) { create(:user, coach_approved: true, name: "The Coach") }
  let(:participant_user) { create(:user, coach: coach) }
  let!(:reflection) { create(:reflection, user: participant_user) }

  describe "POST /comments" do
    context "as the reflection author" do
      before { sign_in_as(participant_user) }

      it "creates a comment" do
        expect {
          post comments_path, params: {
            comment: { content: "Reflecting more.", commentable_type: "Reflection", commentable_id: reflection.id }
          }
        }.to change(Comment, :count).by(1)
        expect(Comment.last.user).to eq(participant_user)
      end
    end

    context "as the coach of the reflection author" do
      before { sign_in_as(coach) }

      it "creates a comment" do
        expect {
          post comments_path, params: {
            comment: { content: "Beautiful.", commentable_type: "Reflection", commentable_id: reflection.id }
          }
        }.to change(Comment, :count).by(1)
        expect(Comment.last.user).to eq(coach)
      end
    end

    context "as a stranger" do
      before { sign_in_as(create(:user)) }

      it "404s" do
        post comments_path, params: {
          comment: { content: "Hi.", commentable_type: "Reflection", commentable_id: reflection.id }
        }
        expect(response).to have_http_status(:not_found)
      end
    end

    context "with bogus commentable type" do
      before { sign_in_as(participant_user) }

      it "404s" do
        post comments_path, params: {
          comment: { content: "Hi.", commentable_type: "User", commentable_id: participant_user.id }
        }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
