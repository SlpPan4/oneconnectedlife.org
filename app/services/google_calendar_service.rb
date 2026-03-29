class GoogleCalendarService
  CALENDAR_NAME = "Actions by mihai.banulescu@gmail.com"

  def initialize
    @service = Google::Apis::CalendarV3::CalendarService.new
    @service.authorization = build_credentials
  end

  def fetch_actions(date)
    calendar_id = find_actions_calendar_id
    return [] unless calendar_id

    tz = "America/Los_Angeles"
    start_time = date.in_time_zone(tz).beginning_of_day.iso8601
    end_time = date.in_time_zone(tz).end_of_day.iso8601

    events = @service.list_events(
      calendar_id,
      time_min: start_time,
      time_max: end_time,
      single_events: true,
      order_by: "startTime"
    )

    events.items.filter_map { |e| parse_event(e) }
  end

  private

  def build_credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      refresh_token: ENV["GOOGLE_CALENDAR_REFRESH_TOKEN"],
      scope: "https://www.googleapis.com/auth/calendar.readonly"
    )
  end

  def find_actions_calendar_id
    list = @service.list_calendar_lists
    cal = list.items.find { |c| c.summary == CALENDAR_NAME }
    cal&.id
  end

  def parse_event(event)
    start_time = event.start&.date_time
    return nil unless start_time # skip all-day events

    title = (event.summary || "").strip
    description = (event.description || "").strip

    # Title format: "{flow}/{value} {focus}" or just "{focus}"
    flow_score = nil
    value_score = nil
    focus = title

    if (m = title.match(/\A(\d)\/(\d)\s+(.*)/))
      flow_score = m[1].to_i
      value_score = m[2].to_i
      focus = m[3].strip
    elsif title.start_with?("/ ")
      # No scores, just focus (e.g. "/ etc, eat")
      focus = title[2..].strip
    end

    # Description may have "FLOW N: notes" and "VALUE N: notes"
    flow_notes = description[/FLOW\s*\d*:\s*(.*?)(?:\n|$)/i, 1]&.strip
    value_notes = description[/VALUE\s*\d*:\s*(.*?)(?:\n|$)/i, 1]&.strip

    return nil if focus.blank?

    {
      timeslot: start_time,
      focus: focus,
      flow_score: flow_score,
      value_score: value_score,
      flow_notes: flow_notes.presence,
      value_notes: value_notes.presence
    }
  end
end
