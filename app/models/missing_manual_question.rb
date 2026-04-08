# == Schema Information
#
# Table name: missing_manual_questions
#
#  id                 :integer          not null, primary key
#  category           :string           not null
#  default_contexts   :json
#  default_importance :integer          default("clear_yes"), not null
#  position           :integer          default(0), not null
#  text               :text             not null
#  visibility         :integer          default("seeded"), not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  creator_id         :integer
#
# Indexes
#
#  index_missing_manual_questions_on_category_and_position  (category,position)
#  index_missing_manual_questions_on_creator_id             (creator_id)
#  index_missing_manual_questions_on_visibility             (visibility)
#
# Foreign Keys
#
#  creator_id  (creator_id => users.id)
#
class MissingManualQuestion < ApplicationRecord
  belongs_to :creator, class_name: "User", optional: true

  enum :default_importance, HellYesScale.enum_mapping, prefix: :importance
  enum :visibility, { seeded: 0, private: 1, pending: 2, public: 3 }, prefix: :visibility

  validates :category, presence: true
  validates :text, presence: true

  scope :ordered, -> { order(:category, :position, :id) }

  # Visible to a given user: seeded + admin-approved public + the user's own private/pending.
  scope :available_to, ->(user) {
    if user
      where(visibility: %i[seeded public])
        .or(where(visibility: %i[private pending], creator_id: user.id))
    else
      where(visibility: %i[seeded public])
    end
  }

  def default_contexts_array
    Array(default_contexts)
  end
end
