# == Schema Information
#
# Table name: connection_games
#
#  id               :integer          not null, primary key
#  active           :boolean          default(TRUE), not null
#  aliases          :text
#  complexity       :string
#  connection_level :string
#  description      :text
#  domain           :string
#  group_size_max   :integer
#  group_size_min   :integer
#  haiku            :text
#  importance       :string
#  intensity        :string
#  name             :string           not null
#  online           :boolean          default(FALSE), not null
#  position         :integer
#  rules            :text
#  stewards         :string
#  why_we_play      :text
#  wild_card        :boolean          default(FALSE), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  coda_row_id      :string
#
# Indexes
#
#  index_connection_games_on_name  (name) UNIQUE
#
FactoryBot.define do
  factory :connection_game do
    sequence(:name) { |n| "Game #{n}" }
    connection_level { "other" }
    intensity { "medium" }
    domain { "interpersonal" }
    complexity { "medium" }
    importance { "core" }
    active { true }
  end
end
