# == Schema Information
#
# Table name: users
#
#  id                             :integer          not null, primary key
#  admin                          :boolean          default(FALSE), not null
#  banned_at                      :datetime
#  bot                            :boolean          default(FALSE), not null
#  coach_approved                 :boolean          default(FALSE), not null
#  coach_requested_at             :datetime
#  email_address                  :string           not null
#  end_of_day_hour                :integer          default(18), not null
#  estimated_promise_keeping_rate :integer
#  handle                         :string
#  name                           :string           not null
#  onboarding_completed           :boolean          default(FALSE), not null
#  onboarding_phase               :string
#  password_digest                :string
#  phone_number                   :string
#  promise_definition             :text
#  provider                       :string
#  satisfaction_target            :integer          default(85), not null
#  time_format                    :string           not null
#  timezone                       :string           default("UTC"), not null
#  uid                            :string
#  created_at                     :datetime         not null
#  updated_at                     :datetime         not null
#  coach_id                       :integer
#
# Indexes
#
#  index_users_on_coach_id          (coach_id)
#  index_users_on_email_address     (email_address) UNIQUE
#  index_users_on_handle            (handle) UNIQUE
#  index_users_on_provider_and_uid  (provider,uid) UNIQUE
#
# Foreign Keys
#
#  coach_id  (coach_id => users.id)
#
FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
    onboarding_completed { true }
    time_format { "24h" }

    trait :admin do
      admin { true }
    end

    trait :bot do
      name { "Fernando Flores" }
      sequence(:email_address) { |n| "fernando+#{n}@promisetracker.bot" }
      bot { true }
      onboarding_completed { true }
    end

    trait :banned do
      banned_at { Time.current }
    end

    trait :new_user do
      onboarding_completed { false }
    end

    trait :oauth_only do
      provider { "google_oauth2" }
      uid { SecureRandom.uuid }
      password { nil }
      password_confirmation { nil }
    end
  end
end
