# == Schema Information
#
# Table name: welcome_partnerships
#
#  id         :integer          not null, primary key
#  status     :string           default("pending"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  partner_id :integer          not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_welcome_partnerships_on_partner_id  (partner_id)
#  index_welcome_partnerships_on_user_id     (user_id)
#
# Foreign Keys
#
#  partner_id  (partner_id => users.id)
#  user_id     (user_id => users.id)
#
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
