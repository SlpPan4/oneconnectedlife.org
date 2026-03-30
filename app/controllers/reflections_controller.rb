class ReflectionsController < ApplicationController
  def new
    @participant = Current.user.participant
    redirect_to cg_dashboard_path, alert: "No participant profile found." unless @participant
    @event_session = EventSession.find_by(id: params[:event_session_id])
    @reflection = @participant.reflections.new(event_session: @event_session)
  end

  def create
    @participant = Current.user.participant
    redirect_to cg_dashboard_path, alert: "No participant profile found." and return unless @participant

    @reflection = @participant.reflections.new(reflection_params)
    @reflection.author_type = "participant"
    if @reflection.save
      redirect_to cg_dashboard_path, notice: "Reflection saved."
    else
      @event_session = @reflection.event_session
      render :new, status: :unprocessable_entity
    end
  end

  private

  def reflection_params
    params.require(:reflection).permit(:content, :event_session_id)
  end
end
