class RegistrationsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> {
    redirect_to new_registration_path, alert: "Too many sign-up attempts. Please try again later."
  }

  def new
    @user = User.new(email_address: params[:email_address])
    @invitation = Invitation.pending.find_by(token: params[:invitation_token]) if params[:invitation_token]
    @user.name = @invitation.name if @invitation
  end

  def create
    if params[:website].present?
      redirect_to root_path
      return
    end

    @user = User.new(registration_params)

    if @user.save
      accept_invitation(@user)
      start_new_session_for @user
      redirect_to root_path, notice: "Welcome to One Connected Life!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def accept_invitation(user)
    return unless params[:invitation_token].present?

    invitation = Invitation.pending.find_by(token: params[:invitation_token])
    return unless invitation && !invitation.expired?

    invitation.accept!

    # Create bidirectional customer relationships
    CustomerRelationship.find_or_create_by!(performer: user, customer: invitation.inviter) do |r|
      r.status = "active"
      r.initiated_by = "system"
    end
    CustomerRelationship.find_or_create_by!(performer: invitation.inviter, customer: user) do |r|
      r.status = "active"
      r.initiated_by = "system"
    end

    # Trigger challenge verification for the inviter
    VerifyChallengesJob.perform_later(invitation.inviter_id)
  end

  private

  def registration_params
    params.require(:user).permit(:name, :email_address, :password, :password_confirmation, :timezone)
  end
end
