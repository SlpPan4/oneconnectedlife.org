class WelcomePartnershipMailer < ApplicationMailer
  def invitation(partnership)
    @partnership = partnership
    @inviter = partnership.user
    @invitee = partnership.partner

    mail(
      to: @invitee.email_address,
      subject: "#{@inviter.name} invited you to Welcome What Is"
    )
  end
end
