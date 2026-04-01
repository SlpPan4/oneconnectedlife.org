class LifeUpdate < ApplicationRecord
  belongs_to :user

  validates :title, presence: true

  scope :published, -> { where.not(published_at: nil).order(published_at: :desc) }
  scope :recent, -> { order(created_at: :desc) }

  def published?
    published_at.present?
  end

  def youtube_video_id
    return unless video_url.present?

    if video_url.match?(/youtu\.be/)
      video_url.split("/").last.split("?").first
    elsif video_url.match?(/youtube\.com/)
      video_url[/[?&]v=([^&]+)/, 1]
    end
  end

  def loom_video_id
    return unless video_url.present?

    video_url[/loom\.com\/share\/([a-z0-9]+)/, 1]
  end

  def embeddable_video?
    youtube_video_id.present? || loom_video_id.present?
  end
end
