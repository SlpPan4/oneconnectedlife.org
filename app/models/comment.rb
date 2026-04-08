# == Schema Information
#
# Table name: comments
#
#  id               :integer          not null, primary key
#  commentable_type :string           not null
#  content          :text             not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  commentable_id   :bigint           not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_comments_on_commentable_type_and_commentable_id  (commentable_type,commentable_id)
#  index_comments_on_user_id                              (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
