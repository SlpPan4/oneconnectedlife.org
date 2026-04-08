# == Schema Information
#
# Table name: videos
#
#  id               :integer          not null, primary key
#  chapters         :text
#  chat_transcript  :text
#  description      :text
#  duration_seconds :integer
#  published_at     :datetime
#  recorded_on      :date
#  status           :string           default("draft")
#  summary          :text
#  title            :string           not null
#  tldr             :string
#  transcript       :text
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  uploader_id      :integer
#  youtube_id       :string           not null
#  zoom_meeting_id  :string
#
# Indexes
#
#  index_videos_on_recorded_on  (recorded_on)
#  index_videos_on_uploader_id  (uploader_id)
#  index_videos_on_youtube_id   (youtube_id) UNIQUE
#
# Foreign Keys
#
#  uploader_id  (uploader_id => users.id)
#
class Video < ApplicationRecord
  STATUSES = %w[draft processing awaiting_transcript published error summary_failed].freeze

  belongs_to :uploader, class_name: "User", optional: true

  has_many :video_participants, dependent: :destroy
  has_many :participants, through: :video_participants
  has_many :video_modules, dependent: :destroy
  has_many :life_updates, dependent: :nullify
  has_many :reflections, as: :reflectable, dependent: :destroy

  validates :youtube_id, presence: true, uniqueness: true
  validates :title, presence: true
  validates :status, inclusion: { in: STATUSES }

  after_update_commit :broadcast_summary, if: :saved_change_to_status?

  scope :ordered, -> { order(Arel.sql("COALESCE(recorded_on, DATE(published_at)) DESC")) }
  scope :for_module, ->(key) { joins(:video_modules).where(video_modules: { module_key: key.to_s }) }
  scope :accessible_by, ->(user) {
    joins(video_participants: :participant).where(participants: { user_id: user.id }).distinct
  }

  def self.extract_youtube_id(url)
    return nil if url.blank?

    if url.match?(/youtu\.be/)
      url.split("/").last.split("?").first
    elsif url.match?(/youtube\.com/)
      url[/[?&]v=([^&]+)/, 1]
    end
  end

  def youtube_url
    "https://www.youtube.com/watch?v=#{youtube_id}"
  end

  def youtube_embed_url
    "https://www.youtube.com/embed/#{youtube_id}"
  end

  def thumbnail_url
    "https://img.youtube.com/vi/#{youtube_id}/mqdefault.jpg"
  end

  def module_keys
    video_modules.pluck(:module_key)
  end

  def processing?
    status == "processing"
  end

  def awaiting_transcript?
    status == "awaiting_transcript"
  end

  def summary_failed?
    status == "summary_failed"
  end

  def published?
    status == "published"
  end

  def summarized?
    tldr.present? || summary.present?
  end

  private

  def broadcast_summary
    broadcast_replace_to "video_#{id}",
      target: "video_summary",
      partial: "videos/summary",
      locals: { video: self }
  end
end
