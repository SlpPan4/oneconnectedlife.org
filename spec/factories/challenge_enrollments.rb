# == Schema Information
#
# Table name: challenge_enrollments
#
#  id            :integer          not null, primary key
#  accepted_at   :datetime         not null
#  ends_at       :datetime         not null
#  progress_data :json
#  status        :string           default("active"), not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  challenge_id  :integer          not null
#  user_id       :integer          not null
#
# Indexes
#
#  idx_enrollments_user_challenge_status        (user_id,challenge_id,status)
#  index_challenge_enrollments_on_challenge_id  (challenge_id)
#  index_challenge_enrollments_on_user_id       (user_id)
#
# Foreign Keys
#
#  challenge_id  (challenge_id => challenges.id)
#  user_id       (user_id => users.id)
#
FactoryBot.define do
  factory :challenge_enrollment do
    user
    challenge
    accepted_at { Time.current }
    ends_at { 7.days.from_now }
    status { "active" }
    progress_data { {} }
  end
end
