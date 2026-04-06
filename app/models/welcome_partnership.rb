# == Schema Information
#
# Table name: welcome_partnerships
#
#  id         :integer          not null, primary key
#  status     :string           default("pending"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  partner_id :integer          not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_welcome_partnerships_on_partner_id  (partner_id)
#  index_welcome_partnerships_on_user_id     (user_id)
#
# Foreign Keys
#
#  partner_id  (partner_id => users.id)
#  user_id     (user_id => users.id)
#
class WelcomePartnership < ApplicationRecord
  belongs_to :user
  belongs_to :partner, class_name: "User"

  STATUSES = %w[pending active ended].freeze

  validates :status, inclusion: { in: STATUSES }

  scope :active, -> { where(status: "active") }
  scope :pending, -> { where(status: "pending") }

  def pending?
    status == "pending"
  end

  def active?
    status == "active"
  end

  def ended?
    status == "ended"
  end

  def accept!
    update!(status: "active")
  end

  def end_partnership!
    update!(status: "ended")
  end

  def partner_for(user)
    self.user_id == user.id ? partner : self.user
  end

  def involves?(user)
    user_id == user.id || partner_id == user.id
  end
end
