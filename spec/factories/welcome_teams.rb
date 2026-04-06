# == Schema Information
#
# Table name: welcome_teams
#
#  id         :integer          not null, primary key
#  max_size   :integer          default(2), not null
#  name       :string           not null
#  status     :string           default("active"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :welcome_team do
    name { "Test Team" }
    max_size { 2 }
    status { "active" }
  end
end
