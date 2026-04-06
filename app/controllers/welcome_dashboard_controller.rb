class WelcomeDashboardController < ApplicationController
  include RequireModule
  include RequireVerifiedPhone
  requires_module :welcome
  requires_verified_phone

  def show
    @profile = Current.user.welcome_profile
    @teams = Current.user.active_welcome_teams.includes(:members)
    @my_check_ins = Current.user.welcome_check_ins.recent

    # Selected team (via radio button param, default to first)
    @selected_team = if params[:team_id].present?
      @teams.find_by(id: params[:team_id])
    else
      @teams.first
    end

    if @selected_team
      teammates = @selected_team.active_members.where.not(id: Current.user.id)
      teammate_check_ins = WelcomeCheckIn.where(user_id: teammates.pluck(:id)).recent
      @stats = WelcomeStatsCalculator.new(Current.user, @selected_team).call
      @team_data = { team: @selected_team, teammates: teammates, teammate_check_ins: teammate_check_ins }
    end

    # Backward compat: fall back to partnership if no teams
    @partnership = Current.user.active_welcome_partnership if @teams.empty?
    if @partnership
      @partner = @partnership.partner_for(Current.user)
      @partner_check_ins = @partner.welcome_check_ins.recent
    end

    @pending_invitations = Current.user.welcome_team_memberships.pending.includes(:welcome_team)
    @upcoming_times = @profile ? WelcomeCheckInScheduler.new(Current.user).upcoming_times : []
  end

  def test_check_in
    partnership = Current.user.active_welcome_partnership
    unless partnership
      redirect_to welcome_root_path, alert: "No active partnership."
      return
    end

    partner = partnership.partner_for(Current.user)
    unless partner.has_phone_number?
      redirect_to welcome_root_path, alert: "#{partner.name} has no phone number set."
      return
    end

    check_in = partner.welcome_check_ins.create!(sent_at: Time.current)

    url = Rails.application.routes.url_helpers.welcome_check_in_url(
      token: check_in.token,
      host: Rails.application.config.action_mailer.default_url_options[:host] || "oneconnectedlife.org"
    )

    msg = SmsDeliveryService.new(
      to: partner.phone_number,
      body: "What feeling is there to welcome now?\n\n#{url}",
      channel: :whatsapp
    ).deliver

    redirect_to welcome_root_path, notice: "Twilio SID: #{msg.sid} | Status: #{msg.status} | To: #{msg.to} | Error: #{msg.error_code || 'none'}"
  rescue => e
    redirect_to welcome_root_path, alert: "Failed: #{e.class}: #{e.message}"
  end
end
