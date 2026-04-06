FactoryBot.define do
  factory :phone_verification do
    user
    phone_number { "+31641522796" }
    code { rand(100_000..999_999).to_s }
    sent_at { Time.current }
    expires_at { 10.minutes.from_now }

    trait :verified do
      verified_at { Time.current }
    end

    trait :expired do
      expires_at { 1.minute.ago }
    end
  end
end
