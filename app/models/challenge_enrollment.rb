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
class ChallengeEnrollment < ApplicationRecord
  belongs_to :user
  belongs_to :challenge

  validates :status, inclusion: { in: %w[active completed failed] }

  scope :active, -> { where(status: "active") }

  def day_number
    ((Time.current - accepted_at) / 1.day).ceil.clamp(1, challenge.duration_days)
  end

  def completed!
    update!(status: "completed")
  end

  def failed!
    update!(status: "failed")
  end
end
