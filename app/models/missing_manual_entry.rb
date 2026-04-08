# == Schema Information
#
# Table name: missing_manual_entries
#
#  id                         :integer          not null, primary key
#  answer                     :text
#  contexts                   :json
#  importance                 :integer
#  privacy                    :integer          default("private"), not null
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  missing_manual_question_id :integer          not null
#  user_id                    :integer          not null
#
# Indexes
#
#  index_missing_manual_entries_on_missing_manual_question_id  (missing_manual_question_id)
#  index_missing_manual_entries_on_user_id                     (user_id)
#  index_mm_entries_on_user_and_question                       (user_id,missing_manual_question_id) UNIQUE
#
# Foreign Keys
#
#  missing_manual_question_id  (missing_manual_question_id => missing_manual_questions.id)
#  user_id                     (user_id => users.id)
#
class MissingManualEntry < ApplicationRecord
  belongs_to :user
  belongs_to :missing_manual_question

  enum :importance, HellYesScale.enum_mapping, prefix: :importance
  enum :privacy, { private: 0, shared: 1, public: 2 }, prefix: :privacy

  validates :missing_manual_question_id, uniqueness: { scope: :user_id }

  scope :answered, -> { where.not(answer: [nil, ""]) }

  CONTEXT_KEYS = %w[work mentor_teacher dating deep_friendship].freeze

  def contexts_array
    Array(contexts)
  end

  def in_context?(context)
    contexts_array.include?(context.to_s)
  end

  # Pre-fill new entries from the question's defaults.
  def self.new_for(user:, question:)
    new(
      user: user,
      missing_manual_question: question,
      importance: question.default_importance,
      contexts: question.default_contexts_array,
      privacy: :private
    )
  end
end
