# == Schema Information
#
# Table name: welcome_strategies
#
#  id           :integer          not null, primary key
#  category     :string           not null
#  custom_text  :string
#  position     :integer          default(0), not null
#  strategy_key :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_welcome_strategies_on_user_id                   (user_id)
#  index_welcome_strategies_on_user_id_and_strategy_key  (user_id,strategy_key) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
FactoryBot.define do
  factory :welcome_strategy do
    user
    strategy_key { "meditation" }
    category { "solo" }
    position { 0 }
  end
end
