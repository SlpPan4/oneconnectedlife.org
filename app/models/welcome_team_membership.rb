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
class WelcomeTeamMembership < ApplicationRecord
  belongs_to :welcome_team
  belongs_to :user

  ROLES = %w[member admin].freeze
  STATUSES = %w[pending active removed].freeze

  validates :role, inclusion: { in: ROLES }
  validates :status, inclusion: { in: STATUSES }
  validates :user_id, uniqueness: { scope: :welcome_team_id }

  scope :active, -> { where(status: "active") }
  scope :pending, -> { where(status: "pending") }

  def pending?
    status == "pending"
  end

  def active?
    status == "active"
  end

  def removed?
    status == "removed"
  end
end
