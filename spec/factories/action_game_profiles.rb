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
FactoryBot.define do
  factory :action_game_profile do
    user
    commit_length { 3 }
    ticking_frequency { 1 }
    alerts_volume { 70 }
    tick_volume { 20 }
  end
end
