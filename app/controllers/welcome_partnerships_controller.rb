class WelcomePartnershipsController < ApplicationController
  include RequireModule
  requires_module :welcome

  def new
    @partnership = WelcomePartnership.new
  end

  def create
    partner = User.find_by(email_address: params[:email]&.strip&.downcase)

    if partner.nil?
      redirect_to new_welcome_partnership_path, alert: "No account found with that email. They need to sign up first."
      return
    end

    if partner == Current.user
      redirect_to new_welcome_partnership_path, alert: "You can't partner with yourself."
      return
    end

    existing = WelcomePartnership.where(status: %w[pending active])
      .where("(user_id = ? AND partner_id = ?) OR (user_id = ? AND partner_id = ?)",
        Current.user.id, partner.id, partner.id, Current.user.id)
      .first

    if existing
      redirect_to welcome_root_path, alert: "You already have a partnership with #{partner.name}."
      return
    end

    partnership = WelcomePartnership.create!(
      user: Current.user,
      partner: partner,
      status: "pending"
    )

    WelcomePartnershipMailer.invitation(partnership).deliver_later

    redirect_to welcome_root_path, notice: "Invitation sent to #{partner.name}."
  end

  def accept
    partnership = WelcomePartnership.find(params[:id])

    unless partnership.partner_id == Current.user.id && partnership.pending?
      redirect_to welcome_root_path, alert: "Can't accept this partnership."
      return
    end

    partnership.accept!
    redirect_to welcome_root_path, notice: "Partnership activated! You'll both start receiving check-ins."
  end

  def end_partnership
    partnership = WelcomePartnership.find(params[:id])

    unless partnership.involves?(Current.user) && partnership.active?
      redirect_to welcome_root_path, alert: "Can't end this partnership."
      return
    end

    partnership.end_partnership!
    redirect_to welcome_root_path, notice: "Partnership ended."
  end
end
