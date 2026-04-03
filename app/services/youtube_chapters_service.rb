class YoutubeChaptersService
  class Error < StandardError; end

  def initialize(video)
    @video = video
  end

  def call
    return unless @video.chapters.present?
    return unless @video.youtube_id.present?

    service = YoutubeCredentials.youtube_service

    # Fetch current video to get existing description
    current = service.list_videos("snippet", id: @video.youtube_id)
    yt_video = current.items&.first
    raise Error, "Video #{@video.youtube_id} not found on YouTube" unless yt_video

    existing_description = yt_video.snippet.description || ""

    # Replace or append chapters
    new_description = if existing_description.match?(/^0:00\s/m)
      existing_description.sub(/^0:00\s.*\z/m, @video.chapters)
    else
      [ existing_description.strip, "\n\nChapters:\n#{@video.chapters}" ].join.strip
    end

    yt_video.snippet.description = new_description

    service.update_video("snippet", yt_video)

    Rails.logger.info("Updated YouTube chapters for #{@video.youtube_id}")
  rescue Google::Apis::Error => e
    raise Error, "YouTube chapters update failed: #{e.message}"
  end
end
