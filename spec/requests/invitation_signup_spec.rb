require "rails_helper"

RSpec.describe "Sign up with invitation token", type: :request do
  let!(:fernando) { create(:user, :bot) }
  let(:inviter) { create(:user) }
  let(:invitation) { create(:invitation, inviter: inviter, email: "friend@example.com", name: "Friend") }

  it "creates bidirectional relationships on sign up" do
    post registration_path, params: {
      invitation_token: invitation.token,
      user: {
        name: "Friend",
        email_address: "friend@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }

    friend = User.find_by(email_address: "friend@example.com")
    expect(friend).to be_present
    expect(invitation.reload.status).to eq("accepted")

    # Bidirectional relationships
    expect(CustomerRelationship.exists?(performer: friend, customer: inviter)).to be true
    expect(CustomerRelationship.exists?(performer: inviter, customer: friend)).to be true
  end

  it "ignores expired invitation tokens" do
    invitation.update!(expires_at: 1.day.ago)

    post registration_path, params: {
      invitation_token: invitation.token,
      user: {
        name: "Friend",
        email_address: "friend@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }

    friend = User.find_by(email_address: "friend@example.com")
    expect(friend).to be_present
    expect(invitation.reload.status).to eq("pending") # not accepted
    expect(CustomerRelationship.where(performer: friend, customer: inviter)).not_to exist
  end

  it "shows invitation context on the registration page" do
    get new_registration_path(invitation_token: invitation.token)
    expect(response.body).to include(inviter.name)
    expect(response.body).to include("invited you")
  end
end
