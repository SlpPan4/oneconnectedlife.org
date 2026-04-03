module YoutubeCredentials
  def self.build
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      refresh_token: ENV.fetch("GOOGLE_REFRESH_TOKEN"),
      scope: [
        "https://www.googleapis.com/auth/youtube.force-ssl",
        "https://www.googleapis.com/auth/youtube.upload"
      ].join(" ")
    )
  end

  def self.youtube_service
    service = Google::Apis::YoutubeV3::YouTubeService.new
    service.authorization = build
    service
  end
end
