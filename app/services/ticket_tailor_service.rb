class TicketTailorService
  BASE_URL = "https://api.tickettailor.com/v1"

  def initialize(api_key: ENV["TICKET_TAILOR_API_KEY"])
    @api_key = api_key
  end

  def create_event_series(event)
    post("/event_series", {
      name: event.title,
      description: event.description,
      timezone: event.timezone || "Europe/Amsterdam"
    })
  end

  def create_occurrence(event_series_id, starts_at:, ends_at:)
    post("/event_series/#{event_series_id}/events", {
      start_date: starts_at.strftime("%Y-%m-%d"),
      start_time: starts_at.strftime("%H:%M:%S"),
      end_date: ends_at.strftime("%Y-%m-%d"),
      end_time: ends_at.strftime("%H:%M:%S")
    })
  end

  # Creates series + first occurrence in one call, returns series_id
  def publish_event(event)
    series = create_event_series(event)
    return nil unless series["id"]

    session = event.event_sessions.order(:starts_at).first
    if session&.starts_at && session&.ends_at
      occurrence = create_occurrence(series["id"], starts_at: session.starts_at, ends_at: session.ends_at)
      session.update!(ticket_tailor_event_id: occurrence["id"]) if occurrence["id"]
    end

    series["id"]
  end

  def create_ticket_type(event_series_id, name:, price: 0, quantity: nil)
    post("/event_series/#{event_series_id}/ticket_types", {
      name: name,
      price: price,
      quantity: quantity
    }.compact)
  end

  def list_events
    get("/events")
  end

  def list_orders(event_id: nil)
    params = {}
    params[:event_id] = event_id if event_id
    get("/orders", params)
  end

  def list_issued_tickets(event_id: nil)
    params = {}
    params[:event_id] = event_id if event_id
    get("/issued_tickets", params)
  end

  private

  def get(path, params = {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) if params.any?
    request = Net::HTTP::Get.new(uri)
    execute(uri, request)
  end

  def post(path, body = {})
    uri = URI("#{BASE_URL}#{path}")
    request = Net::HTTP::Post.new(uri)
    request.body = URI.encode_www_form(body)
    request["Content-Type"] = "application/x-www-form-urlencoded"
    execute(uri, request)
  end

  def execute(uri, request)
    request["Accept"] = "application/json"
    request.basic_auth(@api_key, "")

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    JSON.parse(response.body)
  end
end
