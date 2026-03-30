class EventsController < ApplicationController
  before_action :require_admin
  before_action :set_event, only: %i[show edit update]

  def index
    @events = Event.order(created_at: :desc)
  end

  def show
    @sessions = @event.event_sessions.order(:starts_at)
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    if @event.save
      if params[:starts_at].present?
        @event.event_sessions.create!(
          starts_at: params[:starts_at],
          ends_at: params[:ends_at].presence
        )
      end
      publish_to_ticket_tailor(@event) if params[:publish_to_ticket_tailor] == "1"
      redirect_to @event, notice: "Event created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      publish_to_ticket_tailor(@event) if params[:publish_to_ticket_tailor] == "1" && !@event.on_ticket_tailor?
      redirect_to @event, notice: "Event updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(
      :title, :description, :location, :event_type, :status,
      :image, :image_url, :ticket_tailor_series_id, :hipsy_event_slug, :timezone, :module_key
    )
  end

  def publish_to_ticket_tailor(event)
    service = TicketTailorService.new
    result = service.create_event_series(event)
    if result["id"]
      event.update!(ticket_tailor_series_id: result["id"])
    end
  end

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path, alert: "Not authorized."
    end
  end
end
