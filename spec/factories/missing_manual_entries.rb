FactoryBot.define do
  factory :missing_manual_entry do
    user
    missing_manual_question
    answer { "An honest answer." }
    importance { :clear_yes }
    contexts { [] }
    privacy { :private }
  end
end
