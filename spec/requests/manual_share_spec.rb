require "rails_helper"

RSpec.describe "Manual sharing", type: :request do
  let(:owner)     { create(:user, handle: "owner-handle", name: "Owner") }
  let(:recipient) { create(:user, handle: "recip-handle", name: "Recip") }

  describe "POST /manual/shares" do
    before { sign_in_as(owner) }

    it "creates a share, fires a notification, and confirms" do
      expect {
        post missing_manual_shares_path, params: {
          missing_manual_share: { recipient_handle: "@recip-handle", context: "dating" }
        }
      }.to change(MissingManualShare, :count).by(1)
        .and change(recipient.notifications, :count).by(1)

      expect(response).to redirect_to(manual_root_path)
    end

    it "errors gracefully if the recipient handle isn't found" do
      post missing_manual_shares_path, params: {
        missing_manual_share: { recipient_handle: "@ghost", context: "dating" }
      }
      expect(response).to redirect_to(new_missing_manual_share_path)
      expect(flash[:alert]).to include("Couldn't find")
    end
  end

  describe "DELETE /manual/shares/:id" do
    it "revokes the share" do
      sign_in_as(owner)
      share = create(:missing_manual_share, owner: owner, recipient: recipient, context: "dating")
      expect {
        delete missing_manual_share_path(share)
      }.to change(MissingManualShare, :count).by(-1)
    end
  end

  describe "GET /manual/from/:handle" do
    let!(:question_d) { create(:missing_manual_question, category: "Closeness", text: "Children?", position: 1) }
    let!(:question_w) { create(:missing_manual_question, category: "Work",      text: "Best hours?", position: 1) }

    let!(:dating_entry_shared) {
      create(:missing_manual_entry, user: owner, missing_manual_question: question_d,
             answer: "Yes, two", contexts: ["dating"], privacy: :shared)
    }
    let!(:dating_entry_private) {
      create(:missing_manual_entry, user: owner, missing_manual_question: create(:missing_manual_question, category: "Closeness", text: "Other?", position: 2),
             answer: "Private one", contexts: ["dating"], privacy: :private)
    }
    let!(:work_entry) {
      create(:missing_manual_entry, user: owner, missing_manual_question: question_w,
             answer: "Mornings", contexts: ["work"], privacy: :shared)
    }

    it "shows only entries tagged for the shared context with shared/public privacy" do
      create(:missing_manual_share, owner: owner, recipient: recipient, context: "dating")
      sign_in_as(recipient)
      get manual_from_path(handle: "owner-handle")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Yes, two")
      expect(response.body).not_to include("Private one")
      expect(response.body).not_to include("Mornings")
    end

    it "is forbidden if no share exists" do
      sign_in_as(recipient)
      get manual_from_path(handle: "owner-handle")
      expect(response).to have_http_status(:forbidden)
    end
  end
end
