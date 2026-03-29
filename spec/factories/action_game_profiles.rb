FactoryBot.define do
  factory :action_game_profile do
    user
    commit_length { 3 }
    ticking_frequency { 0 }
    bell_volume { 70 }
    tick_volume { 20 }
    warning_volume { 70 }
  end
end
