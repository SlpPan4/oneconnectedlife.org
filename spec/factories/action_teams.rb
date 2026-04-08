FactoryBot.define do
  factory :action_team do
    user
    sequence(:name) { |n| "Team #{n}" }
    color { "blue-500" }
    position { 0 }
  end
end
