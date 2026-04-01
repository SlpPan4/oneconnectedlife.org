class TGroupController < ApplicationController
  allow_unauthenticated_access only: :show

  before_action :set_event
  before_action :set_next_session

  ZOOM_URL = "https://us06web.zoom.us/j/6885596912?pwd=55bZdLdjKpKRcARXODWBXHb2xODSix.1"
  WISE_URL = "https://wise.com/pay/me/mihaib77"
  VENMO_URL = "https://account.venmo.com/u/bluemihai"
  SUGGESTED_DONATION = 10

  def show
    @upcoming_sessions = @event&.next_sessions(3) || []

    if authenticated?
      @participant = Current.user.participant
      @signed_up = @participant && @next_session &&
        Attendance.exists?(participant: @participant, event_session: @next_session)
    end

    @gcal_url = google_calendar_url if @next_session
  end

  def signup
    session = if params[:session_id]
      @event&.event_sessions&.find_by(id: params[:session_id])
    else
      @next_session
    end

    return redirect_to t_group_path, alert: "No upcoming session." unless session

    participant = Current.user.participant || Current.user.create_participant!(
      name: Current.user.name,
      email: Current.user.email_address
    )

    Attendance.find_or_create_by!(
      participant: participant,
      event_session: session
    ) do |a|
      a.source = "web"
    end

    redirect_to t_group_path, notice: "You're signed up for T-Group on #{session.starts_at.in_time_zone('Europe/Amsterdam').strftime('%A, %B %-d at %-I:%M %p %Z')}!"
  end

  private

  def set_event
    @event = Event.find_by(title: "T-Group", event_type: "recurring")
  end

  def set_next_session
    @next_session = @event&.next_session
  end

  def google_calendar_url
    starts = @next_session.starts_at.utc.strftime("%Y%m%dT%H%M%SZ")
    ends = @next_session.ends_at.utc.strftime("%Y%m%dT%H%M%SZ")
    params = {
      action: "TEMPLATE",
      text: "T-Group — Connection Games",
      dates: "#{starts}/#{ends}",
      details: "Join on Zoom: #{ZOOM_URL}\n\nA weekly practice of presence in a group setting.\nhttps://oneconnectedlife.org/t-group",
      location: ZOOM_URL
    }
    "https://calendar.google.com/calendar/render?#{params.to_query}"
  end
end
