class YoutubeUploadService
  class Error < StandardError; end

  # Upload costs ~1600 quota units. Daily limit is 10,000 → max ~6 uploads/day.
  def initialize(file_path, title:, description: "", privacy: "unlisted")
    @file_path = file_path
    @title = title
    @description = description
    @privacy = privacy
  end

  def call
    service = YoutubeCredentials.youtube_service

    metadata = Google::Apis::YoutubeV3::Video.new(
      snippet: Google::Apis::YoutubeV3::VideoSnippet.new(
        title: @title,
        description: @description
      ),
      status: Google::Apis::YoutubeV3::VideoStatus.new(
        privacy_status: @privacy
      )
    )

    result = service.insert_video(
      "snippet,status",
      metadata,
      upload_source: @file_path,
      content_type: "video/mp4"
    )

    result.id
  rescue Google::Apis::Error => e
    raise Error, "YouTube upload failed: #{e.message}"
  end
end
