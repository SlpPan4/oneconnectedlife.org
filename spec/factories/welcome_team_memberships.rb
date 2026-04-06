# == Schema Information
#
# Table name: welcome_team_memberships
#
#  id              :integer          not null, primary key
#  role            :string           default("member"), not null
#  status          :string           default("active"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  user_id         :integer          not null
#  welcome_team_id :integer          not null
#
# Indexes
#
#  index_welcome_team_memberships_on_user_id                      (user_id)
#  index_welcome_team_memberships_on_welcome_team_id              (welcome_team_id)
#  index_welcome_team_memberships_on_welcome_team_id_and_user_id  (welcome_team_id,user_id) UNIQUE
#
# Foreign Keys
#
#  user_id          (user_id => users.id)
#  welcome_team_id  (welcome_team_id => welcome_teams.id)
#
FactoryBot.define do
  factory :welcome_team_membership do
    welcome_team
    user
    role { "member" }
    status { "active" }
  end
end
