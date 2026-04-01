# == Schema Information
#
# Table name: life_updates
#
#  id           :integer          not null, primary key
#  body         :text
#  published_at :datetime
#  status       :string           default("draft")
#  title        :string
#  video_url    :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#  video_id     :integer
#
# Indexes
#
#  index_life_updates_on_user_id   (user_id)
#  index_life_updates_on_video_id  (video_id)
#
# Foreign Keys
#
#  user_id   (user_id => users.id)
#  video_id  (video_id => videos.id)
#
class LifeUpdate < ApplicationRecord
  STATUSES = %w[draft processing published].freeze

  belongs_to :user
  belongs_to :video, optional: true

  validates :video_url, presence: true
  validates :status, inclusion: { in: STATUSES }

  scope :published, -> { where(status: "published").order(published_at: :desc) }
  scope :processing, -> { where(status: "processing") }
  scope :visible, -> { where(status: %w[processing published]).order(created_at: :desc) }
  scope :recent, -> { order(created_at: :desc) }

  after_update_commit -> { broadcast_replace_to "life_updates_#{user_id}" }

  def processing?
    status == "processing"
  end

  def published?
    status == "published"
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
