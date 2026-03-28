class InvitationsController < ApplicationController
  include RequireModule
  requires_module :promise_tracker
  def new
    @invitation = Invitation.new
  end

  def create
    email = invitation_params[:email]&.strip&.downcase

    if email == Current.user.email_address
      @invitation = Invitation.new(invitation_params)
      @invitation.errors.add(:email, "can't invite yourself")
      render :new, status: :unprocessable_content
      return
    end

    if Current.user.invitations.pending.exists?(email: email)
      @invitation = Invitation.new(invitation_params)
      @invitation.errors.add(:email, "you already have a pending invitation to this person")
      render :new, status: :unprocessable_content
      return
    end

    @invitation = Current.user.invitations.new(invitation_params)

    if @invitation.save
      InvitationMailer.invite(@invitation).deliver_later
      redirect_to customer_relationships_path, notice: "Invitation sent to #{@invitation.name}."
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def invitation_params
    params.require(:invitation).permit(:name, :email)
  end
end
