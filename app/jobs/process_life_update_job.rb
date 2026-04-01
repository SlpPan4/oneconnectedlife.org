class ProcessLifeUpdateJob < ApplicationJob
  queue_as :default

  def perform(life_update)
    # Fetch title from YouTube oEmbed
    if life_update.youtube_video_id
      title = fetch_youtube_title(life_update.video_url)
      life_update.title = title if title.present?
    elsif life_update.loom_video_id
      life_update.title ||= "Loom Video"
    end

    life_update.title ||= "Life Update"
    life_update.published_at = Time.current
    life_update.status = "published"
    life_update.save!
  end

  private

  def fetch_youtube_title(url)
    require "net/http"
    require "json"

    oembed_url = "https://www.youtube.com/oembed?url=#{CGI.escape(url)}&format=json"
    uri = URI(oembed_url)
    response = Net::HTTP.get_response(uri)

    if response.is_a?(Net::HTTPSuccess)
      data = JSON.parse(response.body)
      data["title"]
    end
  rescue StandardError => e
    Rails.logger.error("Failed to fetch YouTube title: #{e.message}")
    nil
  end
end
