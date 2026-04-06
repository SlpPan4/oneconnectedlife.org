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
class WelcomeTeam < ApplicationRecord
  has_many :welcome_team_memberships, dependent: :destroy
  has_many :members, through: :welcome_team_memberships, source: :user

  STATUSES = %w[pending active ended].freeze

  validates :name, presence: true
  validates :max_size, numericality: { greater_than_or_equal_to: 2 }
  validates :status, inclusion: { in: STATUSES }

  scope :active, -> { where(status: "active") }

  def pending?
    status == "pending"
  end

  def active?
    status == "active"
  end

  def ended?
    status == "ended"
  end

  def activate!
    update!(status: "active")
  end

  def end_team!
    update!(status: "ended")
  end

  def generate_name
    update!(name: active_members.map { |u| u.name.split.first }.join("-"))
  end

  def active_members
    members.merge(WelcomeTeamMembership.where(status: "active"))
  end
end
