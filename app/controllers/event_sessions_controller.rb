class EventSessionsController < ApplicationController
  before_action :require_admin
  before_action :set_event
  before_action :set_session, only: %i[edit update]

  def new
    @event_session = @event.event_sessions.new
  end

  def create
    @event_session = @event.event_sessions.new(session_params)
    if @event_session.save
      redirect_to @event, notice: "Session added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event_session.update(session_params)
      redirect_to @event, notice: "Session updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_session
    @event_session = @event.event_sessions.find(params[:id])
  end

  def session_params
    params.require(:event_session).permit(
      :title, :starts_at, :ends_at, :location,
      :ticket_tailor_event_id, :hipsy_event_id, :status
    )
  end

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path, alert: "Not authorized."
    end
  end
end
