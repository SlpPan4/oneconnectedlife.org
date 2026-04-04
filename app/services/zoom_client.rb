class ZoomClient
  BASE_URL = "https://api.zoom.us/v2"
  TOKEN_URL = "https://zoom.us/oauth/token"

  class Error < StandardError; end
  class AuthenticationError < Error; end

  def initialize
    @account_id = ENV.fetch("ZOOM_ACCOUNT_ID")
    @client_id = ENV.fetch("ZOOM_CLIENT_ID")
    @client_secret = ENV.fetch("ZOOM_CLIENT_SECRET")
    @token = nil
    @token_expires_at = nil
  end

  def list_recordings(from: 1.month.ago.to_date, to: Date.current)
    get("/users/me/recordings", from: from.to_s, to: to.to_s)
  end

  def get_meeting_recordings(meeting_id)
    encoded_id = meeting_id.to_s.include?("=") ? CGI.escape(CGI.escape(meeting_id)) : meeting_id
    get("/meetings/#{encoded_id}/recordings")
  end

  def download_file(download_url)
    uri = URI(download_url)
    uri.query = [uri.query, "access_token=#{access_token}"].compact.join("&")

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end

    if response.is_a?(Net::HTTPRedirection)
      # Follow redirect WITHOUT appending access_token — the CDN URL is pre-signed
      follow_redirect(response["Location"])
    elsif response.is_a?(Net::HTTPSuccess)
      response.body
    else
      raise Error, "Download failed: #{response.code} #{response.message}"
    end
  end

  def delete_meeting_recordings(meeting_id)
    delete("/meetings/#{meeting_id}/recordings")
  end

  def access_token
    return @token if @token && @token_expires_at && Time.current < @token_expires_at

    fetch_access_token
  end

  private

  def follow_redirect(url)
    uri = URI(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(Net::HTTP::Get.new(uri))
    end

    if response.is_a?(Net::HTTPRedirection)
      follow_redirect(response["Location"])
    elsif response.is_a?(Net::HTTPSuccess)
      response.body
    else
      raise Error, "Download failed after redirect: #{response.code} #{response.message}"
    end
  end

  def fetch_access_token
    uri = URI(TOKEN_URL)
    request = Net::HTTP::Post.new(uri)
    request.basic_auth(@client_id, @client_secret)
    request.set_form_data(grant_type: "account_credentials", account_id: @account_id)

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise AuthenticationError, "Zoom OAuth failed: #{response.code} #{response.body}"
    end

    data = JSON.parse(response.body)
    @token = data["access_token"]
    @token_expires_at = Time.current + data["expires_in"].to_i.seconds - 60.seconds
    @token
  end

  def get(path, params = {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) if params.any?

    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{access_token}"

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise Error, "Zoom API error: #{response.code} #{response.body}"
    end

    JSON.parse(response.body)
  end

  def delete(path)
    uri = URI("#{BASE_URL}#{path}")

    request = Net::HTTP::Delete.new(uri)
    request["Authorization"] = "Bearer #{access_token}"

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess) || response.is_a?(Net::HTTPNoContent)
      raise Error, "Zoom API delete error: #{response.code} #{response.body}"
    end

    true
  end
end
