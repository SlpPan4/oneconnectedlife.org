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
    load_rsvps if authenticated?
    @gcal_url = google_calendar_url if @next_session
  end

  def rsvp
    session = @event&.event_sessions&.find_by(id: params[:session_id])
    return redirect_to t_group_path, alert: "No upcoming session." unless session

    participant = Current.user.participant || Current.user.create_participant!(
      name: Current.user.name,
      email: Current.user.email_address
    )

    attendance = Attendance.find_or_initialize_by(
      participant: participant,
      event_session: session
    )

    if attendance.new_record?
      attendance.source = "web"
      attendance.rsvp = "yes"
      attendance.save!
    else
      attendance.cycle_rsvp!
    end

    @upcoming_sessions = @event&.next_sessions(3) || []
    load_rsvps

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("session-cards", partial: "t_group/session_cards")
      end
      format.html { redirect_to t_group_path }
    end
  end

  private

  def set_event
    @event = Event.find_by(title: "T-Group", event_type: "recurring")
  end

  def set_next_session
    @next_session = @event&.next_session
  end

  def load_rsvps
    @participant = Current.user.participant
    @rsvps = if @participant
      Attendance.where(participant: @participant, event_session: @upcoming_sessions).index_by(&:event_session_id)
    else
      {}
    end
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
