# == Schema Information
#
# Table name: invitations
#
#  id         :integer          not null, primary key
#  email      :string           not null
#  expires_at :datetime         not null
#  name       :string           not null
#  status     :string           default("pending"), not null
#  token      :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  inviter_id :integer          not null
#
# Indexes
#
#  index_invitations_on_inviter_id            (inviter_id)
#  index_invitations_on_inviter_id_and_email  (inviter_id,email)
#  index_invitations_on_token                 (token) UNIQUE
#
# Foreign Keys
#
#  inviter_id  (inviter_id => users.id)
#
class Invitation < ApplicationRecord
  belongs_to :inviter, class_name: "User"

  validates :email, presence: true
  validates :name, presence: true
  validates :status, inclusion: { in: %w[pending accepted expired] }

  normalizes :email, with: ->(e) { e.strip.downcase }

  before_create :generate_token
  before_create :set_expiry

  scope :pending, -> { where(status: "pending") }

  def expired?
    expires_at <= Time.current
  end

  def accept!
    update!(status: "accepted")
  end

  private

  def generate_token
    self.token = SecureRandom.urlsafe_base64(32)
  end

  def set_expiry
    self.expires_at ||= 14.days.from_now
  end
end
