# == Schema Information
#
# Table name: participants
#
#  id                     :integer          not null, primary key
#  email                  :string
#  name                   :string           not null
#  phone                  :string
#  status                 :string           default("drop_in"), not null
#  working_on             :text
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  hipsy_order_id         :string
#  ticket_tailor_order_id :string
#  user_id                :integer
#
# Indexes
#
#  index_participants_on_email    (email)
#  index_participants_on_name     (name) UNIQUE
#  index_participants_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
