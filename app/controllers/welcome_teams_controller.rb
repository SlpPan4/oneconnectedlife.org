class WelcomeTeamsController < ApplicationController
  include RequireModule
  requires_module :welcome

  def new
  end

  def create
    emails = params[:emails].to_s.split(/[\s,]+/).map(&:strip).reject(&:blank?).uniq
    invitees = []

    emails.each do |email|
      user = User.find_by(email_address: email.downcase)
      if user.nil?
        redirect_to new_welcome_team_path, alert: "No account found for #{email}. They need to sign up first."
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
    end

    redirect_to welcome_root_path, notice: "Team \"#{name}\" created! Waiting for #{invitees.map(&:name).join(', ')} to accept."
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

    # End team if only one active member left
    if team.active_members.count <= 1
      team.end_team!
    else
      team.generate_name
    end

    redirect_to welcome_root_path, notice: "You left \"#{team.name}\"."
  end
end
