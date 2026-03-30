class CgDashboardController < ApplicationController
  def show
    @participant = Current.user.participant
    if @participant
      @attendances = @participant.attendances.includes(event_session: :event).attended.order("event_sessions.starts_at DESC")
      @reflections = @participant.reflections.by_participant.recent
      @coach_notes = @participant.reflections.by_coach.recent
    end
    @coach = Current.user.coach
    @all_games = ConnectionGame.active.order(:name)
    @played_game_ids = @participant&.games_played&.pluck(:id) || []
  end

  def update
    @participant = Current.user.participant
    if @participant&.update(participant_params)
      head :ok
    else
      head :unprocessable_entity
    end
  end

  def destroy
    @participant = Current.user.participant
    if @participant
      @participant.anonymize!
      redirect_to root_path, notice: "Your Connection Games data has been deleted."
    else
      redirect_to root_path
    end
  end

  private

  def participant_params
    params.require(:participant).permit(:working_on)
  end
end
