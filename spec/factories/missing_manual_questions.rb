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
FactoryBot.define do
  factory :missing_manual_question do
    sequence(:text) { |n| "Question number #{n}?" }
    category { "Communication" }
    sequence(:position)
    default_importance { :clear_yes }
    default_contexts { [] }
    visibility { :seeded }
    creator { nil }
  end
end
