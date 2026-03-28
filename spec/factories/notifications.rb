# == Schema Information
#
# Table name: notifications
#
#  id                :integer          not null, primary key
#  body              :text             not null
#  notification_type :string           not null
#  read_at           :datetime
#  title             :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  promise_id        :integer
#  user_id           :integer          not null
#
# Indexes
#
#  index_notifications_on_promise_id              (promise_id)
#  index_notifications_on_user_id                 (user_id)
#  index_notifications_on_user_id_and_created_at  (user_id,created_at)
#  index_notifications_on_user_id_and_read_at     (user_id,read_at)
#
# Foreign Keys
#
#  promise_id  (promise_id => promises.id)
#  user_id     (user_id => users.id)
#
FactoryBot.define do
  factory :notification do
    association :user
    association :promise
    notification_type { "offer" }
    title { "New promise" }
    body { "Run 3 miles" }

    trait :read do
      read_at { Time.current }
    end
  end
end
