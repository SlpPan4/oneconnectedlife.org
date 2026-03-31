class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create identify ]
  rate_limit to: 10, within: 3.minutes, only: %i[ create identify ], with: -> { redirect_to new_session_path, alert: "Try again later." }

  def new
  end

  def identify
    @email = params[:email_address]
    @user = User.find_by(email_address: @email)

    if @user
      render partial: "sessions/authenticate", locals: { user: @user, email: @email }
    else
      render partial: "sessions/not_found", locals: { email: @email }
    end
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      if user.banned?
        redirect_to new_session_path, alert: "Your account has been suspended."
        return
      end
      start_new_session_for user
      redirect_to after_authentication_url
    else
      render partial: "sessions/authenticate",
        locals: { user: User.find_by(email_address: params[:email_address]), email: params[:email_address], error: "Invalid password." },
        status: :unprocessable_entity
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
