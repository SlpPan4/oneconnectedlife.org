# == Schema Information
#
# Table name: phone_verifications
#
#  id           :integer          not null, primary key
#  code         :string           not null
#  expires_at   :datetime         not null
#  phone_number :string           not null
#  sent_at      :datetime         not null
#  verified_at  :datetime
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_phone_verifications_on_user_id                   (user_id)
#  index_phone_verifications_on_user_id_and_phone_number  (user_id,phone_number)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
