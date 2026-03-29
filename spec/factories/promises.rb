# == Schema Information
#
# Table name: promises
#
#  id                         :integer          not null, primary key
#  cancel_proposed_by         :integer
#  conditions_of_satisfaction :text             not null
#  confirmation_note          :text
#  deadline                   :datetime         not null
#  deadline_reminded_at       :datetime
#  decline_note               :text
#  fulfillment_note           :text
#  learning                   :text
#  promise_type               :string           default("self"), not null
#  reflection                 :text
#  renegotiation_proposed_by  :integer
#  so_that                    :text             not null
#  status                     :string           default("acceptance_pending"), not null
#  title                      :string           not null
#  version_number             :integer          default(1), not null
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  customer_id                :integer          not null
#  performer_id               :integer          not null
#
# Indexes
#
#  index_promises_on_customer_id              (customer_id)
#  index_promises_on_customer_id_and_status   (customer_id,status)
#  index_promises_on_performer_id             (performer_id)
#  index_promises_on_performer_id_and_status  (performer_id,status)
#  index_promises_on_status_and_deadline      (status,deadline)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
FactoryBot.define do
  factory :promise do
    association :performer, factory: :user
    association :customer, factory: :user
    title { "Run 3 miles" }
    conditions_of_satisfaction { "Complete 3 miles on the outdoor track by 8:00am. Log the run in Strava." }
    so_that { "I build a consistent morning exercise habit" }
    deadline { 1.day.from_now }
    status { "acceptance_pending" }

    trait :active do
      status { "in_progress" }
    end

    trait :fulfilled_pending do
      status { "fulfilled_pending" }
    end

    trait :satisfied do
      status { "satisfied" }
    end

    trait :lapsed do
      status { "lapsed" }
    end

    trait :cancelled do
      status { "cancelled" }
    end

    trait :renegotiating do
      status { "renegotiating" }
      renegotiation_proposed_by { performer&.id }
    end

    trait :cancel_proposed do
      status { "cancel_proposed" }
      cancel_proposed_by { performer&.id }
    end

    trait :with_bot_customer do
      association :customer, factory: [ :user, :bot ]
    end
  end
end
