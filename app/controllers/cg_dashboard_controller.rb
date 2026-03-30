class CgDashboardController < ApplicationController
  def show
    @participant = Current.user.participant
    if @participant
      @attendances = @participant.attendances.includes(event_session: :event).attended.order("event_sessions.starts_at DESC")
      @reflections = @participant.reflections.by_participant.recent
      @coach_notes = @participant.reflections.by_coach.recent
    end
    @coach = Current.user.coach
  end
end
