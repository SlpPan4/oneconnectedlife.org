FactoryBot.define do
  factory :game_play do
    association :participant
    association :connection_game
  end
end
