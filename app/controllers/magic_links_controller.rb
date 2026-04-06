class MagicLinksController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> { render partial: "magic_links/sent", locals: { email: params[:email_address] } }

  def create
    user = User.find_by(email_address: params[:email_address])

    if user
      token = user.generate_token_for(:magic_login)
      url = magic_link_url(token)
      MagicLinkMailer.login_link(user).deliver_later
    end

    render partial: "magic_links/sent", locals: { email: params[:email_address] }
  end

  def show
    user = User.find_by_token_for(:magic_login, params[:id])

    if user
      if user.banned?
        redirect_to new_session_path, alert: "Your account has been suspended."
        return
      end
      user.touch
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "This login link has expired or has already been used."
    end
  end
end
