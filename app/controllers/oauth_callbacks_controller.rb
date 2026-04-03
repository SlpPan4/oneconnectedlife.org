class OauthCallbacksController < ApplicationController
  allow_unauthenticated_access only: %i[create failure]

  def create
    auth = request.env["omniauth.auth"]
    user = User.find_by(provider: auth.provider, uid: auth.uid)
    user ||= User.find_by(email_address: auth.info.email)

    if user
      user.update!(provider: auth.provider, uid: auth.uid) unless user.provider
    else
      user = User.create!(
        email_address: auth.info.email,
        name: auth.info.name,
        provider: auth.provider,
        uid: auth.uid
      )
    end

    if user.banned?
      redirect_to new_session_path, alert: "Your account has been suspended."
      return
    end

    start_new_session_for user
    redirect_to after_authentication_url
  end

  def failure
    redirect_to new_session_path, alert: "Authentication failed. Please try again."
  end
end
