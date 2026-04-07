class GoogleCalendarConnectionsController < ApplicationController
  before_action :require_authentication

  REDIRECT_URI_PATH = "/google_calendar_connection/callback".freeze
  AUTH_URL = "https://accounts.google.com/o/oauth2/auth".freeze
  TOKEN_URL = "https://oauth2.googleapis.com/token".freeze
  REVOKE_URL = "https://oauth2.googleapis.com/revoke".freeze
  USERINFO_URL = "https://www.googleapis.com/oauth2/v2/userinfo".freeze

  def create
    state = SecureRandom.hex(24)
    session[:gcal_oauth_state] = state

    url = AUTH_URL + "?" + URI.encode_www_form(
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      redirect_uri: redirect_uri,
      response_type: "code",
      scope: GoogleCalendarConnection::SCOPE,
      access_type: "offline",
      prompt: "consent",
      state: state
    )

    redirect_to url, allow_other_host: true
  end

  def callback
    expected_state = session.delete(:gcal_oauth_state)
    if expected_state.blank? || params[:state] != expected_state
      redirect_to settings_path(tab: "action_game"), alert: "Calendar connection failed: invalid state." and return
    end

    if params[:error].present?
      redirect_to settings_path(tab: "action_game"), alert: "Calendar connection cancelled: #{params[:error]}." and return
    end

    tokens = exchange_code_for_tokens(params[:code])
    if tokens["error"]
      redirect_to settings_path(tab: "action_game"), alert: "Calendar connection failed: #{tokens["error_description"] || tokens["error"]}." and return
    end

    google_email = fetch_google_email(tokens["access_token"])
    calendar_id = create_actions_calendar(tokens["access_token"])

    connection = Current.user.google_calendar_connection || Current.user.build_google_calendar_connection
    connection.assign_attributes(
      refresh_token: tokens["refresh_token"] || connection.refresh_token,
      access_token: tokens["access_token"],
      token_expires_at: Time.current + (tokens["expires_in"] || 3600).to_i.seconds,
      google_email: google_email,
      google_calendar_id: calendar_id,
      scopes: GoogleCalendarConnection::SCOPE,
      sync_enabled: true,
      sync_status: "active",
      broken_reason: nil
    )
    connection.save!

    # Clear stale google_event_ids so live sync recreates events in the new calendar
    Current.user.aktions.where.not(google_event_id: nil).update_all(google_event_id: nil)

    redirect_to settings_path(tab: "action_game"), notice: "Google Calendar connected. Your Actions will sync to the '#{GoogleCalendarConnection::CALENDAR_NAME}' calendar in #{google_email}."
  rescue Google::Apis::Error, StandardError => e
    Rails.logger.error("[GoogleCalendarConnections#callback] #{e.class}: #{e.message}")
    redirect_to settings_path(tab: "action_game"), alert: "Calendar connection failed: #{e.message}"
  end

  def destroy
    connection = Current.user.google_calendar_connection
    if connection
      revoke_token(connection.refresh_token) if connection.refresh_token.present?
      connection.destroy
    end
    redirect_to settings_path(tab: "action_game"), notice: "Google Calendar disconnected."
  end

  private

  def redirect_uri
    "#{request.base_url}#{REDIRECT_URI_PATH}"
  end

  def exchange_code_for_tokens(code)
    response = Net::HTTP.post_form(URI(TOKEN_URL), {
      code: code,
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      redirect_uri: redirect_uri,
      grant_type: "authorization_code"
    })
    JSON.parse(response.body)
  end

  def fetch_google_email(access_token)
    uri = URI(USERINFO_URL)
    req = Net::HTTP::Get.new(uri)
    req["Authorization"] = "Bearer #{access_token}"
    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |h| h.request(req) }
    JSON.parse(response.body)["email"]
  end

  def create_actions_calendar(access_token)
    service = Google::Apis::CalendarV3::CalendarService.new
    service.authorization = Signet::OAuth2::Client.new(access_token: access_token)
    created = service.insert_calendar(
      Google::Apis::CalendarV3::Calendar.new(summary: GoogleCalendarConnection::CALENDAR_NAME)
    )
    created.id
  end

  def revoke_token(token)
    Net::HTTP.post_form(URI(REVOKE_URL), { token: token })
  rescue StandardError => e
    Rails.logger.warn("[GoogleCalendarConnections#destroy] Revoke failed: #{e.message}")
  end
end
