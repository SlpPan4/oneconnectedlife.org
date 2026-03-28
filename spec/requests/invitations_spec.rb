require "rails_helper"

RSpec.describe "Invitations", type: :request do
  let!(:fernando) { create(:user, :bot) }
  let(:user) { create(:user) }

  before do
    enable_module_for(user, :promise_tracker)
    sign_in_as(user)
  end

  describe "POST /invitations" do
    it "creates an invitation and sends an email" do
      expect {
        post invitations_path, params: { invitation: { name: "Bob", email: "bob@example.com" } }
      }.to change(Invitation, :count).by(1)
        .and have_enqueued_mail(InvitationMailer, :invite)

      expect(response).to redirect_to(customer_relationships_path)
      invitation = Invitation.last
      expect(invitation.status).to eq("pending")
      expect(invitation.inviter).to eq(user)
      expect(invitation.token).to be_present
    end

    it "blocks self-invitation" do
      post invitations_path, params: { invitation: { name: "Me", email: user.email_address } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "blocks duplicate pending invitation" do
      create(:invitation, inviter: user, email: "bob@example.com")
      post invitations_path, params: { invitation: { name: "Bob", email: "bob@example.com" } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
