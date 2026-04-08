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
