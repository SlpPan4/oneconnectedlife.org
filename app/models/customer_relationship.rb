# == Schema Information
#
# Table name: customer_relationships
#
#  id                   :integer          not null, primary key
#  initiated_by         :string           not null
#  missed_confirmations :integer          default(0), not null
#  probation_at         :datetime
#  status               :string           default("pending"), not null
#  suspended_at         :datetime
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  customer_id          :integer          not null
#  performer_id         :integer          not null
#
# Indexes
#
#  index_customer_relationships_on_customer_id                   (customer_id)
#  index_customer_relationships_on_customer_id_and_performer_id  (customer_id,performer_id) UNIQUE
#  index_customer_relationships_on_performer_id                  (performer_id)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
class CustomerRelationship < ApplicationRecord
  belongs_to :customer, class_name: "User"
  belongs_to :performer, class_name: "User"

  validates :customer_id, uniqueness: { scope: :performer_id, message: "already has a relationship with this performer" }
  validates :status, inclusion: { in: %w[pending active suspended] }
  validates :initiated_by, inclusion: { in: %w[customer performer system] }

  scope :active, -> { where(status: "active") }
  scope :pending, -> { where(status: "pending") }

  def accept!
    update!(status: "active")
  end

  def suspend!
    update!(status: "suspended", suspended_at: Time.current)
  end

  def on_probation?
    probation_at.present? && suspended_at.nil?
  end
end
