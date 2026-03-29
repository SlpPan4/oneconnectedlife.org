require "rails_helper"

RSpec.describe InvitationMailer, type: :mailer do
  describe "invite" do
    let(:invitation) { create(:invitation) }
    let(:mail) { InvitationMailer.invite(invitation) }

    it "sends to the invitee's email" do
      expect(mail.to).to eq([ invitation.email ])
    end

    it "includes the inviter's name in the subject" do
      expect(mail.subject).to include(invitation.inviter.name)
    end

    it "includes the sign-up link with token" do
      expect(mail.body.encoded).to include(invitation.token)
    end

    it "includes the invitee's name" do
      expect(mail.body.encoded).to include(invitation.name)
    end
  end
end
