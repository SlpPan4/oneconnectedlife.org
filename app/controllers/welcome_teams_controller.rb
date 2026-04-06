class WelcomeTeamsController < ApplicationController
  include RequireModule
  requires_module :welcome

  def new
  end

  def create
    phones = params[:phones].to_s.split(/[\s,]+/).map(&:strip).reject(&:blank?).uniq
    invitees = []

    phones.each do |phone|
      normalized = phone.gsub(/\s/, "")
      user = User.find_by(phone_number: normalized)
      if user.nil?
        redirect_to new_welcome_team_path, alert: "No account found for #{phone}. They need to sign up and verify their phone first."
        return
      end
      if user == Current.user
        redirect_to new_welcome_team_path, alert: "You can't invite yourself."
        return
      end
      invitees << user
    end

    if invitees.empty?
      redirect_to new_welcome_team_path, alert: "Add at least one teammate."
      return
    end

    all_members = [Current.user] + invitees
    name = all_members.map { |u| u.name.split.first }.join("-")

    team = WelcomeTeam.create!(name: name, max_size: all_members.size, status: "pending")
    team.welcome_team_memberships.create!(user: Current.user, role: "admin", status: "active")
    invitees.each do |invitee|
      team.welcome_team_memberships.create!(user: invitee, role: "member", status: "pending")
      send_whatsapp_invite(invitee, team)
    end

    redirect_to welcome_root_path, notice: "Team \"#{name}\" created! WhatsApp invite sent to #{invitees.map(&:name).join(', ')}."
  end

  def accept
    membership = Current.user.welcome_team_memberships.find_by!(welcome_team_id: params[:id], status: "pending")
    membership.update!(status: "active")

    team = membership.welcome_team
    if team.welcome_team_memberships.where(status: "pending").none?
      team.activate!
    end

    redirect_to welcome_root_path, notice: "You joined \"#{team.name}\"!"
  end

  def decline
    membership = Current.user.welcome_team_memberships.find_by!(welcome_team_id: params[:id], status: "pending")
    membership.update!(status: "removed")
    redirect_to welcome_root_path, notice: "Invitation declined."
  end

  def leave
    team = Current.user.welcome_teams.find(params[:id])
    membership = Current.user.welcome_team_memberships.find_by!(welcome_team_id: team.id, status: "active")
    membership.update!(status: "removed")

    if team.active_members.count <= 1
      team.end_team!
    else
      team.generate_name
    end

    redirect_to welcome_root_path, notice: "You left \"#{team.name}\"."
  end

  private

  def send_whatsapp_invite(invitee, team)
    return unless invitee.phone_number.present?

    url = welcome_root_url(
      host: Rails.application.config.action_mailer.default_url_options[:host] || "oneconnectedlife.org"
    )

    SmsDeliveryService.new(
      to: invitee.phone_number,
      body: "#{Current.user.name} invited you to join team \"#{team.name}\" on Welcome What Is.\n\nAccept here: #{url}",
      channel: :whatsapp
    ).deliver
  rescue => e
    Rails.logger.error("Failed to send WhatsApp team invite to #{invitee.name}: #{e.message}")
  end
end
