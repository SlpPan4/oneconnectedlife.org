# == Schema Information
#
# Table name: training_lessons
#
#  id         :integer          not null, primary key
#  body       :text
#  free       :boolean          default(FALSE), not null
#  position   :integer          default(0), not null
#  published  :boolean          default(FALSE), not null
#  slug       :string
#  title      :string
#  video_url  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_training_lessons_on_slug  (slug) UNIQUE
#
class TrainingLesson < ApplicationRecord
  scope :published, -> { where(published: true) }
  scope :ordered, -> { order(:position) }

  validates :title, :slug, :body, :position, presence: true
  validates :slug, uniqueness: true

  def to_param
    slug
  end

  def locked_for?(user)
    !free
  end
end
