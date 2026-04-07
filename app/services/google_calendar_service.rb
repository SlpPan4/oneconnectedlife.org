class GoogleCalendarService
  CALENDAR_NAME = "Actions"

  # Factory for per-user (OAuth-connected) calendar sync. Reads credentials
  # and target calendar id from the user's GoogleCalendarConnection.
  def self.for_user(user)
    connection = user&.google_calendar_connection
    raise ArgumentError, "User has no Google Calendar connection" unless connection

    new(authorization: connection.credentials, calendar_id: connection.google_calendar_id)
  end

  def initialize(authorization: nil, calendar_id: nil)
    @service = Google::Apis::CalendarV3::CalendarService.new
    @service.authorization = authorization || build_credentials
    @explicit_calendar_id = calendar_id
  end

  def fetch_actions(date, timezone: "America/Los_Angeles")
    calendar_id = @explicit_calendar_id || find_or_create_actions_calendar_id

    start_time = date.in_time_zone(timezone).beginning_of_day.iso8601
    end_time = date.in_time_zone(timezone).end_of_day.iso8601

    events = @service.list_events(
      calendar_id,
      time_min: start_time,
      time_max: end_time,
      single_events: true,
      order_by: "startTime"
    )

    events.items.filter_map { |e| parse_event(e) }
  end

  def create_event(aktion, timezone: "America/Los_Angeles")
    calendar_id = @explicit_calendar_id || find_or_create_actions_calendar_id

    event = build_event(aktion, timezone)
    @service.insert_event(calendar_id, event)
  end

  def update_event(event_id, aktion, timezone: "America/Los_Angeles")
    calendar_id = @explicit_calendar_id || find_or_create_actions_calendar_id

    event = build_event(aktion, timezone)
    @service.update_event(calendar_id, event_id, event)
  end

  def delete_event(event_id)
    calendar_id = @explicit_calendar_id || find_or_create_actions_calendar_id
    @service.delete_event(calendar_id, event_id)
  end

  def fetch_events_raw(date, timezone: "America/Los_Angeles")
    calendar_id = @explicit_calendar_id || find_or_create_actions_calendar_id

    start_time = date.in_time_zone(timezone).beginning_of_day.iso8601
    end_time = date.in_time_zone(timezone).end_of_day.iso8601

    events = @service.list_events(
      calendar_id,
      time_min: start_time,
      time_max: end_time,
      single_events: true,
      order_by: "startTime"
    )

    events.items.reject { |e| e.start&.date_time.nil? }
  end

  private

  def build_credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      refresh_token: ENV["GOOGLE_REFRESH_TOKEN"],
      scope: "https://www.googleapis.com/auth/calendar"
    )
  end

  def build_event(aktion, timezone)
    title = if aktion.flow_score && aktion.value_score
              "#{aktion.flow_score}/#{aktion.value_score} #{aktion.focus}"
    else
              "/ #{aktion.focus}"
    end

    description_parts = []
    description_parts << "FLOW #{aktion.flow_score}: #{aktion.flow_notes}" if aktion.flow_notes.present?
    description_parts << "VALUE #{aktion.value_score}: #{aktion.value_notes}" if aktion.value_notes.present?

    end_time = aktion.timeslot + 30.minutes

    Google::Apis::CalendarV3::Event.new(
      summary: title,
      description: description_parts.join("\n").presence,
      start: Google::Apis::CalendarV3::EventDateTime.new(
        date_time: aktion.timeslot.iso8601,
        time_zone: timezone
      ),
      end: Google::Apis::CalendarV3::EventDateTime.new(
        date_time: end_time.iso8601,
        time_zone: timezone
      )
    )
  end

  def find_or_create_actions_calendar_id
    list = @service.list_calendar_lists
    exact = list.items.find { |c| c.summary == CALENDAR_NAME }
    return exact.id if exact

    legacy = list.items.find { |c| c.summary.start_with?("Actions by") }
    return legacy.id if legacy

    created = @service.insert_calendar(
      Google::Apis::CalendarV3::Calendar.new(summary: CALENDAR_NAME)
    )
    @calendar_created = true
    created.id
  end

  public

  def calendar_created?
    @calendar_created == true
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
