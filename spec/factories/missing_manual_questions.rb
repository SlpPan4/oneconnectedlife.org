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
