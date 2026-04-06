FactoryBot.define do
  factory :welcome_strategy do
    user
    strategy_key { "meditation" }
    category { "solo" }
    position { 0 }
  end
end
