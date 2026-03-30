FactoryBot.define do
  factory :participant do
    name { Faker::Name.name }
    sequence(:email) { |n| "participant#{n}@example.com" }
    status { "drop_in" }

    trait :committed do
      status { "committed" }
    end

    trait :with_user do
      association :user
    end

    trait :with_phone do
      phone { "+31612345678" }
    end
  end
end
