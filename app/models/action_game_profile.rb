# == Schema Information
#
# Table name: action_game_profiles
#
#  id                  :integer          not null, primary key
#  alerts_volume       :integer          default(70), not null
#  allow_late_commit   :boolean          default(FALSE), not null
#  break_music_enabled :boolean          default(TRUE), not null
#  commit_length       :integer          default(1), not null
#  integrity_level     :string           default("practitioner"), not null
#  tick_volume         :integer          default(20), not null
#  ticking_frequency   :integer          default(1), not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  user_id             :integer          not null
#
# Indexes
#
#  index_action_game_profiles_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class ActionGameProfile < ApplicationRecord
  belongs_to :user

  INTEGRITY_LEVELS = %w[learner practitioner expert].freeze

  validates :commit_length, inclusion: { in: 1..5 }
  validates :ticking_frequency, inclusion: { in: [1, 2, 5, 10, 15, 30] }
  validates :alerts_volume, :tick_volume, inclusion: { in: 0..100 }
  validates :integrity_level, inclusion: { in: INTEGRITY_LEVELS }

  def learner?
    integrity_level == "learner"
  end

  def practitioner?
    integrity_level == "practitioner"
  end

  def expert?
    integrity_level == "expert"
  end

  def allow_late_commit
    super || expert?
  end

  def max_score
    expert? ? 6 : 5
  end
end
