# == Schema Information
#
# Table name: action_game_profiles
#
#  id                :integer          not null, primary key
#  bell_volume       :integer          default(70), not null
#  commit_length     :integer          default(3), not null
#  tick_volume       :integer          default(20), not null
#  ticking_frequency :integer          default(0), not null
#  warning_volume    :integer          default(70), not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  user_id           :integer          not null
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

  validates :commit_length, inclusion: { in: 1..5 }
  validates :ticking_frequency, inclusion: { in: [0, 1, 2, 5, 10, 15, 30] }
  validates :bell_volume, :tick_volume, :warning_volume, inclusion: { in: 0..100 }
end
