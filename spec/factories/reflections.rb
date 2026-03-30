FactoryBot.define do
  factory :reflection do
    association :participant
    content { "This session helped me see how I hold back in group settings." }
    author_type { "participant" }

    trait :by_coach do
      author_type { "coach" }
      content { "I noticed real growth in your willingness to be vulnerable." }
    end

    trait :with_event_session do
      association :event_session
    end
  end
end
