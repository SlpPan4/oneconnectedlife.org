class MagicLinkMailer < ApplicationMailer
  def login_link(user)
    @user = user
    @url = magic_link_url(user.generate_token_for(:magic_login))

    mail to: user.email_address, subject: "Your login link for One Connected Life"
  end
end
