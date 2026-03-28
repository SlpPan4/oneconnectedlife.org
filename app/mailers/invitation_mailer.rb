class InvitationMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @inviter = invitation.inviter
    @signup_url = new_registration_url(invitation_token: invitation.token)

    mail(
      to: invitation.email,
      subject: "#{@inviter.name} invited you to be their accountability partner"
    )
  end
end
