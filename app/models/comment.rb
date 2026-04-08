class Comment < ApplicationRecord
  COMMENTABLE_TYPES = %w[Reflection].freeze

  belongs_to :user
  belongs_to :commentable, polymorphic: true

  validates :content, presence: true
  validates :commentable_type, inclusion: { in: COMMENTABLE_TYPES }

  scope :recent, -> { order(created_at: :desc) }
  scope :chronological, -> { order(created_at: :asc) }

  def by_coach_of?(reflection_user)
    reflection_user.present? && user_id == reflection_user.coach_id
  end
end
