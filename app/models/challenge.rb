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
class Challenge < ApplicationRecord
  has_many :enrollments, class_name: "ChallengeEnrollment", dependent: :destroy

  validates :name, presence: true
  validates :verification_key, presence: true, uniqueness: true
  validates :target_count, presence: true, numericality: { greater_than: 0 }
  validates :duration_days, presence: true, numericality: { greater_than: 0 }

  scope :available, -> { where(available: true) }

  def effective_threshold
    success_threshold || target_count
  end
end
