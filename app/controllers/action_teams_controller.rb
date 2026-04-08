class ActionTeamsController < ApplicationController
  include RequireModule
  requires_module :action_game

  before_action :set_team, only: %i[edit update destroy retag]

  def index
    @teams = Current.user.action_teams.ordered
    @team = ActionTeam.new
  end

  def new
    @team = Current.user.action_teams.build
  end

  def create
    @team = Current.user.action_teams.build(team_params)
    if @team.save
      assign_verbs(@team)
      redirect_to action_teams_path, notice: "Team created."
    else
      @teams = Current.user.action_teams.ordered
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @team.update(team_params)
      assign_verbs(@team)
      redirect_to action_teams_path, notice: "Team saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @team.destroy
    redirect_to action_teams_path, notice: "Team removed."
  end

  # Bulk retroactive tagger: applies this team to all the user's past
  # aktions whose verb belongs to this team. By default only fills aktions
  # with no team set; pass force=1 to overwrite existing assignments.
  def retag
    count = @team.retag_past_aktions!(force: params[:force].present?)
    redirect_to action_teams_path, notice: "Retagged #{count} #{'action'.pluralize(count)} as #{@team.name}."
  end

  private

  def set_team
    @team = Current.user.action_teams.find(params[:id])
  end

  def team_params
    params.require(:action_team).permit(:name, :color, :position)
  end

  def assign_verbs(team)
    return unless params[:action_team].key?(:verb_ids)

    ids = Array(params[:action_team][:verb_ids]).reject(&:blank?).map(&:to_i)
    user_verbs = Verb.for_user(Current.user)

    # Detach verbs no longer in this team
    user_verbs.where(action_team_id: team.id).where.not(id: ids).update_all(action_team_id: nil)
    # Attach selected verbs (only those visible to this user)
    user_verbs.where(id: ids).update_all(action_team_id: team.id)
  end
end
