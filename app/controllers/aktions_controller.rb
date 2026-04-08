class AktionsController < ApplicationController
  include RequireModule
  include ActionGameSidebar
  requires_module :action_game

  def index
    @aktions = Current.user.aktions.includes(:verb)

    # Date filter
    if params[:date].present?
      @show_day_sidebar = false
      @date = Date.parse(params[:date])
      @aktions = @aktions.for_date(@date)
      timezone = Current.user.timezone
      @grid = Aktion.todays_grid(timezone, @date)
      @day_map = Aktion.day_map(Current.user, timezone, @date)
    end

    # Verb filter
    if params[:verb].present?
      @aktions = @aktions.joins(:verb).where(verbs: { name: params[:verb] })
    end

    # Status filter
    case params[:status]
    when "completed" then @aktions = @aktions.where(completed: true)
    when "stopped"   then @aktions = @aktions.where(completed: false)
    end

    # Sorting
    @sort_column = %w[timeslot focus verb flow_score value_score completed].include?(params[:sort]) ? params[:sort] : "timeslot"
    @sort_direction = params[:direction] == "asc" ? "asc" : "desc"

    @aktions = case @sort_column
    when "verb"
      @aktions.left_joins(:verb).order("verbs.name #{@sort_direction}")
    else
      @aktions.order("aktions.#{@sort_column} #{@sort_direction}")
    end

    # Available verbs for filter dropdown
    @verbs = Verb.where(id: Current.user.aktions.select(:verb_id).distinct).order(:name)
  end

  def show
    @aktion = Current.user.aktions.find(params[:id])
    @current_timeslot = Aktion.current_timeslot
    @editable = @aktion.timeslot == @current_timeslot || @profile.expert?
  end

  def create
    timeslot = if params[:aktion][:timeslot].present?
                 Time.zone.parse(params[:aktion][:timeslot])
    else
                 Aktion.committable_timeslot
    end

    # If an action already exists at this timeslot, go to it instead
    existing = Current.user.aktions.find_by(timeslot: timeslot)
    if existing
      redirect_to aktion_path(existing), notice: "Action already exists for this slot."
      return
    end

    @aktion = Current.user.aktions.build(
      timeslot: timeslot,
      focus: params[:aktion][:focus],
      verb: find_or_create_verb,
      action_team_id: team_id_param,
      choice_confirmed: params[:aktion][:choice_confirmed] == "1"
    )

    if @aktion.save
      redirect_to actions_root_path, notice: "Committed. Focus."
    else
      redirect_to actions_root_path, alert: "Could not commit."
    end
  end

  def update
    @aktion = Current.user.aktions.find(params[:id])
    @aktion.force_broadcast = params[:done].present?
    if @aktion.update(aktion_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@aktion, partial: "aktions/aktion_list_item", locals: { aktion: @aktion })
        end
        format.html { redirect_to actions_root_path, notice: "Saved." }
      end
    else
      redirect_to actions_root_path, alert: "Could not save."
    end
  end

  def stop
    @aktion = Current.user.aktions.find(params[:id])
    @aktion.update!(completed: false)
    redirect_to actions_root_path, notice: "Action stopped. Take a break, and try again next round."
  end

  private

  def aktion_params
    permitted = params.require(:aktion).permit(:flow_score, :flow_notes, :value_score, :value_notes, :completed, :action_team_id, break_activities: {})
    # Allow clearing the team via empty string
    permitted[:action_team_id] = nil if permitted[:action_team_id] == ""
    # Experts can edit focus and verb after committing
    if Current.user.action_game_profile!.expert?
      permitted[:focus] = params[:aktion][:focus] if params[:aktion][:focus].present?
      if params[:aktion][:verb_name].present?
        permitted[:verb] = find_or_create_verb
      end
    end
    permitted
  end

  def team_id_param
    raw = params.dig(:aktion, :action_team_id) || params.dig(:aktion, :team_id)
    return nil if raw.blank?
    Current.user.action_teams.where(id: raw).pick(:id)
  end

  def find_or_create_verb
    verb_name = params.dig(:aktion, :verb_name)&.strip
    return nil if verb_name.blank?

    # Handle "Parent/Child" format
    parts = verb_name.split("/", 2).map(&:strip)
    if parts.length == 2
      parent = Verb.find_or_create_by!(name: parts[0], parent: nil) do |v|
        v.user = Current.user unless Verb.system_verbs.exists?(name: parts[0], parent: nil)
      end
      Verb.find_or_create_by!(name: parts[1], parent: parent) do |v|
        v.user = Current.user unless Verb.system_verbs.exists?(name: parts[1], parent: parent)
      end
    else
      Verb.for_user(Current.user).find_by(name: parts[0]) ||
        Verb.create!(name: parts[0], user: Current.user)
    end
  end
end
