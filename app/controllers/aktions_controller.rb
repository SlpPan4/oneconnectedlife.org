class AktionsController < ApplicationController
  include RequireModule
  requires_module :action_game

  def index
    @date = params[:date] ? Date.parse(params[:date]) : Date.current
    @aktions = Current.user.aktions.for_date(@date).by_timeslot
  end

  def show
    @aktion = Current.user.aktions.find(params[:id])
    @profile = Current.user.action_game_profile!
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
    permitted = params.require(:aktion).permit(:flow_score, :flow_notes, :value_score, :value_notes, :completed, break_activities: {})
    # Experts can edit focus and verb after committing
    if Current.user.action_game_profile!.expert?
      permitted[:focus] = params[:aktion][:focus] if params[:aktion][:focus].present?
      if params[:aktion][:verb_name].present?
        permitted[:verb] = find_or_create_verb
      end
    end
    permitted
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
