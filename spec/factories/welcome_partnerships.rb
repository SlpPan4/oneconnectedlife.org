FactoryBot.define do
  factory :welcome_partnership do
    user
    partner factory: :user
    status { "pending" }

    trait :active do
      status { "active" }
    end
  end
end
