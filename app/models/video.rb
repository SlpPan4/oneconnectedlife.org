# == Schema Information
#
# Table name: videos
#
#  id               :integer          not null, primary key
#  description      :text
#  duration_seconds :integer
#  published_at     :datetime
#  recorded_on      :date
#  title            :string           not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  youtube_id       :string           not null
#
# Indexes
#
#  index_videos_on_recorded_on  (recorded_on)
#  index_videos_on_youtube_id   (youtube_id) UNIQUE
#
class Video < ApplicationRecord
  has_many :video_participants, dependent: :destroy
  has_many :participants, through: :video_participants
  has_many :video_modules, dependent: :destroy

  validates :youtube_id, presence: true, uniqueness: true
  validates :title, presence: true

  scope :ordered, -> { order(Arel.sql("COALESCE(recorded_on, DATE(published_at)) DESC")) }
  scope :for_module, ->(key) { joins(:video_modules).where(video_modules: { module_key: key.to_s }) }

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
end
