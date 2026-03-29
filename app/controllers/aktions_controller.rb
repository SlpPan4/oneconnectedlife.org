class AktionsController < ApplicationController
  include RequireModule
  requires_module :action_game

  def create
    @aktion = Current.user.aktions.build(
      timeslot: Aktion.current_timeslot,
      focus: params[:aktion][:focus],
      choice_confirmed: true
    )

    if @aktion.save
      redirect_to actions_root_path, notice: "Committed. Focus."
    else
      redirect_to actions_root_path, alert: "Could not commit."
    end
  end

  def update
    @aktion = Current.user.aktions.find(params[:id])
    if @aktion.update(aktion_params)
      redirect_to actions_root_path, notice: "Saved."
    else
      redirect_to actions_root_path, alert: "Could not save."
    end
  end

  def stop
    @aktion = Current.user.aktions.find(params[:id])
    @aktion.update!(completed: false)
    redirect_to actions_root_path, notice: "Stopped early. That's okay — you showed up."
  end

  private

  def aktion_params
    params.require(:aktion).permit(:review_notes, :completed, break_activities: {})
  end
end
