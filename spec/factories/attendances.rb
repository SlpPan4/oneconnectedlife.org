FactoryBot.define do
  factory :attendance do
    association :participant
    association :event_session
    attended { false }
    source { "manual" }

    trait :attended do
      attended { true }
    end

    trait :from_ticket_tailor do
      source { "ticket_tailor" }
    end
  end
end
