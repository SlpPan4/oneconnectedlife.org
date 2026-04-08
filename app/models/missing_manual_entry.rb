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
