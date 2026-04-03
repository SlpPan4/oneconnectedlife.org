# == Schema Information
#
# Table name: challenges
#
#  id                :integer          not null, primary key
#  available         :boolean          default(TRUE), not null
#  description       :text
#  duration_days     :integer          not null
#  name              :string           not null
#  recurring         :boolean          default(FALSE), not null
#  reward_text       :text
#  success_threshold :integer
#  target_count      :integer          not null
#  verification_key  :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
# Indexes
#
#  index_challenges_on_verification_key  (verification_key) UNIQUE
#
FactoryBot.define do
  factory :challenge do
    sequence(:name) { |n| "Challenge #{n}" }
    description { "A test challenge" }
    sequence(:verification_key) { |n| "test_key_#{n}" }
    target_count { 5 }
    success_threshold { 3 }
    duration_days { 7 }
    reward_text { "Well done!" }
    recurring { false }
    available { true }

    trait :fifteen_in_seven do
      name { "The 15-Day Sprint" }
      verification_key { "fifteen_in_seven" }
      target_count { 15 }
      success_threshold { 13 }
      duration_days { 7 }
      initialize_with { Challenge.find_or_initialize_by(verification_key: "fifteen_in_seven") }
    end

    trait :first_customer do
      name { "Find Your First Customer" }
      verification_key { "first_customer" }
      target_count { 1 }
      success_threshold { 1 }
      duration_days { 10 }
      initialize_with { Challenge.find_or_initialize_by(verification_key: "first_customer") }
    end
  end
end
