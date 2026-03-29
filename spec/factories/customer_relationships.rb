# == Schema Information
#
# Table name: customer_relationships
#
#  id                   :integer          not null, primary key
#  initiated_by         :string           not null
#  missed_confirmations :integer          default(0), not null
#  probation_at         :datetime
#  status               :string           default("pending"), not null
#  suspended_at         :datetime
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  customer_id          :integer          not null
#  performer_id         :integer          not null
#
# Indexes
#
#  index_customer_relationships_on_customer_id                   (customer_id)
#  index_customer_relationships_on_customer_id_and_performer_id  (customer_id,performer_id) UNIQUE
#  index_customer_relationships_on_performer_id                  (performer_id)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
FactoryBot.define do
  factory :customer_relationship do
    association :customer, factory: :user
    association :performer, factory: :user
    status { "active" }
    initiated_by { "performer" }

    trait :pending do
      status { "pending" }
    end

    trait :suspended do
      status { "suspended" }
      suspended_at { Time.current }
    end

    trait :with_bot_customer do
      association :customer, factory: [ :user, :bot ]
    end
  end
end
