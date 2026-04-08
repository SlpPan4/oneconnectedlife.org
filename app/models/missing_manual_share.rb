# == Schema Information
#
# Table name: missing_manual_shares
#
#  id           :integer          not null, primary key
#  context      :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :integer          not null
#  recipient_id :integer          not null
#
# Indexes
#
#  index_missing_manual_shares_on_owner_id      (owner_id)
#  index_missing_manual_shares_on_recipient_id  (recipient_id)
#  index_mm_shares_on_owner_recipient_context   (owner_id,recipient_id,context) UNIQUE
#
# Foreign Keys
#
#  owner_id      (owner_id => users.id)
#  recipient_id  (recipient_id => users.id)
#
class MissingManualShare < ApplicationRecord
  belongs_to :owner,     class_name: "User"
  belongs_to :recipient, class_name: "User"

  validates :context, presence: true, inclusion: { in: MissingManualEntry::CONTEXT_KEYS }
  validates :owner_id, uniqueness: { scope: [:recipient_id, :context] }
  validate  :owner_is_not_recipient

  scope :for_owner_and_recipient, ->(owner, recipient) {
    where(owner: owner, recipient: recipient)
  }

  private

  def owner_is_not_recipient
    return if owner_id.nil? || recipient_id.nil?
    errors.add(:recipient, "cannot be yourself") if owner_id == recipient_id
  end
end
